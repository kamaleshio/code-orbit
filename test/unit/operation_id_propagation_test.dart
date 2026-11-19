import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/activity/data/repositories/activity_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Request / Operation IDs Propagation (Item 25)', () {
    late AppDatabase db;
    late ActivityRepository repository;
    late AppLogger logger;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repository = ActivityRepository(db);
      logger = AppLogger.instance;
      logger.clearBuffer();
    });

    tearDown(() async {
      await db.close();
    });

    test('propagates operationId through repository and DAO on success',
        () async {
      const testOpId = 'op-trace-success-42';

      await repository.insertActivity(
        ActivitiesCompanion.insert(
          id: 'test-act-1',
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: DateTime(2026, 6, 1),
        ),
        operationId: testOpId,
      );

      final matchingLogs =
          logger.recentLogs.where((r) => r.operationId == testOpId).toList();

      expect(matchingLogs, hasLength(3));
      expect(matchingLogs[0].event, 'db_write_queued');
      expect(matchingLogs[0].feature, 'activity_repo');
      expect(matchingLogs[1].event, 'dao_insert_success');
      expect(matchingLogs[1].feature, 'activity_dao');
      expect(matchingLogs[2].event, 'db_write_success');
      expect(matchingLogs[2].feature, 'activity_repo');

      for (final log in matchingLogs) {
        expect(log.operationId, testOpId);
      }
    });

    test(
        'failing database operation logs the exact same operationId at every layer',
        () async {
      const initialOpId = 'op-initial-insert';
      await repository.insertActivity(
        ActivitiesCompanion.insert(
          id: 'duplicate-id-1',
          title: 'Initial',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: DateTime(2026, 6, 1),
        ),
        operationId: initialOpId,
      );

      logger.clearBuffer();

      const failOpId = 'op-trace-failure-99';

      // Attempt inserting an item with identical primary key to trigger constraint violation
      await expectLater(
        repository.insertActivity(
          ActivitiesCompanion.insert(
            id: 'duplicate-id-1',
            title: 'Conflict',
            platform: 'LeetCode',
            topic: 'Array',
            difficulty: 'Easy',
            completionDate: DateTime(2026, 6, 1),
          ),
          operationId: failOpId,
        ),
        throwsA(isA<Exception>()),
      );

      final failureLogs =
          logger.recentLogs.where((r) => r.operationId == failOpId).toList();

      // Should have queued log, DAO failure log, and Repository failure log
      expect(failureLogs.length, greaterThanOrEqualTo(2));

      final daoFail = failureLogs.firstWhere(
        (r) => r.event == 'dao_insert_failed',
      );
      expect(daoFail.feature, 'activity_dao');
      expect(daoFail.operationId, failOpId);
      expect(daoFail.level, LogLevel.error);

      final repoFail = failureLogs.firstWhere(
        (r) => r.event == 'db_write_failed',
      );
      expect(repoFail.feature, 'activity_repo');
      expect(repoFail.operationId, failOpId);
      expect(repoFail.level, LogLevel.error);
    });
  });
}
