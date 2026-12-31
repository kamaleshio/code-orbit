import 'dart:async';
import 'dart:convert';

import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/core/utils/async_timeout.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_http_logger.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_link_parser.dart';
import 'package:codeorbit/features/integrations/data/github/path_builder.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

/// Represents a single item in a Git tree.
class GitTreeEntry {
  const GitTreeEntry({
    required this.path,
    required this.sha,
    this.mode = '100644',
    this.type = 'blob',
  });

  final String path;
  final String sha;
  final String mode;
  final String type;

  Map<String, dynamic> toJson() => {
        'path': path,
        'mode': mode,
        'type': type,
        'sha': sha,
      };
}

/// Metadata for a GitHub repository.
class GitHubRepoSummary {
  const GitHubRepoSummary({
    required this.id,
    required this.name,
    required this.fullName,
    required this.isPrivate,
    required this.defaultBranch,
    this.description,
    this.canPush = true,
    this.isEmpty = false,
    this.htmlUrl,
  });

  factory GitHubRepoSummary.fromJson(Map<String, dynamic> json) {
    final perms = json['permissions'] as Map<String, dynamic>?;
    final sizeKb = (json['size'] as num?)?.toInt();
    return GitHubRepoSummary(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      isPrivate: json['private'] as bool? ?? false,
      defaultBranch: json['default_branch'] as String? ?? 'main',
      description: json['description'] as String?,
      canPush: perms == null || (perms['push'] as bool? ?? false),
      isEmpty: sizeKb == 0,
      htmlUrl: json['html_url'] as String?,
    );
  }

  final int id;
  final String name;
  final String fullName;
  final bool isPrivate;
  final String defaultBranch;
  final String? description;
  final bool canPush;
  final bool isEmpty;
  final String? htmlUrl;
}

class GitHubRepoAlreadyExistsException implements Exception {
  const GitHubRepoAlreadyExistsException(this.repoName);
  final String repoName;

  @override
  String toString() => 'Repository "$repoName" already exists.';
}

class GitHubPrivateScopeRequiredException implements Exception {
  const GitHubPrivateScopeRequiredException([this.repoFullName]);
  final String? repoFullName;

  @override
  String toString() =>
      'Private repository access requires the repo scope. Re-authorize with private access.';
}

class GitDataException implements Exception {
  const GitDataException(this.message, {this.statusCode, this.responseBody});
  final String message;
  final int? statusCode;
  final dynamic responseBody;

  @override
  String toString() => message;
}

/// Single check outcome for the read-only GitHub "Test connection" panel.
class GitHubConnectionCheckItem {
  const GitHubConnectionCheckItem({
    required this.label,
    required this.passed,
    required this.detail,
    this.fixHint,
    this.needsPrivateReauth = false,
  });

  final String label;
  final bool passed;
  final String detail;
  final String? fixHint;
  final bool needsPrivateReauth;
}

/// Result of an atomic commit on GitHub.
class GitAtomicCommitResult {
  const GitAtomicCommitResult({
    required this.commitSha,
    required this.commitUrl,
  });

  final String commitSha;
  final String commitUrl;
}

/// Low-level Git Data API Client for atomic commits, empty-repo initialization,
/// rate-limit backoff, ref-moved retries, and read-only diagnostics.
class GitDataClient {
  GitDataClient({
    Dio? dio,
    CircuitBreaker? circuitBreaker,
    required Future<String?> Function() tokenProvider,
    Future<void> Function(Duration)? delayFn,
  })  : _dio = dio ??
            (Dio(
              BaseOptions(
                baseUrl: 'https://api.github.com',
                connectTimeout: AsyncTimeout.networkTimeout,
                receiveTimeout: AsyncTimeout.networkTimeout,
                sendTimeout: AsyncTimeout.networkTimeout,
                headers: const <String, String>{
                  'Accept': 'application/vnd.github+json',
                  'X-GitHub-Api-Version': kGithubApiVersion,
                  'User-Agent': 'CodeOrbit/1.0',
                },
              ),
            )..interceptors.add(const GitHubRedactingLogInterceptor())),
        _breaker = circuitBreaker ??
            CircuitBreaker(
              serviceName: 'github_git_data',
              failureThreshold: 5,
              resetTimeout: const Duration(seconds: 30),
            ),
        _tokenProvider = tokenProvider,
        _delayFn = delayFn ?? Future<void>.delayed;

  final Dio _dio;
  final CircuitBreaker _breaker;
  final Future<String?> Function() _tokenProvider;
  final Future<void> Function(Duration) _delayFn;
  static const _uuid = Uuid();

  Future<Options> _authOptions() async {
    final token = await _tokenProvider();
    if (token == null || token.isEmpty) {
      throw const GitDataException('Sign in again', statusCode: 401);
    }
    return Options(
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/vnd.github+json',
        'X-GitHub-Api-Version': kGithubApiVersion,
        'User-Agent': 'CodeOrbit/1.0',
      },
    );
  }

  static String _encodeRepoPath(String path) => path
      .split('/')
      .where((s) => s.isNotEmpty)
      .map(Uri.encodeComponent)
      .join('/');

  Duration? _extractRetryDelay(DioException e, int attempt) {
    final headers = e.response?.headers;
    final retryAfter =
        int.tryParse(headers?.value('retry-after')?.trim() ?? '');
    if (retryAfter != null && retryAfter > 0) {
      return Duration(seconds: retryAfter.clamp(1, 60));
    }
    final status = e.response?.statusCode;
    final remaining = headers?.value('x-ratelimit-remaining')?.trim();
    if (status == 429 || (status == 403 && remaining == '0')) {
      final resetSec =
          int.tryParse(headers?.value('x-ratelimit-reset')?.trim() ?? '');
      if (resetSec != null) {
        final waitMs = resetSec * 1000 - DateTime.now().millisecondsSinceEpoch;
        if (waitMs > 0 && waitMs <= 60000) {
          return Duration(milliseconds: waitMs);
        }
      }
      return Duration(seconds: 2 * (1 << attempt));
    }
    if (status != null && status >= 500 && status < 600) {
      return Duration(seconds: 1 << attempt);
    }
    return null;
  }

  Future<T> _runWithRetry<T>(Future<T> Function() fn) async {
    return _breaker.execute(() async {
      const maxAttempts = 3;
      for (var attempt = 0; attempt < maxAttempts; attempt++) {
        try {
          return await fn().timeout(AsyncTimeout.networkTimeout);
        } on TimeoutException {
          throw const GitDataException(
            'Request timed out after 15 seconds. Please try again.',
            statusCode: 408,
          );
        } on DioException catch (e) {
          final status = e.response?.statusCode;
          final bodyLower = e.response?.data?.toString().toLowerCase() ?? '';
          final isSecondaryRateLimit = status == 403 &&
              (bodyLower.contains('secondary rate') ||
                  e.response?.headers.value('retry-after') != null);
          final shouldRetry = attempt < maxAttempts - 1 &&
              (status == 429 ||
                  isSecondaryRateLimit ||
                  (status != null && status >= 500 && status < 600));
          if (shouldRetry) {
            final delay = _extractRetryDelay(e, attempt) ??
                Duration(seconds: 2 * (1 << attempt));
            await _delayFn(delay);
            continue;
          }
          rethrow;
        }
      }
      throw const GitDataException('GitHub request failed after retries.');
    });
  }

  /// Identifies repositories matching LeetCode / LeetHub naming conventions.
  static List<GitHubRepoSummary> findLeetHubCandidates(
    List<GitHubRepoSummary> repos,
  ) {
    return repos.where((repo) {
      final lower = repo.name.toLowerCase();
      return lower.contains('leethub') || lower.contains('leetcode');
    }).toList();
  }

  /// Lists repositories owned or accessible by the authenticated user where `push` is allowed
  /// with explicit pagination metadata.
  Future<({List<GitHubRepoSummary> repos, bool hasMore})>
      listUserRepositoriesPaged({
    int page = 1,
    int perPage = 30,
    String? operationId,
  }) async {
    final opId = operationId ?? _uuid.v4();
    AppLogger.instance.info(
      'git_list_repos',
      operationId: opId,
      feature: 'git_data_client',
      message: 'Fetching user repositories (page=$page, perPage=$perPage).',
    );

    return _runWithRetry(() async {
      final opts = await _authOptions();
      final response = await _dio.get<List<dynamic>>(
        '/user/repos',
        queryParameters: {
          'sort': 'updated',
          'page': page,
          'per_page': perPage,
          'affiliation': 'owner,collaborator,organization_member',
        },
        options: opts,
      );

      final linkHeader = response.headers.value('link') ?? '';
      final rawList = response.data ?? [];
      final hasMore =
          linkHeader.contains('rel="next"') || rawList.length >= perPage;
      final pushable = rawList
          .map((item) =>
              GitHubRepoSummary.fromJson(item as Map<String, dynamic>))
          .where((repo) => repo.canPush)
          .toList();
      return (repos: pushable, hasMore: hasMore);
    });
  }

  /// Lists ALL pushable repositories owned or accessible by the authenticated user
  /// by paging `/user/repos` until exhausted.
  Future<List<GitHubRepoSummary>> listUserRepositories({
    String? operationId,
  }) async {
    final allRepos = <GitHubRepoSummary>[];
    final seen = <String>{};
    var page = 1;
    var hasMore = true;
    while (hasMore && page <= 20) {
      final paged = await listUserRepositoriesPaged(
        page: page,
        perPage: 100,
        operationId: operationId,
      );
      for (final r in paged.repos) {
        if (seen.add(r.fullName.toLowerCase())) {
          allRepos.add(r);
        }
      }
      hasMore = paged.hasMore;
      page++;
    }
    return allRepos;
  }

  static String _assertSafeSegment(String value, String label) {
    final trimmed = value.trim();
    if (trimmed.isEmpty ||
        trimmed == '.' ||
        trimmed == '..' ||
        trimmed.contains('/') ||
        trimmed.contains(r'\') ||
        trimmed.contains('..') ||
        trimmed.contains('?')) {
      throw GitDataException('Invalid GitHub $label segment rejected.');
    }
    return trimmed;
  }

  /// Fetches repository metadata including default branch, empty state, and push permission.
  Future<GitHubRepoSummary> getRepository(
    String owner,
    String repo, {
    String? operationId,
  }) async {
    final safeOwner = _assertSafeSegment(owner, 'owner');
    final safeRepo = _assertSafeSegment(repo, 'repo');
    return _runWithRetry(() async {
      final opts = await _authOptions();
      final response = await _dio.get<Map<String, dynamic>>(
        '/repos/$safeOwner/$safeRepo',
        options: opts,
      );
      return GitHubRepoSummary.fromJson(response.data!);
    });
  }

  /// Verifies the repository exists and the signed-in user has push permission.
  Future<GitHubRepoSummary> verifyRepoAccess(
    String owner,
    String repo, {
    String? operationId,
  }) async {
    final summary = await getRepository(owner, repo, operationId: operationId);
    if (!summary.canPush) {
      throw const GitDataException(
        'No permission or rate limited',
        statusCode: 403,
      );
    }
    return summary;
  }

  static final RegExp _validRepoNameRegex = RegExp(r'^[A-Za-z0-9._-]{1,100}$');

  /// Creates a new repository (`auto_init: true` so a default branch exists)
  /// and confirms availability via a verifying `GET /repos/{owner}/{repo}`.
  Future<GitHubRepoSummary> createRepository({
    required String name,
    String? description,
    bool isPrivate = true,
    bool initReadme = true,
    String? operationId,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty ||
        trimmedName == '.' ||
        trimmedName == '..' ||
        !_validRepoNameRegex.hasMatch(trimmedName)) {
      throw const GitDataException(
        'Invalid repository name. Use 1-100 characters: letters, numbers, ".", "-", or "_".',
        statusCode: 422,
      );
    }

    final trimmedDescription = description?.trim() ?? '';
    final effectiveDescription = trimmedDescription.isNotEmpty
        ? trimmedDescription
        : 'Coding practice solutions synced by Code Orbit';

    return _runWithRetry(() async {
      final opts = await _authOptions();
      try {
        final response = await _dio.post<Map<String, dynamic>>(
          '/user/repos',
          data: {
            'name': trimmedName,
            'private': isPrivate,
            // Always initialize with a default commit/branch so pushes work immediately.
            'auto_init': true,
            'description': effectiveDescription,
          },
          options: opts,
        );
        if (response.statusCode != null &&
            response.statusCode != 201 &&
            response.statusCode != 200) {
          throw GitDataException(
            'Unexpected repository creation status: ${response.statusCode}',
            statusCode: response.statusCode,
          );
        }
        final created = GitHubRepoSummary.fromJson(response.data!);
        final parts = created.fullName.split('/');
        GitHubRepoSummary verified = created;
        if (parts.length == 2) {
          verified = await getRepository(
            parts[0],
            parts[1],
            operationId: operationId,
          );
          if (initReadme) {
            final readme = '# ${verified.name}\n\n'
                '$effectiveDescription\n\n'
                '| # | Title | Difficulty | Language | Date | Link |\n'
                '|---|---|---|---|---|---|\n';
            try {
              await putFileContent(
                owner: parts[0],
                repo: parts[1],
                branch: verified.defaultBranch,
                path: 'README.md',
                content: readme,
                message: 'Initialize Code Orbit repository README',
              );
            } catch (_) {
              // Auto-init README still exists if concurrent update hits rate/timing.
            }
          }
        }
        return verified;
      } on DioException catch (e) {
        if (e.response?.statusCode == 422) {
          final bodyText = e.response?.data?.toString().toLowerCase() ?? '';
          if (bodyText.contains('already exists')) {
            throw GitHubRepoAlreadyExistsException(trimmedName);
          }
        }
        if (e.response?.statusCode == 403 && isPrivate) {
          final scopeHeader = e.response?.headers.value('x-oauth-scopes') ?? '';
          if (!GitHubAuthClient.scopeIncludesRepo(scopeHeader)) {
            throw const GitHubPrivateScopeRequiredException();
          }
        }
        rethrow;
      }
    });
  }

  /// Runs the 6 read-only connection diagnostic checks for the Connected card.
  Future<List<GitHubConnectionCheckItem>> testConnectionChecks({
    required String owner,
    required String repo,
    required String branch,
    GitHubAuthClient? authClient,
  }) async {
    final checks = <GitHubConnectionCheckItem>[];
    final token = await _tokenProvider();
    if (token == null || token.isEmpty) {
      checks.add(
        const GitHubConnectionCheckItem(
          label: 'Token valid',
          passed: false,
          detail: 'No GitHub token stored',
          fixHint: 'Sign in with GitHub again.',
        ),
      );
      return checks;
    }

    GitHubUser? user;
    String? rateLimitRemaining;
    String? rateLimitTotal;
    String? rateResetText;
    try {
      final response = await _runWithRetry(() async {
        final opts = await _authOptions();
        return _dio.get<Map<String, dynamic>>(
          '/user',
          options: opts,
        );
      });
      final scopes = GitHubAuthClient.parseScopeHeader(
        response.headers.value('x-oauth-scopes'),
      );
      user = GitHubUser.fromJson(response.data!, grantedScopes: scopes);
      rateLimitRemaining = response.headers.value('x-ratelimit-remaining');
      rateLimitTotal = response.headers.value('x-ratelimit-limit');
      rateResetText = GitHubErrorMapper.formatRateLimitReset(response.headers);
      checks.add(
        GitHubConnectionCheckItem(
          label: 'Token valid',
          passed: true,
          detail: 'Signed in as @${user.login}',
        ),
      );
    } catch (e) {
      checks.add(
        GitHubConnectionCheckItem(
          label: 'Token valid',
          passed: false,
          detail: GitHubErrorMapper.toFriendlyMessage(e),
          fixHint: 'Disconnect and sign in again.',
        ),
      );
      return checks;
    }

    // Scope check
    final hasPrivate = user.hasPrivateAccess;
    final hasAnyRepoScope = user.hasPublicAccess;
    checks.add(
      GitHubConnectionCheckItem(
        label: 'Scope',
        passed: hasAnyRepoScope,
        detail: hasPrivate
            ? 'repo (public + private repositories)'
            : (hasAnyRepoScope
                ? 'public_repo (public repositories only)'
                : 'No repository scope detected'),
        fixHint: hasAnyRepoScope
            ? null
            : 'Re-authorize Code Orbit with repository permissions.',
      ),
    );

    if (owner.isEmpty || repo.isEmpty) {
      checks.add(
        const GitHubConnectionCheckItem(
          label: 'Repo reachable',
          passed: false,
          detail: 'No repository selected',
          fixHint: 'Select or create a repository below.',
        ),
      );
      return checks;
    }

    // Repo reachable + push permission
    GitHubRepoSummary? repoSummary;
    try {
      repoSummary = await getRepository(owner, repo);
      checks.add(
        GitHubConnectionCheckItem(
          label: 'Repo reachable',
          passed: true,
          detail:
              '${repoSummary.fullName} (${repoSummary.isPrivate ? 'Private' : 'Public'})',
        ),
      );

      final pushOk = repoSummary.canPush &&
          (!repoSummary.isPrivate || user.hasPrivateAccess);
      checks.add(
        GitHubConnectionCheckItem(
          label: 'Push permission',
          passed: pushOk,
          detail: pushOk
              ? 'Write access confirmed'
              : (!user.hasPrivateAccess && repoSummary.isPrivate
                  ? 'Private repository requires repo scope'
                  : 'Read-only access on $owner/$repo'),
          fixHint: pushOk
              ? null
              : (!user.hasPrivateAccess && repoSummary.isPrivate
                  ? 'Tap Re-authorize with private access.'
                  : 'Request write access or pick another repository.'),
          needsPrivateReauth: !user.hasPrivateAccess && repoSummary.isPrivate,
        ),
      );
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final is404WithPublicOnly = status == 404 && !user.hasPrivateAccess;
      checks.add(
        GitHubConnectionCheckItem(
          label: 'Repo reachable',
          passed: false,
          detail: GitHubErrorMapper.toFriendlyMessage(e),
          fixHint: is404WithPublicOnly
              ? 'If this is a private repo, tap Re-authorize with private access.'
              : 'Check the owner/repo name or organization OAuth approval.',
          needsPrivateReauth: is404WithPublicOnly,
        ),
      );
      checks.add(
        const GitHubConnectionCheckItem(
          label: 'Push permission',
          passed: false,
          detail: 'Skipped (repository unreachable)',
          fixHint: 'Connect a reachable repository first.',
        ),
      );
    }

    // Branch exists check (read-only)
    if (repoSummary != null) {
      final targetBranch =
          branch.isNotEmpty ? branch : repoSummary.defaultBranch;
      final refSha = await getRef(owner, repo, 'heads/$targetBranch');
      if (refSha != null) {
        checks.add(
          GitHubConnectionCheckItem(
            label: 'Branch exists',
            passed: true,
            detail: '$targetBranch (${refSha.substring(0, 7)})',
          ),
        );
      } else {
        checks.add(
          GitHubConnectionCheckItem(
            label: 'Branch exists',
            passed: repoSummary.isEmpty,
            detail: repoSummary.isEmpty
                ? 'Empty repo ($targetBranch will be initialized on first push)'
                : 'Branch "$targetBranch" not found',
            fixHint: repoSummary.isEmpty
                ? null
                : 'Reconnect the repository to refresh its default branch.',
          ),
        );
      }
    }

    // Rate limit check
    final rem = int.tryParse(rateLimitRemaining ?? '');
    final lim = int.tryParse(rateLimitTotal ?? '');
    checks.add(
      GitHubConnectionCheckItem(
        label: 'Rate limit left',
        passed: rem == null || rem > 0,
        detail: (rem != null && lim != null)
            ? '$rem / $lim remaining${rateResetText != null ? ' (resets $rateResetText)' : ''}'
            : 'Available',
        fixHint: (rem != null && rem == 0)
            ? 'Wait until ${rateResetText ?? 'rate limit resets'} before pushing.'
            : null,
      ),
    );

    return checks;
  }

  /// Fetches existing file content + SHA from the GitHub Contents API (`null` on 404).
  Future<({String sha, String content})?> getFileContent({
    required String owner,
    required String repo,
    required String branch,
    required String path,
  }) async {
    final safeOwner = _assertSafeSegment(owner, 'owner');
    final safeRepo = _assertSafeSegment(repo, 'repo');
    final safeBranch = branch.trim();
    if (safeBranch.isEmpty || safeBranch.contains('..')) {
      throw const GitDataException('Invalid GitHub branch name.');
    }
    try {
      return await _runWithRetry(() async {
        final opts = await _authOptions();
        final encodedPath = _encodeRepoPath(path);
        final response = await _dio.get<Map<String, dynamic>>(
          '/repos/$safeOwner/$safeRepo/contents/$encodedPath',
          queryParameters: {'ref': safeBranch},
          options: opts,
        );
        final data = response.data;
        if (data == null) return null;
        final sha = data['sha'] as String?;
        if (sha == null) return null;
        final rawContent = data['content'] as String? ?? '';
        final sanitized = rawContent.replaceAll('\n', '').replaceAll('\r', '');
        final decoded =
            sanitized.isEmpty ? '' : utf8.decode(base64.decode(sanitized));
        return (sha: sha, content: decoded);
      });
    } on DioException catch (e) {
      if (e.response?.statusCode == 404 || e.response?.statusCode == 409) {
        return null;
      }
      rethrow;
    }
  }

  String _assertValidTreePath(String rawPath) {
    final error = GitHubPathBuilder.validateRepoPath(rawPath);
    if (error != null) {
      throw GitDataException('Unsafe GitHub repository path rejected: $error');
    }
    return GitHubPathBuilder.validateAndNormalizeRepoPath(rawPath);
  }

  /// Creates or updates a single file via GitHub Contents API
  /// (`PUT /repos/{owner}/{repo}/contents/{path}`).
  Future<({String commitSha, String? commitUrl, String? contentSha})>
      putFileContent({
    required String owner,
    required String repo,
    required String branch,
    required String path,
    required String content,
    required String message,
    String? sha,
    String? authorName,
    String? authorEmail,
  }) async {
    final safePath = _assertValidTreePath(path);
    return _runWithRetry(() async {
      final opts = await _authOptions();
      final encodedPath = _encodeRepoPath(safePath);
      String? resolvedSha = sha;
      if (resolvedSha == null) {
        final existing = await getFileContent(
          owner: owner,
          repo: repo,
          branch: branch,
          path: safePath,
        );
        if (existing != null && existing.content == content) {
          return (
            commitSha: '',
            commitUrl: null,
            contentSha: existing.sha,
          );
        }
        resolvedSha = existing?.sha;
      }

      Future<Response<Map<String, dynamic>>> sendPut(String? currentSha) {
        final payload = <String, dynamic>{
          'message': message,
          'content': base64Encode(utf8.encode(content)),
          'branch': branch,
          if (currentSha != null) 'sha': currentSha,
          if (authorName != null &&
              authorName.trim().isNotEmpty &&
              authorEmail != null &&
              authorEmail.trim().isNotEmpty) ...{
            'author': {
              'name': authorName.trim(),
              'email': authorEmail.trim(),
            },
            'committer': {
              'name': authorName.trim(),
              'email': authorEmail.trim(),
            },
          },
        };
        return _dio.put<Map<String, dynamic>>(
          '/repos/$owner/$repo/contents/$encodedPath',
          data: payload,
          options: opts,
        );
      }

      Response<Map<String, dynamic>> response;
      try {
        response = await sendPut(resolvedSha);
      } on DioException catch (e) {
        final code = e.response?.statusCode;
        if (code == 409 || code == 422) {
          final refreshed = await getFileContent(
            owner: owner,
            repo: repo,
            branch: branch,
            path: safePath,
          );
          if (refreshed != null && refreshed.content == content) {
            return (
              commitSha: '',
              commitUrl: null,
              contentSha: refreshed.sha,
            );
          }
          response = await sendPut(refreshed?.sha);
        } else {
          rethrow;
        }
      }
      final data = response.data ?? <String, dynamic>{};
      final commitObj = data['commit'] as Map<String, dynamic>?;
      final contentObj = data['content'] as Map<String, dynamic>?;
      return (
        commitSha: (commitObj?['sha'] as String?) ?? '',
        commitUrl: commitObj?['html_url'] as String?,
        contentSha: contentObj?['sha'] as String?,
      );
    });
  }

  /// Creates a blob safely via UTF-8 or base64 encoding and returns its SHA.
  Future<String> createBlob(
    String owner,
    String repo,
    String content, {
    bool isBase64 = false,
    String? operationId,
  }) async {
    return _runWithRetry(() async {
      final opts = await _authOptions();
      final encoded = isBase64 ? content : base64Encode(utf8.encode(content));
      final response = await _dio.post<Map<String, dynamic>>(
        '/repos/$owner/$repo/git/blobs',
        data: {
          'content': encoded,
          'encoding': 'base64',
        },
        options: opts,
      );
      return response.data!['sha'] as String;
    });
  }

  /// Gets the commit SHA of a given reference (e.g. `heads/main`).
  /// Returns `null` if the repository/branch has no commits yet (HTTP 404/409).
  Future<String?> getRef(
    String owner,
    String repo,
    String ref, {
    String? operationId,
  }) async {
    final safeOwner = _assertSafeSegment(owner, 'owner');
    final safeRepo = _assertSafeSegment(repo, 'repo');
    if (ref.trim().isEmpty || ref.contains('..')) {
      throw const GitDataException('Invalid GitHub ref rejected.');
    }
    try {
      return await _runWithRetry(() async {
        final opts = await _authOptions();
        final response = await _dio.get<Map<String, dynamic>>(
          '/repos/$safeOwner/$safeRepo/git/ref/$ref',
          options: opts,
        );
        final obj = response.data!['object'] as Map<String, dynamic>;
        return obj['sha'] as String;
      });
    } on DioException catch (e) {
      if (e.response?.statusCode == 404 || e.response?.statusCode == 409) {
        return null;
      }
      rethrow;
    }
  }

  /// Gets the tree SHA of a specific commit.
  Future<String> getCommitTree(
    String owner,
    String repo,
    String commitSha, {
    String? operationId,
  }) async {
    return _runWithRetry(() async {
      final opts = await _authOptions();
      final response = await _dio.get<Map<String, dynamic>>(
        '/repos/$owner/$repo/git/commits/$commitSha',
        options: opts,
      );
      final tree = response.data!['tree'] as Map<String, dynamic>;
      return tree['sha'] as String;
    });
  }

  /// Creates a Git tree with given entries.
  Future<String> createTree(
    String owner,
    String repo,
    List<GitTreeEntry> entries, {
    String? baseTreeSha,
    String? operationId,
  }) async {
    final normalizedEntries = entries
        .map(
          (e) => GitTreeEntry(
            path: _assertValidTreePath(e.path),
            sha: e.sha,
            mode: e.mode,
            type: e.type,
          ),
        )
        .toList();
    return _runWithRetry(() async {
      final opts = await _authOptions();
      final payload = <String, dynamic>{
        'tree': normalizedEntries.map((e) => e.toJson()).toList(),
      };
      if (baseTreeSha != null && baseTreeSha.isNotEmpty) {
        payload['base_tree'] = baseTreeSha;
      }

      final response = await _dio.post<Map<String, dynamic>>(
        '/repos/$owner/$repo/git/trees',
        data: payload,
        options: opts,
      );
      return response.data!['sha'] as String;
    });
  }

  /// Creates a Git commit with author (real solve date) and committer (now).
  Future<String> createCommit(
    String owner,
    String repo, {
    required String message,
    required String treeSha,
    required List<String> parentShas,
    String? authorName,
    String? authorEmail,
    DateTime? authorDate,
    DateTime? committerDate,
    String? operationId,
  }) async {
    return _runWithRetry(() async {
      final opts = await _authOptions();
      final hasIdentity = authorName != null &&
          authorName.trim().isNotEmpty &&
          authorEmail != null &&
          authorEmail.trim().isNotEmpty;
      final commitNow =
          (committerDate ?? DateTime.now()).toUtc().toIso8601String();
      final authoredAt =
          (authorDate ?? DateTime.now()).toUtc().toIso8601String();

      final response = await _dio.post<Map<String, dynamic>>(
        '/repos/$owner/$repo/git/commits',
        data: {
          'message': message,
          'tree': treeSha,
          'parents': parentShas,
          if (hasIdentity) ...{
            'author': {
              'name': authorName.trim(),
              'email': authorEmail.trim(),
              'date': authoredAt,
            },
            'committer': {
              'name': authorName.trim(),
              'email': authorEmail.trim(),
              'date': commitNow,
            },
          },
        },
        options: opts,
      );
      return response.data!['sha'] as String;
    });
  }

  /// Updates an existing reference (never force-pushes).
  Future<void> updateRef(
    String owner,
    String repo,
    String ref,
    String newCommitSha, {
    bool force = false,
    String? operationId,
  }) async {
    await _runWithRetry(() async {
      final opts = await _authOptions();
      await _dio.patch<Map<String, dynamic>>(
        '/repos/$owner/$repo/git/refs/$ref',
        data: {
          'sha': newCommitSha,
          'force': false,
        },
        options: opts,
      );
    });
  }

  /// Performs a complete atomic commit via the Git Data API (`blobs -> tree ->
  /// commit -> updateRef`) so solution code + folder README + root README land
  /// in a single commit.
  ///
  /// - Empty repositories (0 commits, `getRef == null`) are initialized first
  ///   via the Contents API (`PUT README.md`) because the Git Data API returns 409
  ///   on unborn branches.
  /// - If `updateRef` hits `409` or `422` (head moved concurrently), refetches the
  ///   head ref once, rebuilds tree+commit on the new parent, and retries once.
  Future<GitAtomicCommitResult> commitFilesAtomically({
    required String owner,
    required String repo,
    required String branch,
    required String commitMessage,
    required Map<String, String> textFiles,
    Map<String, String> binaryBase64Files = const {},
    String? authorName,
    String? authorEmail,
    DateTime? authorDate,
    String? operationId,
  }) async {
    final opId = operationId ?? _uuid.v4();
    final sw = Stopwatch()..start();

    AppLogger.instance.info(
      'git_atomic_commit_start',
      operationId: opId,
      feature: 'git_data_client',
      message:
          'Starting atomic commit of ${textFiles.length + binaryBase64Files.length} files to $owner/$repo:$branch',
    );

    try {
      final branchRef = 'heads/$branch';
      var currentCommitSha =
          await getRef(owner, repo, branchRef, operationId: opId);

      // Empty repository handling: Contents API bootstrap first, then Git Data API.
      if (currentCommitSha == null) {
        final seedReadme = textFiles['README.md'] ??
            '# $repo\n\nCoding practice solutions synced by Code Orbit.\n';
        final initRes = await putFileContent(
          owner: owner,
          repo: repo,
          branch: branch,
          path: 'README.md',
          content: seedReadme,
          message: 'Initialize Code Orbit repository README',
          authorName: authorName,
          authorEmail: authorEmail,
        );
        currentCommitSha =
            await getRef(owner, repo, branchRef, operationId: opId) ??
                initRes.commitSha;
        if (currentCommitSha.isEmpty) {
          throw const GitDataException(
            'Could not initialize empty repository.',
          );
        }
      }

      // Validate all target repository paths before uploading any blobs or creating trees.
      final validatedTextPaths = <String, String>{
        for (final entry in textFiles.entries)
          _assertValidTreePath(entry.key): entry.value,
      };
      final validatedBinaryPaths = <String, String>{
        for (final entry in binaryBase64Files.entries)
          _assertValidTreePath(entry.key): entry.value,
      };

      // Upload blobs once (reused even if updateRef needs one ref-moved retry).
      final treeEntries = <GitTreeEntry>[];
      for (final entry in validatedTextPaths.entries) {
        final blobSha = await createBlob(
          owner,
          repo,
          entry.value,
          operationId: opId,
        );
        treeEntries.add(GitTreeEntry(path: entry.key, sha: blobSha));
      }
      for (final entry in validatedBinaryPaths.entries) {
        final blobSha = await createBlob(
          owner,
          repo,
          entry.value,
          isBase64: true,
          operationId: opId,
        );
        treeEntries.add(GitTreeEntry(path: entry.key, sha: blobSha));
      }

      Future<String> createAndMoveRef(String parentSha) async {
        final baseTreeSha = await getCommitTree(
          owner,
          repo,
          parentSha,
          operationId: opId,
        );
        final treeSha = await createTree(
          owner,
          repo,
          treeEntries,
          baseTreeSha: baseTreeSha,
          operationId: opId,
        );
        if (treeSha == baseTreeSha) {
          return parentSha;
        }
        final newCommitSha = await createCommit(
          owner,
          repo,
          message: commitMessage,
          treeSha: treeSha,
          parentShas: [parentSha],
          authorName: authorName,
          authorEmail: authorEmail,
          authorDate: authorDate,
          committerDate: DateTime.now(),
          operationId: opId,
        );
        await updateRef(
          owner,
          repo,
          branchRef,
          newCommitSha,
          force: false,
          operationId: opId,
        );
        return newCommitSha;
      }

      String finalCommitSha;
      try {
        finalCommitSha = await createAndMoveRef(currentCommitSha);
      } on DioException catch (e) {
        final status = e.response?.statusCode;
        if (status == 409 || status == 422) {
          // Head ref moved concurrently: refetch head once and retry.
          final refreshedHead =
              await getRef(owner, repo, branchRef, operationId: opId);
          if (refreshedHead == null) rethrow;
          finalCommitSha = await createAndMoveRef(refreshedHead);
        } else {
          rethrow;
        }
      }

      sw.stop();
      AppLogger.instance.info(
        'git_atomic_commit_success',
        operationId: opId,
        feature: 'git_data_client',
        durationMs: sw.elapsedMilliseconds,
        message: 'Atomic commit successful: SHA $finalCommitSha',
      );

      return GitAtomicCommitResult(
        commitSha: finalCommitSha,
        commitUrl: 'https://github.com/$owner/$repo/commit/$finalCommitSha',
      );
    } catch (e, stack) {
      sw.stop();
      AppLogger.instance.error(
        'git_atomic_commit_failed',
        operationId: opId,
        feature: 'git_data_client',
        durationMs: sw.elapsedMilliseconds,
        error: e,
        stackTrace: stack,
      );
      rethrow;
    }
  }

  /// Creates a new reference pointing to a commit.
  Future<void> createRef(
    String owner,
    String repo,
    String ref,
    String commitSha, {
    String? operationId,
  }) async {
    await _runWithRetry(() async {
      final opts = await _authOptions();
      await _dio.post<Map<String, dynamic>>(
        '/repos/$owner/$repo/git/refs',
        data: {
          'ref': ref.startsWith('refs/') ? ref : 'refs/$ref',
          'sha': commitSha,
        },
        options: opts,
      );
    });
  }

  /// Recursively retrieves the tree of a repository branch.
  /// If GitHub reports `truncated: true` on large repositories, falls back to
  /// breadth-first subtree pagination via `/git/trees/{sha}` so no entries are
  /// silently dropped.
  Future<({List<Map<String, dynamic>> entries, bool truncated})>
      getTreeRecursive(
    String owner,
    String repo,
    String treeShaOrBranch, {
    String? operationId,
  }) async {
    final safeOwner = _assertSafeSegment(owner, 'owner');
    final safeRepo = _assertSafeSegment(repo, 'repo');
    final safeRef = Uri.encodeComponent(treeShaOrBranch.trim());
    if (safeRef.isEmpty || treeShaOrBranch.contains('..')) {
      throw const GitDataException('Invalid GitHub branch or tree ref.');
    }

    final initial = await _runWithRetry(() async {
      final opts = await _authOptions();
      final response = await _dio.get<Map<String, dynamic>>(
        '/repos/$safeOwner/$safeRepo/git/trees/$safeRef?recursive=1',
        options: opts,
      );
      return response.data!;
    });

    final rawTree = (initial['tree'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .toList();
    final truncated = initial['truncated'] as bool? ?? false;
    if (!truncated) {
      return (entries: rawTree, truncated: false);
    }

    // Fallback: walk non-recursive subtrees to avoid GitHub's recursive cap.
    final collected = <Map<String, dynamic>>[];
    final visitedTreeShas = <String>{};
    final queue = <({String shaOrRef, String prefix})>[
      (shaOrRef: safeRef, prefix: ''),
    ];
    var remainingTruncated = false;

    while (queue.isNotEmpty) {
      final node = queue.removeAt(0);
      final encodedSha = Uri.encodeComponent(node.shaOrRef);
      try {
        final nodeData = await _runWithRetry(() async {
          final opts = await _authOptions();
          final resp = await _dio.get<Map<String, dynamic>>(
            '/repos/$safeOwner/$safeRepo/git/trees/$encodedSha',
            options: opts,
          );
          return resp.data!;
        });
        if (nodeData['truncated'] == true) {
          remainingTruncated = true;
        }
        final children = (nodeData['tree'] as List<dynamic>? ?? <dynamic>[])
            .whereType<Map<String, dynamic>>();
        for (final child in children) {
          final childPath = child['path'] as String? ?? '';
          final childType = child['type'] as String? ?? '';
          final childSha = child['sha'] as String? ?? '';
          if (childPath.isEmpty) continue;
          final fullPath =
              node.prefix.isEmpty ? childPath : '${node.prefix}/$childPath';
          final cloned = Map<String, dynamic>.from(child)..['path'] = fullPath;
          collected.add(cloned);
          if (childType == 'tree' &&
              childSha.isNotEmpty &&
              visitedTreeShas.add(childSha)) {
            queue.add((shaOrRef: childSha, prefix: fullPath));
          }
        }
      } catch (_) {
        remainingTruncated = true;
      }
    }

    return (
      entries: collected.isNotEmpty ? collected : rawTree,
      truncated: remainingTruncated,
    );
  }

  /// Retrieves the raw text content of a Git blob by its SHA.
  Future<String> getBlobContent(
    String owner,
    String repo,
    String fileSha, {
    String? operationId,
  }) async {
    final safeOwner = _assertSafeSegment(owner, 'owner');
    final safeRepo = _assertSafeSegment(repo, 'repo');
    final safeSha = _assertSafeSegment(fileSha, 'fileSha');
    return _runWithRetry(() async {
      final opts = await _authOptions();
      final response = await _dio.get<Map<String, dynamic>>(
        '/repos/$safeOwner/$safeRepo/git/blobs/$safeSha',
        options: opts,
      );
      final data = response.data!;
      final content = data['content'] as String? ?? '';
      final encoding = data['encoding'] as String? ?? 'base64';
      if (encoding == 'base64') {
        final sanitized = content.replaceAll('\n', '').replaceAll('\r', '');
        return utf8.decode(base64.decode(sanitized));
      }
      return content;
    });
  }

  /// Retrieves the latest commit date for a specific repository path.
  Future<DateTime?> getPathCommitDate(
    String owner,
    String repo,
    String path, {
    String? operationId,
  }) async {
    final safeOwner = _assertSafeSegment(owner, 'owner');
    final safeRepo = _assertSafeSegment(repo, 'repo');
    try {
      return await _runWithRetry(() async {
        final opts = await _authOptions();
        final response = await _dio.get<List<dynamic>>(
          '/repos/$safeOwner/$safeRepo/commits',
          queryParameters: {'path': path, 'per_page': 1},
          options: opts,
        );
        final list = response.data;
        if (list != null && list.isNotEmpty) {
          final commitObj = list.first as Map<String, dynamic>;
          final commit = commitObj['commit'] as Map<String, dynamic>?;
          final author = commit?['author'] as Map<String, dynamic>?;
          final dateStr = author?['date'] as String?;
          if (dateStr != null) {
            return DateTime.tryParse(dateStr);
          }
        }
        return null;
      });
    } catch (_) {}
    return null;
  }
}
