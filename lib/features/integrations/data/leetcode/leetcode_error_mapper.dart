import 'dart:async';
import 'dart:io';

import 'package:codeorbit/core/utils/async_timeout.dart';
import 'package:dio/dio.dart';

/// Friendly exception raised when LeetCode synchronization fails or encounters
/// rate limits, offline state, or private profiles.
class LeetCodeSyncException implements Exception {
  const LeetCodeSyncException(this.message, {this.code = 'SYNC_ERROR'});

  final String message;
  final String code;

  @override
  String toString() => message;
}

/// Converts raw network/GraphQL errors into human-readable messages without
/// exposing stack traces or raw Dio exception strings.
class LeetCodeErrorMapper {
  const LeetCodeErrorMapper._();

  static String toFriendlyMessage(Object error) {
    if (error is TimeoutException || error is OperationTimeoutException) {
      return 'Request timed out after 15 seconds. Please try again.';
    }

    if (error is LeetCodeSyncException) {
      return error.message;
    }

    if (error is DioException) {
      final status = error.response?.statusCode;
      if (status == 429) {
        return 'Sync rate limit reached. Will retry automatically.';
      }
      if (status == 401 || status == 403) {
        return 'Authorization expired or denied. Reconnect GitHub to continue syncing.';
      }
      if (status != null && status >= 500) {
        return 'Sync service is temporarily unavailable. Try again shortly.';
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        return 'Request timed out after 15 seconds. Please try again.';
      }
      if (error.type == DioExceptionType.connectionError ||
          error.error is SocketException) {
        return 'No internet connection. Check your network and try again.';
      }
      return 'Could not complete LeetCode sync right now.';
    }

    if (error is SocketException) {
      return 'No internet connection. Check your network and try again.';
    }

    if (error is FormatException) {
      return 'Could not read export or repository data. Check the file format and try again.';
    }

    return 'Could not sync LeetCode data right now. Try again.';
  }
}
