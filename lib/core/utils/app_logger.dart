import 'dart:collection';
import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Supported log levels for structured JSON logging.
enum LogLevel {
  debug('DEBUG'),
  info('INFO'),
  warning('WARN'),
  error('ERROR');

  const LogLevel(this.name);
  final String name;
}

/// A structured, PII-free log record.
class LogRecord {
  const LogRecord({
    required this.timestamp,
    required this.level,
    required this.event,
    this.operationId,
    this.feature,
    this.message,
    this.durationMs,
    this.errorType,
    this.stackTrace,
  });

  final DateTime timestamp;
  final LogLevel level;
  final String event;
  final String? operationId;
  final String? feature;
  final String? message;
  final int? durationMs;
  final String? errorType;
  final String? stackTrace;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'timestamp': timestamp.toUtc().toIso8601String(),
      'level': level.name,
      'event': event,
      if (operationId != null) 'operationId': operationId,
      if (feature != null) 'feature': feature,
      if (durationMs != null) 'durationMs': durationMs,
      if (errorType != null) 'errorType': errorType,
      if (message != null) 'message': sanitize(message!),
      if (stackTrace != null) 'stackTrace': sanitize(stackTrace!),
    };
  }

  String toJsonString() => jsonEncode(toJson());

  static final RegExp _secretPattern = RegExp(
    r'''(Authorization\s*[:=]\s*(?:(?:Bearer|Basic|Token)\s+)?[^\s"';,\r\n]+|(?:Bearer|Basic|Token)\s+[^\s"';,\r\n]+|(?:Set-)?Cookie\s*[:=]\s*[^\r\n]+|gh[opurs]_[a-zA-Z0-9_]{10,}|github_pat_[a-zA-Z0-9_]{10,}|eyJ[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}(?:\.[A-Za-z0-9_-]*)?|-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----[\s\S]*?(?:-----END [A-Z0-9 ]*PRIVATE KEY-----|$)|(?:access_token|device_code|user_code|refresh_token|client_secret|LEETCODE_SESSION|session_id|x-csrftoken|csrftoken|x-api-key|github_token|password|passphrase|private_key|api_key|secret|solutionCode|solution_code)\s*[:=]\s*"?[^\s;,"'&]+"?|[?&](?:token|code|secret|auth|session|csrftoken)=[^\s&#]+|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}|\+[1-9]\d{6,14})''',
    caseSensitive: false,
  );

  static String sanitize(String input) {
    // Zero-PII & Secrets guard: redact any credentials/tokens and truncate freeform text
    final sanitized = input.replaceAll(_secretPattern, '[REDACTED]');
    if (sanitized.length > 200) {
      return '${sanitized.substring(0, 197)}...';
    }
    return sanitized;
  }

  /// Extracts a non-sensitive summary for arbitrary exceptions (including
  /// nested causes/Dio errors) without leaking headers, cookies, or tokens.
  static String describeErrorSafely(Object? error) {
    if (error == null) return '';
    return sanitize(error.toString());
  }

  LogRecord redactedCopy() {
    return LogRecord(
      timestamp: timestamp,
      level: level,
      event: event,
      operationId: operationId,
      feature: feature,
      message: message != null ? sanitize(message!) : null,
      durationMs: durationMs,
      errorType: errorType,
      stackTrace: stackTrace != null ? sanitize(stackTrace!) : null,
    );
  }

  @override
  String toString() => toJsonString();
}

/// Zero-dependency structured JSON logger with an in-memory ring buffer
/// and observable listeners for file rotation and real-time diagnostics.
class AppLogger {
  AppLogger._();
  static final AppLogger instance = AppLogger._();

  static const int maxBufferedRecords = 100;
  final DoubleLinkedQueue<LogRecord> _buffer = DoubleLinkedQueue<LogRecord>();
  final List<void Function(LogRecord)> _listeners = [];

  /// Allows tests to simulate release-mode log suppression deterministically.
  @visibleForTesting
  bool? releaseModeOverride;

  bool get _isReleaseLoggingPolicy => releaseModeOverride ?? kReleaseMode;

  List<LogRecord> get recentLogs => List.unmodifiable(_buffer);

  void addListener(void Function(LogRecord) listener) {
    _listeners.add(listener);
  }

  void removeListener(void Function(LogRecord) listener) {
    _listeners.remove(listener);
  }

  void clearBuffer() {
    _buffer.clear();
  }

  void log(LogRecord record) {
    if (_isReleaseLoggingPolicy && record.level == LogLevel.debug) {
      return;
    }
    final sanitized = record.redactedCopy();
    final safeRecord = _isReleaseLoggingPolicy && sanitized.stackTrace != null
        ? LogRecord(
            timestamp: sanitized.timestamp,
            level: sanitized.level,
            event: sanitized.event,
            operationId: sanitized.operationId,
            feature: sanitized.feature,
            message: sanitized.message,
            durationMs: sanitized.durationMs,
            errorType: sanitized.errorType,
          )
        : sanitized;
    if (_buffer.length >= maxBufferedRecords) {
      _buffer.removeFirst();
    }
    _buffer.addLast(safeRecord);

    for (final listener in _listeners) {
      try {
        listener(safeRecord);
      } catch (_) {
        // Listener failure must never crash logging
      }
    }
  }

  void debug(
    String event, {
    String? operationId,
    String? feature,
    String? message,
    int? durationMs,
  }) {
    log(
      LogRecord(
        timestamp: DateTime.now(),
        level: LogLevel.debug,
        event: event,
        operationId: operationId,
        feature: feature,
        message: message,
        durationMs: durationMs,
      ),
    );
  }

  void info(
    String event, {
    String? operationId,
    String? feature,
    String? message,
    int? durationMs,
  }) {
    log(
      LogRecord(
        timestamp: DateTime.now(),
        level: LogLevel.info,
        event: event,
        operationId: operationId,
        feature: feature,
        message: message,
        durationMs: durationMs,
      ),
    );
  }

  void warning(
    String event, {
    String? operationId,
    String? feature,
    String? message,
    int? durationMs,
    Object? error,
    StackTrace? stackTrace,
  }) {
    log(
      LogRecord(
        timestamp: DateTime.now(),
        level: LogLevel.warning,
        event: event,
        operationId: operationId,
        feature: feature,
        message: message ??
            (error != null ? LogRecord.describeErrorSafely(error) : null),
        durationMs: durationMs,
        errorType: error?.runtimeType.toString(),
        stackTrace: stackTrace?.toString(),
      ),
    );
  }

  void warn(
    String event, {
    String? operationId,
    String? feature,
    String? message,
    int? durationMs,
    Object? error,
    StackTrace? stackTrace,
  }) =>
      warning(
        event,
        operationId: operationId,
        feature: feature,
        message: message,
        durationMs: durationMs,
        error: error,
        stackTrace: stackTrace,
      );

  void error(
    String event, {
    String? operationId,
    String? feature,
    Object? error,
    int? durationMs,
    String? message,
    StackTrace? stackTrace,
  }) {
    log(
      LogRecord(
        timestamp: DateTime.now(),
        level: LogLevel.error,
        event: event,
        operationId: operationId,
        feature: feature,
        message: message ??
            (error != null ? LogRecord.describeErrorSafely(error) : null),
        durationMs: durationMs,
        errorType: error?.runtimeType.toString(),
        stackTrace: stackTrace?.toString(),
      ),
    );
  }
}
