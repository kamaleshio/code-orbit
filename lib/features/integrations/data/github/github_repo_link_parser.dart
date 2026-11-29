import 'dart:io';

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

  static String toFriendlyMessage(Object error) {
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
          return 'GitHub sign-in is not configured in this build yet (kGithubClientId is empty).';
        case 'expired_token':
          return 'Verification code expired. Request a new code to sign in.';
        case 'access_denied':
          return 'Access was denied on GitHub. Try signing in again.';
        case 'NETWORK_ERROR':
          return 'No internet. Will retry';
        case 'CANCELLED':
          return 'Sign-in cancelled.';
      }
      if (error.message == 'Sign in again' ||
          error.message == 'No permission or rate limited' ||
          error.message == 'Repo not found' ||
          error.message == 'No internet. Will retry') {
        return error.message;
      }
      return error.message.isNotEmpty
          ? error.message
          : 'Could not complete GitHub sign-in. Please try again.';
    }

    if (error is GitDataException) {
      final code = error.statusCode;
      if (code == 401) return 'Sign in again';
      if (code == 403) return 'No permission or rate limited';
      if (code == 404) return 'Repo not found';
      if (error.message == 'Sign in again' ||
          error.message == 'No permission or rate limited' ||
          error.message == 'Repo not found' ||
          error.message == 'No internet. Will retry') {
        return error.message;
      }
      return error.message.isNotEmpty
          ? error.message
          : 'GitHub request failed. Please try again.';
    }

    if (error is DioException) {
      final status = error.response?.statusCode;
      if (status == 401) return 'Sign in again';
      if (status == 403) return 'No permission or rate limited';
      if (status == 404) return 'Repo not found';

      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.error is SocketException) {
        return 'No internet. Will retry';
      }
      if (status == 422) {
        return 'GitHub rejected the request. Check the repository name and try again.';
      }
      return 'Could not reach GitHub right now. Please try again.';
    }

    if (error is SocketException) {
      return 'No internet. Will retry';
    }

    return 'Something went wrong with GitHub. Please try again.';
  }
}
