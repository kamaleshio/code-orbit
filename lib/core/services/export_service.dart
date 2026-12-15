import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/storage_guard.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/utils/date_formatter.dart';

class ExportService {
  const ExportService._();

  static const _uuid = Uuid();

  static final RegExp _csvFormulaTrigger = RegExp(r'^[\s]*[=+\-@\t\r]');

  /// Neutralizes spreadsheet formula injection (CWE-1236) and applies RFC-4180
  /// quoting when required.
  static String _escapeCsv(String? value) {
    if (value == null || value.isEmpty) return '';
    var sanitized = value;
    if (_csvFormulaTrigger.hasMatch(sanitized)) {
      sanitized = "'$sanitized";
    }
    if (sanitized.contains(',') ||
        sanitized.contains('"') ||
        sanitized.contains('\n') ||
        sanitized.contains('\r')) {
      return '"${sanitized.replaceAll('"', '""')}"';
    }
    return sanitized;
  }

  /// Generates the raw CSV string in a separate isolate.
  static String generateCsvString(List<Map<String, dynamic>> rows) {
    final buffer = StringBuffer()
      ..writeln(
        'ID,Title,Platform,Topic,Difficulty,Completion Date,Problem URL,Time Spent (min),Notes',
      );

    for (final row in rows) {
      final line = [
        _escapeCsv(row['id'] as String?),
        _escapeCsv(row['title'] as String?),
        _escapeCsv(row['platform'] as String?),
        _escapeCsv(row['topic'] as String?),
        _escapeCsv(row['difficulty'] as String?),
        _escapeCsv(row['completionDate'] as String?),
        _escapeCsv(row['problemUrl'] as String?),
        _escapeCsv(row['timeSpent'] as String?),
        _escapeCsv(row['notes'] as String?),
      ].join(',');
      buffer.writeln(line);
    }
    return buffer.toString();
  }

  /// Serializes activities to clean JSON (no secrets, full metadata).
  static String generateJsonString(List<ActivityEntry> activities) {
    final list = activities.map((a) {
      return {
        'id': a.id,
        'title': a.title,
        'platform': a.platform,
        'topic': a.topic,
        'difficulty': a.difficulty,
        'completionDate': a.completionDate.toIso8601String(),
        'problemUrl': a.problemUrl,
        'notes': a.notes,
        'timeSpentMinutes': a.timeSpentMinutes,
        'source': a.source,
        'externalId': a.externalId,
        'slug': a.slug,
        'language': a.language,
        'runtimeMs': a.runtimeMs,
        'tags': a.tags,
        'solutionCode': a.solutionCode,
      };
    }).toList();

    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert({
      'version': '1.0',
      'exportedAt': DateTime.now().toIso8601String(),
      'totalCount': activities.length,
      'activities': list,
    });
  }

  /// Exports activities as a JSON file and presents the system share sheet.
  static Future<void> exportActivitiesToJson(
    List<ActivityEntry> activities,
  ) async {
    final jsonContent = generateJsonString(activities);

    if (kIsWeb) {
      await Share.share(jsonContent, subject: 'code_orbit_backup.json');
      return;
    }

    try {
      final dir = await getTemporaryDirectory();
      final hasSpace = await StorageGuard.hasSufficientSpace(dir);
      if (!hasSpace) {
        throw const StorageFullException();
      }

      final now = DateTime.now();
      final month = now.month.toString().padLeft(2, '0');
      final day = now.day.toString().padLeft(2, '0');
      final filename = 'code_orbit_backup_${now.year}$month$day.json';
      final file = File('${dir.path}/$filename');

      await StorageGuard.guardWrite(
        () => file.writeAsString(jsonContent, flush: true),
      );

      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/json')],
        subject: 'Code Orbit Practice Backup (JSON)',
      );
    } on StorageFullException {
      rethrow;
    } catch (_) {
      await Share.share(jsonContent, subject: 'Code Orbit Practice Backup');
    }
  }

  /// Imports practice activities from a JSON backup string with deduplication
  /// and tombstones check so deleted items are never revived.
  static Future<({int imported, int skipped, List<String> errors})>
      importActivitiesFromJson(
    String jsonString, {
    required AppDatabase db,
    required UndoService undoService,
  }) async {
    int imported = 0;
    int skipped = 0;
    final errors = <String>[];

    try {
      final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
      final rawList = decoded['activities'] as List<dynamic>? ?? [];

      for (final item in rawList) {
        if (item is! Map<String, dynamic>) continue;
        final title = item['title'] as String? ?? 'Untitled';
        final platform = item['platform'] as String? ?? 'LeetCode';
        final topic = item['topic'] as String? ?? 'General';
        final difficulty = item['difficulty'] as String? ?? 'Easy';
        final extId = item['externalId'] as String?;
        final slug = item['slug'] as String?;
        final dateStr = item['completionDate'] as String?;

        // 1. Tombstone check
        final isTomb = await undoService.isTombstoned(platform, extId, slug);
        if (isTomb) {
          skipped++;
          continue;
        }

        // 2. Duplicate check by platform + slug/externalId or title
        final existing = await (db.select(db.activities)
              ..where((t) {
                if (slug != null && slug.isNotEmpty) {
                  return t.platform.equals(platform) & t.slug.equals(slug);
                }
                return t.title.equals(title) & t.platform.equals(platform);
              }))
            .get();

        if (existing.isNotEmpty) {
          skipped++;
          continue;
        }

        DateTime completionDate = DateTime.now();
        if (dateStr != null) {
          completionDate = DateTime.tryParse(dateStr) ?? DateTime.now();
        }

        final companion = ActivitiesCompanion.insert(
          id: (item['id'] as String?) ?? _uuid.v4(),
          title: title,
          platform: platform,
          topic: topic,
          difficulty: difficulty,
          completionDate: completionDate,
          problemUrl: Value(item['problemUrl'] as String?),
          notes: Value(item['notes'] as String?),
          timeSpentMinutes: Value(item['timeSpentMinutes'] as int?),
          source: Value((item['source'] as String?) ?? 'backup_import'),
          externalId: Value(extId),
          slug: Value(slug),
          language: Value(item['language'] as String?),
          runtimeMs: Value(item['runtimeMs'] as int?),
          tags: Value(item['tags'] as String?),
          solutionCode: Value(item['solutionCode'] as String?),
        );

        await db.activityDao.insertActivity(companion);
        imported++;
      }
    } catch (e) {
      errors.add('Failed to parse backup JSON: $e');
    }

    return (imported: imported, skipped: skipped, errors: errors);
  }

  static Future<void> exportActivitiesToCsv(
    List<ActivityEntry> activities,
  ) async {
    final rawData = activities
        .map(
          (a) => {
            'id': a.id,
            'title': a.title,
            'platform': a.platform,
            'topic': a.topic,
            'difficulty': a.difficulty,
            'completionDate': DateFormatter.formatIso(a.completionDate),
            'problemUrl': a.problemUrl,
            'timeSpent': a.timeSpentMinutes?.toString() ?? '',
            'notes': a.notes,
          },
        )
        .toList();

    final csvContent = await compute(generateCsvString, rawData);

    if (kIsWeb) {
      await Share.share(csvContent, subject: 'code_orbit_export.csv');
      return;
    }

    try {
      final dir = await getTemporaryDirectory();
      final hasSpace = await StorageGuard.hasSufficientSpace(dir);
      if (!hasSpace) {
        throw const StorageFullException();
      }

      final now = DateTime.now();
      final month = now.month.toString().padLeft(2, '0');
      final day = now.day.toString().padLeft(2, '0');
      final filename = 'code_orbit_export_${now.year}$month$day.csv';
      final file = File('${dir.path}/$filename');

      await StorageGuard.guardWrite(
        () => file.writeAsString(csvContent, flush: true),
      );

      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'text/csv')],
        subject: 'Code Orbit Practice Export (CSV)',
      );
    } on StorageFullException {
      rethrow;
    } catch (_) {
      await Share.share(csvContent, subject: 'Code Orbit Practice Export');
    }
  }
}
