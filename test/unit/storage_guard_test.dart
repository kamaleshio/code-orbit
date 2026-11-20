import 'dart:io';

import 'package:codeorbit/core/services/storage_guard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StorageGuard', () {
    test('passes write operation when storage is normal', () async {
      final result = await StorageGuard.guardWrite(() async => 'written');
      expect(result, 'written');
    });

    test('translates sqlite_full error into StorageFullException', () async {
      expect(
        () => StorageGuard.guardWrite(() async {
          throw Exception(
              'SqliteException: (13) SQLITE_FULL, database or disk is full');
        }),
        throwsA(isA<StorageFullException>()),
      );
    });

    test('translates No space left on device FileSystemException', () async {
      expect(
        () => StorageGuard.guardWrite(() async {
          throw const FileSystemException('No space left on device');
        }),
        throwsA(isA<StorageFullException>()),
      );
    });

    test('rethrows unrelated exceptions unmodified', () async {
      expect(
        () => StorageGuard.guardWrite(() async {
          throw const FormatException('Bad format');
        }),
        throwsA(isA<FormatException>()),
      );
    });

    test('verifies directory write access via hasSufficientSpace', () async {
      final tempDir = await Directory.systemTemp.createTemp('storage_test');
      addTearDown(() => tempDir.delete(recursive: true));

      final hasSpace = await StorageGuard.hasSufficientSpace(tempDir);
      expect(hasSpace, isTrue);
    });
  });
}
