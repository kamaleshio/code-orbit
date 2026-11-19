import 'dart:io';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/storage_guard.dart';
import 'package:codeorbit/core/utils/date_formatter.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ExportService {
  const ExportService._();

  static String _escapeCsv(String? value) {
    if (value == null) return '';
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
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

  static Future<void> exportActivitiesToCsv(
    List<ActivityEntry> activities,
  ) async {
    // Convert to simple maps for safe isolate transfer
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

    // Generate CSV in background isolate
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
        subject: 'Code Orbit Practice Export',
      );
    } on StorageFullException {
      rethrow;
    } catch (_) {
      // Fallback to text share
      await Share.share(csvContent, subject: 'Code Orbit Practice Export');
    }
  }
}
