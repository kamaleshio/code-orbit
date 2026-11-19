import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/utils/date_formatter.dart';

class ExportService {
  const ExportService._();

  static String _escapeCsv(String? value) {
    if (value == null) return '';
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  static Future<void> exportActivitiesToCsv(List<ActivityEntry> activities) async {
    final buffer = StringBuffer();
    // CSV Header
    buffer.writeln(
      'ID,Title,Platform,Topic,Difficulty,Completion Date,Problem URL,Time Spent (min),Notes',
    );

    for (final a in activities) {
      final line = [
        _escapeCsv(a.id),
        _escapeCsv(a.title),
        _escapeCsv(a.platform),
        _escapeCsv(a.topic),
        _escapeCsv(a.difficulty),
        _escapeCsv(DateFormatter.formatIso(a.completionDate)),
        _escapeCsv(a.problemUrl),
        _escapeCsv(a.timeSpentMinutes?.toString() ?? ''),
        _escapeCsv(a.notes),
      ].join(',');
      buffer.writeln(line);
    }

    if (kIsWeb) {
      // On web, share_plus or file download
      await Share.share(buffer.toString(), subject: 'code_orbit_export.csv');
      return;
    }

    try {
      final dir = await getTemporaryDirectory();
      final now = DateTime.now();
      final filename =
          'code_orbit_export_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.csv';
      final file = File('${dir.path}/$filename');
      await file.writeAsString(buffer.toString());

      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'text/csv')],
        subject: 'Code Orbit Practice Export',
      );
    } catch (_) {
      // Fallback to text share
      await Share.share(buffer.toString(), subject: 'Code Orbit Practice Export');
    }
  }
}
