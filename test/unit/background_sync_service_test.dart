import 'package:codeorbit/core/services/background_sync_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:workmanager/workmanager.dart';

class MockWorkmanager extends Mock implements Workmanager {}

void main() {
  late MockWorkmanager mockWorkmanager;
  late BackgroundSyncService service;

  setUpAll(() {
    registerFallbackValue(const Duration(minutes: 15));
    registerFallbackValue(ExistingWorkPolicy.keep);
    registerFallbackValue(Constraints(networkType: NetworkType.connected));
  });

  setUp(() {
    mockWorkmanager = MockWorkmanager();
    service = BackgroundSyncService(workmanager: mockWorkmanager);
  });

  group('BackgroundSyncService Tests', () {
    test('initialize calls workmanager initialize', () async {
      when(() => mockWorkmanager.initialize(
            any(),
            isInDebugMode: any(named: 'isInDebugMode'),
          )).thenAnswer((_) async => {});

      await service.initialize();

      verify(() => mockWorkmanager.initialize(
            any(),
            isInDebugMode: any(named: 'isInDebugMode'),
          )).called(1);
    });

    test('registerPeriodicSync schedules 15-minute periodic task', () async {
      when(() => mockWorkmanager.registerPeriodicTask(
            any(),
            any(),
            frequency: any(named: 'frequency'),
            initialDelay: any(named: 'initialDelay'),
            constraints: any(named: 'constraints'),
            existingWorkPolicy: any(named: 'existingWorkPolicy'),
          )).thenAnswer((_) async => {});

      await service.registerPeriodicSync(
          frequency: const Duration(minutes: 15));

      verify(() => mockWorkmanager.registerPeriodicTask(
            kBackgroundSyncUniqueName,
            kBackgroundSyncTaskKey,
            frequency: const Duration(minutes: 15),
            initialDelay: const Duration(minutes: 15),
            constraints: any(named: 'constraints'),
            existingWorkPolicy: ExistingWorkPolicy.keep,
          )).called(1);
    });

    test('triggerOneOffSync registers one-off background task', () async {
      when(() => mockWorkmanager.registerOneOffTask(
            any(),
            any(),
            constraints: any(named: 'constraints'),
          )).thenAnswer((_) async => {});

      await service.triggerOneOffSync();

      verify(() => mockWorkmanager.registerOneOffTask(
            any(that: startsWith('one_off_')),
            kBackgroundSyncTaskKey,
            constraints: any(named: 'constraints'),
          )).called(1);
    });

    test('cancelAll cancels all scheduled tasks', () async {
      when(() => mockWorkmanager.cancelAll()).thenAnswer((_) async => {});

      await service.cancelAll();

      verify(() => mockWorkmanager.cancelAll()).called(1);
    });
  });
}
