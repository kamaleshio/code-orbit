import 'dart:async';
import 'dart:io';

import 'package:codeorbit/core/utils/async_timeout.dart';
import 'package:codeorbit/features/integrations/data/github/git_data_client.dart';
import 'package:codeorbit/features/integrations/data/github/github_auth_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Parsed GitHub repository target `(owner, repo)`.
@immutable
class ParsedGitHubRepo {
  const ParsedGitHubRepo({
    required this.owner,
    required this.repo,
  });

  final String owner;
  final String repo;

  String get fullName => '$owner/$repo';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParsedGitHubRepo && owner == other.owner && repo == other.repo;

  @override
  int get hashCode => Object.hash(owner, repo);
}

/// Parses GitHub repository references from full HTTPS/HTTP links or `owner/repo`.
class GitHubRepoLinkParser {
  const GitHubRepoLinkParser._();

  static final RegExp _ownerPattern =
      RegExp(r'^[A-Za-z0-9](?:[A-Za-z0-9]|-(?=[A-Za-z0-9])){0,38}$');
  static final RegExp _repoPattern = RegExp(r'^[A-Za-z0-9._-]{1,100}$');

  static ParsedGitHubRepo? parse(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty || trimmed.contains(RegExp(r'\s'))) {
      return null;
    }

    String candidate = trimmed;

    if (candidate.startsWith('git@github.com:')) {
      candidate = candidate.substring('git@github.com:'.length);
    } else if (candidate.contains('://')) {
      final uri = Uri.tryParse(candidate);
      if (uri == null ||
          (uri.scheme != 'https' && uri.scheme != 'http') ||
          uri.host.toLowerCase() != 'github.com') {
        return null;
      }
      candidate = uri.path;
    } else if (candidate.toLowerCase().startsWith('github.com/')) {
      candidate = candidate.substring('github.com/'.length);
    }

    // Strip leading/trailing slashes and `.git` suffix.
    candidate = candidate.replaceAll(RegExp(r'^/+|/+$'), '');
    if (candidate.toLowerCase().endsWith('.git')) {
      candidate = candidate.substring(0, candidate.length - 4);
      candidate = candidate.replaceAll(RegExp(r'/+$'), '');
    }

    final segments = candidate.split('/').where((s) => s.isNotEmpty).toList();
    if (segments.length != 2) {
      return null;
    }

    final owner = segments[0];
    final repo = segments[1];
    if (repo == '.' || repo == '..') {
      return null;
    }
    if (!_ownerPattern.hasMatch(owner) || !_repoPattern.hasMatch(repo)) {
      return null;
    }

    return ParsedGitHubRepo(owner: owner, repo: repo);
  }
}

/// Maps HTTP/Dio/auth failures into concise, human-friendly messages without
/// exposing stack traces, URLs, or internal library text.
class GitHubErrorMapper {
  const GitHubErrorMapper._();

  static String? formatRateLimitReset(Headers? headers) {
    if (headers == null) return null;
    final retryAfterRaw = headers.value('retry-after')?.trim();
    if (retryAfterRaw != null) {
      final seconds = int.tryParse(retryAfterRaw);
      if (seconds != null && seconds > 0) {
        final resetLocal =
            DateTime.now().add(Duration(seconds: seconds)).toLocal();
        return '${resetLocal.hour.toString().padLeft(2, '0')}:${resetLocal.minute.toString().padLeft(2, '0')}';
      }
    }
    final resetEpochRaw = headers.value('x-ratelimit-reset')?.trim();
    if (resetEpochRaw != null) {
      final epochSec = int.tryParse(resetEpochRaw);
      if (epochSec != null && epochSec > 0) {
        final resetLocal = DateTime.fromMillisecondsSinceEpoch(
          epochSec * 1000,
          isUtc: true,
        ).toLocal();
        return '${resetLocal.hour.toString().padLeft(2, '0')}:${resetLocal.minute.toString().padLeft(2, '0')}';
      }
    }
    return null;
  }

  static bool isOrgOAuthRestriction(Object? body) {
    if (body == null) return false;
    final text = body.toString().toLowerCase();
    return text.contains('organization') &&
        (text.contains('oauth') ||
            text.contains('access restriction') ||
            text.contains('approval') ||
            text.contains('enabled o'));
  }

  static bool isConnectivityDioError(DioException error) {
    if (error.response != null &&
        error.type == DioExceptionType.badResponse) {
      return false;
    }
    return error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.error is SocketException ||
        error.error is HandshakeException;
  }

  static String mapHttpStatus(
    int? status, {
    Headers? headers,
    Object? responseBody,
  }) {
    if (status == 401) return 'Sign in again';
    if (status == 403) {
      if (isOrgOAuthRestriction(responseBody)) {
        return 'Your organization has not approved Code Orbit yet — open the organization OAuth request on GitHub and click Request/Approve.';
      }
      final remaining = headers?.value('x-ratelimit-remaining')?.trim();
      final bodyLower = responseBody?.toString().toLowerCase() ?? '';
      final isRateLimit = remaining == '0' ||
          headers?.value('retry-after') != null ||
          bodyLower.contains('rate limit');
      if (isRateLimit) {
        final resetAt = formatRateLimitReset(headers);
        if (resetAt != null) {
          return 'No permission or rate limited (try again at $resetAt)';
        }
      }
      return 'No permission or rate limited';
    }
    if (status == 404) {
      return 'Repo not found, or this sign-in cannot see it (private repos need private access)';
    }
    if (status == 409 || status == 422) {
      return 'GitHub rejected the file (conflict). Retrying';
    }
    if (status != null && status >= 500 && status < 600) {
      return 'GitHub is having problems';
    }
    return 'GitHub request failed ($status). Please try again.';
  }

  static String toFriendlyMessage(Object error) {
    if (error is TimeoutException || error is OperationTimeoutException) {
      return 'Request timed out after 15 seconds. Please try again.';
    }

    if (error is GitHubRepoAlreadyExistsException) {
      return 'A repository named "${error.repoName}" already exists on your account.';
    }

    if (error is GitHubAuthExpiredException) {
      return 'Verification code expired. Request a new code to sign in.';
    }

    if (error is GitHubAuthDeniedException) {
      return 'Access was denied on GitHub. Try signing in again.';
    }

    if (error is GitHubAuthException) {
      switch (error.errorCode) {
        case 'MISSING_CLIENT_ID':
          return kDebugMode
              ? 'GitHub sign-in is not configured. Run with:\n${GitHubAuthClient.developerRunCommand}'
              : 'GitHub sign-in is not configured in this build.';
        case 'TIMEOUT':
          return 'Request timed out after 15 seconds. Please try again.';
        case 'expired_token':
          return 'Verification code expired. Request a new code to sign in.';
        case 'access_denied':
          return 'Access was denied on GitHub. Try signing in again.';
        case 'device_flow_disabled':
          return 'Device Flow is disabled for this GitHub OAuth app. Enable Device Flow in GitHub OAuth App settings.';
        case 'NETWORK_ERROR':
          return 'No internet. Will retry';
        case 'CANCELLED':
          return 'Sign-in cancelled.';
        case '401':
        case '403':
        case '404':
        case '409':
        case '422':
          final code = int.tryParse(error.errorCode!);
          if (error.message.isNotEmpty) return error.message;
          return mapHttpStatus(code);
      }
      return error.message.isNotEmpty
          ? error.message
          : 'Could not complete GitHub sign-in. Please try again.';
    }

    if (error is GitDataException) {
      if (error.statusCode != null) {
        if (error.message.isNotEmpty &&
            !error.message.contains('DioException') &&
            !error.message.contains('validateStatus')) {
          return error.message;
        }
        return mapHttpStatus(
          error.statusCode,
          responseBody: error.responseBody,
        );
      }
      return error.message.isNotEmpty
          ? error.message
          : 'GitHub request failed. Please try again.';
    }

    if (error is DioException) {
      final status = error.response?.statusCode;
      if (status != null) {
        return mapHttpStatus(
          status,
          headers: error.response?.headers,
          responseBody: error.response?.data,
        );
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        return 'Request timed out after 15 seconds. Please try again.';
      }
      if (isConnectivityDioError(error)) {
        return 'No internet. Will retry';
      }
      return 'Could not reach GitHub right now. Please try again.';
    }

    if (error is SocketException || error is HandshakeException) {
      return 'No internet. Will retry';
    }

    return 'Something went wrong with GitHub. Please try again.';
  }
}
