import 'dart:io';

import 'package:codeorbit/core/services/log_rotation_service.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LogRotationService (Item 33)', () {
    late Directory tempDir;
    late LogRotationService service;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('orbit_log_test_');
      service = LogRotationService(
        directory: tempDir,
        maxFileSize: 180, // Small threshold to trigger rotation in test
        maxFiles: 3,
      );
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('rotates log files when file size limit is exceeded', () async {
      final now = DateTime(2026, 6, 1, 12);

      // Write several records to exceed 180 bytes
      for (var i = 0; i < 6; i++) {
        await service.writeRecord(
          LogRecord(
            timestamp: now,
            level: LogLevel.info,
            event: 'event_$i',
            message: 'A message for event $i',
          ),
        );
      }

      final files = await service.getExistingLogFiles();
      expect(files.length, greaterThanOrEqualTo(2));
      expect(files.length, lessThanOrEqualTo(3));

      // Assert oldest logs are retained within file bounds
      final combined = await service.getCombinedLogs();
      expect(combined, contains('event_0'));
      expect(combined, contains('event_5'));
    });

    test('clears all log files on request', () async {
      await service.writeRecord(
        LogRecord(
          timestamp: DateTime.now(),
          level: LogLevel.info,
          event: 'clean_test',
        ),
      );

      var files = await service.getExistingLogFiles();
      expect(files, isNotEmpty);

      await service.clearAllLogs();
      files = await service.getExistingLogFiles();
      expect(files, isEmpty);
    });
  });
}
