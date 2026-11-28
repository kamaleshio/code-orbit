import 'dart:convert';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppLogger (Structured JSON Logging)', () {
    late AppLogger logger;

    setUp(() {
      logger = AppLogger.instance;
      logger.clearBuffer();
    });

    test('formats log records as valid structured JSON without PII', () {
      logger.info(
        'test_event',
        operationId: 'op-12345',
        feature: 'unit_test',
        message: 'Normal message',
        durationMs: 42,
      );

      expect(logger.recentLogs, hasLength(1));
      final record = logger.recentLogs.first;

      final jsonStr = record.toJsonString();
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;

      expect(decoded['level'], 'INFO');
      expect(decoded['event'], 'test_event');
      expect(decoded['operationId'], 'op-12345');
      expect(decoded['feature'], 'unit_test');
      expect(decoded['durationMs'], 42);
      expect(decoded['message'], 'Normal message');
      expect(decoded.containsKey('timestamp'), isTrue);
    });

    test('truncates excessively long messages to prevent PII leakage', () {
      final longMsg = 'A' * 300;
      logger.warning('long_event', message: longMsg);

      final record = logger.recentLogs.first;
      final decoded = jsonDecode(record.toJsonString()) as Map<String, dynamic>;
      final msg = decoded['message'] as String;

      expect(msg.length, 200);
      expect(msg.endsWith('...'), isTrue);
    });

    test('redacts secrets and authorization tokens from log messages', () {
      logger.info('auth_event',
          message:
              'Connecting with gho_1234567890abcdef1234567890 and Bearer secret_token_xyz');

      final record = logger.recentLogs.first;
      final decoded = jsonDecode(record.toJsonString()) as Map<String, dynamic>;
      final msg = decoded['message'] as String;

      expect(msg, contains('[REDACTED]'));
      expect(msg.contains('gho_'), isFalse);
      expect(msg.contains('secret_token_xyz'), isFalse);
    });

    test('bounds buffer to maxBufferedRecords (100 items)', () {
      for (var i = 0; i < 120; i++) {
        logger.debug('bulk_event_$i');
      }

      expect(logger.recentLogs, hasLength(AppLogger.maxBufferedRecords));
      expect(logger.recentLogs.first.event, 'bulk_event_20');
      expect(logger.recentLogs.last.event, 'bulk_event_119');
    });

    test('notifies registered listeners on new records', () {
      final records = <LogRecord>[];
      void listener(LogRecord r) => records.add(r);

      logger.addListener(listener);
      logger.error('failed_event', error: Exception('boom'));

      expect(records, hasLength(1));
      expect(records.first.event, 'failed_event');
      expect(records.first.level, LogLevel.error);
      expect(records.first.errorType, '_Exception');

      logger.removeListener(listener);
    });
  });
}
