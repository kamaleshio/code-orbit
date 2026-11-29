import 'dart:convert';

import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

/// Represents a single item in a Git tree.
class GitTreeEntry {
  const GitTreeEntry({
    required this.path,
    required this.sha,
    this.mode = '100644', // Normal file blob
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
  });

  factory GitHubRepoSummary.fromJson(Map<String, dynamic> json) {
    final perms = json['permissions'] as Map<String, dynamic>?;
    return GitHubRepoSummary(
      id: json['id'] as int,
      name: json['name'] as String,
      fullName: json['full_name'] as String,
      isPrivate: json['private'] as bool? ?? false,
      defaultBranch: json['default_branch'] as String? ?? 'main',
      description: json['description'] as String?,
      canPush: perms == null || (perms['push'] as bool? ?? false),
    );
  }

  final int id;
  final String name;
  final String fullName;
  final bool isPrivate;
  final String defaultBranch;
  final String? description;
  final bool canPush;
}

class GitHubRepoAlreadyExistsException implements Exception {
  const GitHubRepoAlreadyExistsException(this.repoName);
  final String repoName;

  @override
  String toString() => 'Repository "$repoName" already exists.';
}

class GitDataException implements Exception {
  const GitDataException(this.message, {this.statusCode, this.responseBody});
  final String message;
  final int? statusCode;
  final dynamic responseBody;

  @override
  String toString() => message;
}

/// Low-level Git Data API Client for atomic commits and repository management.
/// Uses the Git Data API (Blobs, Trees, Commits, Refs) instead of the high-level
/// Contents API to commit all problem files (code, README, memo, sketch) in a single commit.
class GitDataClient {
  GitDataClient({
    Dio? dio,
    CircuitBreaker? circuitBreaker,
    required Future<String?> Function() tokenProvider,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://api.github.com',
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 25),
                headers: <String, String>{
                  'Accept': 'application/vnd.github.v3+json',
                },
              ),
            ),
        _breaker = circuitBreaker ??
            CircuitBreaker(
              serviceName: 'github_git_data',
              failureThreshold: 4,
              resetTimeout: const Duration(seconds: 30),
            ),
        _tokenProvider = tokenProvider;

  final Dio _dio;
  final CircuitBreaker _breaker;
  final Future<String?> Function() _tokenProvider;
  static const _uuid = Uuid();

  Future<Options> _authOptions() async {
    final token = await _tokenProvider();
    if (token == null || token.isEmpty) {
      throw const GitDataException('Not authenticated with GitHub.');
    }
    return Options(
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/vnd.github.v3+json',
      },
    );
  }

  /// Lists repositories owned or accessible by the authenticated user.
  Future<List<GitHubRepoSummary>> listUserRepositories({
    String? operationId,
  }) async {
    final opId = operationId ?? _uuid.v4();
    AppLogger.instance.info(
      'git_list_repos',
      operationId: opId,
      feature: 'git_data_client',
      message: 'Fetching user repositories.',
    );

    return _breaker.execute(() async {
      final opts = await _authOptions();
      final response = await _dio.get<List<dynamic>>(
        '/user/repos',
        queryParameters: {
          'sort': 'updated',
          'per_page': 100,
          'affiliation': 'owner,collaborator',
        },
        options: opts,
      );

      final list = response.data ?? [];
      return list
          .map((item) =>
              GitHubRepoSummary.fromJson(item as Map<String, dynamic>))
          .toList();
    });
  }

  /// Fetches repository metadata including default branch and push permission.
  Future<GitHubRepoSummary> getRepository(
    String owner,
    String repo, {
    String? operationId,
  }) async {
    return _breaker.execute(() async {
      final opts = await _authOptions();
      final response = await _dio.get<Map<String, dynamic>>(
        '/repos/$owner/$repo',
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
        'No permission — push access is required for this repository.',
        statusCode: 403,
      );
    }
    return summary;
  }

  /// Creates a new repository on the authenticated user's account with a generated README.md.
  Future<GitHubRepoSummary> createRepository({
    required String name,
    bool isPrivate = true,
    String? operationId,
  }) async {
    return _breaker.execute(() async {
      final opts = await _authOptions();
      try {
        final response = await _dio.post<Map<String, dynamic>>(
          '/user/repos',
          data: {
            'name': name,
            'private': isPrivate,
            'auto_init': true,
            'description': 'Coding practice solutions synced by Code Orbit',
          },
          options: opts,
        );
        final summary = GitHubRepoSummary.fromJson(response.data!);
        final parts = summary.fullName.split('/');
        if (parts.length == 2) {
          final readme = '# ${summary.name}\n\n'
              'Coding practice solutions archived automatically by Code Orbit.\n\n'
              '| # | Problem | Difficulty | Language | Date |\n'
              '|---|---|---|---|---|\n';
          try {
            await putFileContent(
              owner: parts[0],
              repo: parts[1],
              branch: summary.defaultBranch,
              path: 'README.md',
              content: readme,
              message: 'Initialize Code Orbit repository README',
            );
          } catch (_) {
            // Repository was still initialized with GitHub's auto_init README.
          }
        }
        return summary;
      } on DioException catch (e) {
        if (e.response?.statusCode == 422) {
          final bodyText = e.response?.data?.toString().toLowerCase() ?? '';
          if (bodyText.contains('already exists')) {
            throw GitHubRepoAlreadyExistsException(name);
          }
        }
        rethrow;
      }
    });
  }

  /// Fetches existing file content + SHA from the GitHub Contents API (`null` on 404).
  Future<({String sha, String content})?> getFileContent({
    required String owner,
    required String repo,
    required String branch,
    required String path,
  }) async {
    try {
      final opts = await _authOptions();
      final response = await _dio.get<Map<String, dynamic>>(
        '/repos/$owner/$repo/contents/$path',
        queryParameters: {'ref': branch},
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
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null;
      }
      rethrow;
    }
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
    return _breaker.execute(() async {
      final opts = await _authOptions();
      String? resolvedSha = sha;
      if (resolvedSha == null) {
        final existing = await getFileContent(
          owner: owner,
          repo: repo,
          branch: branch,
          path: path,
        );
        resolvedSha = existing?.sha;
      }

      final payload = <String, dynamic>{
        'message': message,
        'content': base64Encode(utf8.encode(content)),
        'branch': branch,
        if (resolvedSha != null) 'sha': resolvedSha,
        if (authorName != null &&
            authorName.trim().isNotEmpty &&
            authorEmail != null &&
            authorEmail.trim().isNotEmpty)
          'committer': {
            'name': authorName.trim(),
            'email': authorEmail.trim(),
          },
      };

      final response = await _dio.put<Map<String, dynamic>>(
        '/repos/$owner/$repo/contents/$path',
        data: payload,
        options: opts,
      );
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

  /// Creates a blob and returns its SHA.
  Future<String> createBlob(
    String owner,
    String repo,
    String content, {
    bool isBase64 = false,
    String? operationId,
  }) async {
    return _breaker.execute(() async {
      final opts = await _authOptions();
      final response = await _dio.post<Map<String, dynamic>>(
        '/repos/$owner/$repo/git/blobs',
        data: {
          'content': content,
          'encoding': isBase64 ? 'base64' : 'utf-8',
        },
        options: opts,
      );
      return response.data!['sha'] as String;
    });
  }

  /// Gets the commit SHA of a given reference (e.g. `heads/main`).
  /// Returns `null` if the repository is empty (HTTP 404/409).
  Future<String?> getRef(
    String owner,
    String repo,
    String ref, {
    String? operationId,
  }) async {
    try {
      final opts = await _authOptions();
      final response = await _dio.get<Map<String, dynamic>>(
        '/repos/$owner/$repo/git/ref/$ref',
        options: opts,
      );
      final obj = response.data!['object'] as Map<String, dynamic>;
      return obj['sha'] as String;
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
    return _breaker.execute(() async {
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
    return _breaker.execute(() async {
      final opts = await _authOptions();
      final payload = <String, dynamic>{
        'tree': entries.map((e) => e.toJson()).toList(),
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

  /// Creates a Git commit.
  Future<String> createCommit(
    String owner,
    String repo, {
    required String message,
    required String treeSha,
    required List<String> parentShas,
    String? operationId,
  }) async {
    return _breaker.execute(() async {
      final opts = await _authOptions();
      final response = await _dio.post<Map<String, dynamic>>(
        '/repos/$owner/$repo/git/commits',
        data: {
          'message': message,
          'tree': treeSha,
          'parents': parentShas,
        },
        options: opts,
      );
      return response.data!['sha'] as String;
    });
  }

  /// Updates an existing reference to point to a new commit.
  Future<void> updateRef(
    String owner,
    String repo,
    String ref,
    String newCommitSha, {
    bool force = false,
    String? operationId,
  }) async {
    await _breaker.execute(() async {
      final opts = await _authOptions();
      await _dio.patch<Map<String, dynamic>>(
        '/repos/$owner/$repo/git/refs/$ref',
        data: {
          'sha': newCommitSha,
          'force': force,
        },
        options: opts,
      );
    });
  }

  /// Creates a new reference pointing to a commit (used for initial commit on empty repos).
  Future<void> createRef(
    String owner,
    String repo,
    String ref,
    String commitSha, {
    String? operationId,
  }) async {
    await _breaker.execute(() async {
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

  /// Performs a complete, single atomic commit containing all specified files.
  /// Handles both existing repositories and empty (unborn branch) repositories seamlessly.
  Future<String> commitFilesAtomically({
    required String owner,
    required String repo,
    required String branch,
    required String commitMessage,
    required Map<String, String> textFiles,
    Map<String, String> binaryBase64Files = const {},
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
      final treeEntries = <GitTreeEntry>[];

      // 1. Upload text files as blobs
      for (final entry in textFiles.entries) {
        final blobSha = await createBlob(
          owner,
          repo,
          entry.value,
          operationId: opId,
        );
        treeEntries.add(GitTreeEntry(path: entry.key, sha: blobSha));
      }

      // 2. Upload binary/base64 files as blobs
      for (final entry in binaryBase64Files.entries) {
        final blobSha = await createBlob(
          owner,
          repo,
          entry.value,
          isBase64: true,
          operationId: opId,
        );
        treeEntries.add(GitTreeEntry(path: entry.key, sha: blobSha));
      }

      // 3. Inspect existing branch ref
      final branchRef = 'heads/$branch';
      final currentCommitSha =
          await getRef(owner, repo, branchRef, operationId: opId);

      String treeSha;
      String newCommitSha;

      if (currentCommitSha != null) {
        // Repository has existing commits: fetch base tree
        final baseTreeSha = await getCommitTree(owner, repo, currentCommitSha,
            operationId: opId);

        // Create new tree with base_tree
        treeSha = await createTree(
          owner,
          repo,
          treeEntries,
          baseTreeSha: baseTreeSha,
          operationId: opId,
        );

        // Create commit with parent
        newCommitSha = await createCommit(
          owner,
          repo,
          message: commitMessage,
          treeSha: treeSha,
          parentShas: [currentCommitSha],
          operationId: opId,
        );

        // Update branch ref
        await updateRef(owner, repo, branchRef, newCommitSha,
            operationId: opId);
      } else {
        // Repository is EMPTY: Workaround 4b
        AppLogger.instance.info(
          'git_empty_repo_initial_commit',
          operationId: opId,
          feature: 'git_data_client',
          message:
              'Empty repository detected. Creating root commit without parents.',
        );

        // Create tree without base_tree
        treeSha = await createTree(owner, repo, treeEntries, operationId: opId);

        // Create initial root commit without parents
        newCommitSha = await createCommit(
          owner,
          repo,
          message: commitMessage,
          treeSha: treeSha,
          parentShas: [],
          operationId: opId,
        );

        // Create the branch ref
        await createRef(owner, repo, 'refs/heads/$branch', newCommitSha,
            operationId: opId);
      }

      sw.stop();
      AppLogger.instance.info(
        'git_atomic_commit_success',
        operationId: opId,
        feature: 'git_data_client',
        durationMs: sw.elapsedMilliseconds,
        message: 'Atomic commit successful: SHA $newCommitSha',
      );

      return newCommitSha;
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

  /// Recursively retrieves the entire tree of a repository branch.
  Future<({List<Map<String, dynamic>> entries, bool truncated})>
      getTreeRecursive(
    String owner,
    String repo,
    String treeShaOrBranch, {
    String? operationId,
  }) async {
    return _breaker.execute(() async {
      final opts = await _authOptions();
      final response = await _dio.get<Map<String, dynamic>>(
        '/repos/$owner/$repo/git/trees/$treeShaOrBranch?recursive=1',
        options: opts,
      );
      final data = response.data!;
      final tree = (data['tree'] as List<dynamic>? ?? <dynamic>[])
          .cast<Map<String, dynamic>>();
      final truncated = data['truncated'] as bool? ?? false;
      return (entries: tree, truncated: truncated);
    });
  }

  /// Retrieves the raw text content of a Git blob by its SHA.
  Future<String> getBlobContent(
    String owner,
    String repo,
    String fileSha, {
    String? operationId,
  }) async {
    return _breaker.execute(() async {
      final opts = await _authOptions();
      final response = await _dio.get<Map<String, dynamic>>(
        '/repos/$owner/$repo/git/blobs/$fileSha',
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
    try {
      final opts = await _authOptions();
      final response = await _dio.get<List<dynamic>>(
        '/repos/$owner/$repo/commits',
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
    } catch (_) {}
    return null;
  }
}
