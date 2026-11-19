import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:codeorbit/app/app.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/notification_service.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final container = ProviderContainer();
  final notificationService = container.read(notificationServiceProvider);
  await notificationService.initialize();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const CodeOrbitApp(),
    ),
  );
}
