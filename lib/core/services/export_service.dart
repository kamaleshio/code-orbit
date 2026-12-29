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
import 'package:codeorbit/core/utils/canonical_problem_identity.dart';

class ExportService {
  const ExportService._();

  static const _uuid = Uuid();

  static final RegExp _csvFormulaTrigger = RegExp(r'^[\s]*[=+\-@\t\r]');
  static final RegExp _unsafePathSegment = RegExp(r'[\\/\x00-\x1f]');

  /// Validates and scopes an export filename strictly within [dir] to prevent
  /// path traversal (`..`, path separators, control bytes).
  static File resolveSafeTempExportFile(Directory dir, String filename) {
    final trimmed = filename.trim();
    if (trimmed.isEmpty ||
        trimmed == '.' ||
        trimmed == '..' ||
        trimmed.contains('..') ||
        _unsafePathSegment.hasMatch(trimmed)) {
      throw const FormatException('Unsafe export filename.');
    }
    return File('${dir.path}${Platform.pathSeparator}$trimmed');
  }

  /// Standards-compliant RFC-4180 quoting with spreadsheet formula injection guard (CWE-1236).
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

  /// Generates an RFC-4180 CSV string with UTF-8 BOM and required columns:
  /// `problem_id,title,platform,difficulty,topics,solved_at,has_solution,language,notes,url`.
  static String generateHistoryCsvFromRows(List<Map<String, String>> rows) {
    final buffer = StringBuffer('\uFEFF')
      ..write(
        'problem_id,title,platform,difficulty,topics,solved_at,has_solution,language,notes,url\r\n',
      );

    for (final row in rows) {
      final line = [
        _escapeCsv(row['problem_id']),
        _escapeCsv(row['title']),
        _escapeCsv(row['platform']),
        _escapeCsv(row['difficulty']),
        _escapeCsv(row['topics']),
        _escapeCsv(row['solved_at']),
        _escapeCsv(row['has_solution']),
        _escapeCsv(row['language']),
        _escapeCsv(row['notes']),
        _escapeCsv(row['url']),
      ].join(',');
      buffer.write('$line\r\n');
    }
    return buffer.toString();
  }

  /// Convenience builder directly from [ActivityEntry] DB rows.
  static String buildCsvFromActivities(List<ActivityEntry> activities) {
    final rows = activities.map((a) {
      final pid = (a.externalId != null && a.externalId!.trim().isNotEmpty)
          ? a.externalId!.trim()
          : ((a.slug != null && a.slug!.trim().isNotEmpty)
              ? a.slug!.trim()
              : a.id);
      var topics = a.topic;
      if (a.tags != null && a.tags!.trim().isNotEmpty) {
        try {
          final decoded = jsonDecode(a.tags!);
          if (decoded is List) {
            final joined = decoded
                .map((e) => e.toString().trim())
                .where((e) => e.isNotEmpty)
                .join('; ');
            if (joined.isNotEmpty) topics = joined;
          }
        } catch (_) {
          topics = a.tags!.trim();
        }
      }
      final solvedAtIso =
          (a.solvedAt ?? a.completionDate).toUtc().toIso8601String();
      final hasSolution =
          (a.solutionCode != null && a.solutionCode!.trim().isNotEmpty)
              ? 'true'
              : 'false';
      return <String, String>{
        'problem_id': pid,
        'title': a.title,
        'platform': a.platform,
        'difficulty': a.difficulty,
        'topics': topics,
        'solved_at': solvedAtIso,
        'has_solution': hasSolution,
        'language': a.language ?? '',
        'notes': a.notes ?? '',
        'url': a.problemUrl ?? '',
      };
    }).toList();
    return generateHistoryCsvFromRows(rows);
  }

  /// Generates legacy-shape CSV string (retained for existing test compatibility;
  /// uses BOM + CRLF + formula escaping).
  static String generateCsvString(List<Map<String, dynamic>> rows) {
    final buffer = StringBuffer('\uFEFF')
      ..write(
        'ID,Title,Platform,Topic,Difficulty,Completion Date,Problem URL,Time Spent (min),Notes\r\n',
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
      buffer.write('$line\r\n');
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
      final file = resolveSafeTempExportFile(dir, filename);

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
        final rawTitle = (item['title'] as String? ?? 'Untitled').trim();
        final title = rawTitle.isEmpty
            ? 'Untitled'
            : (rawTitle.length > 200 ? rawTitle.substring(0, 200) : rawTitle);
        final platform = CanonicalProblemIdentity.displayPlatformName(
          item['platform'] as String?,
        );
        final topic = item['topic'] as String? ?? 'General';
        final difficulty = item['difficulty'] as String? ?? 'Easy';
        final extId = item['externalId'] as String?;
        final slug = item['slug'] as String?;
        final problemUrl = item['problemUrl'] as String?;
        final problemNumber = item['problemNumber'] as String?;
        final dateStr = item['completionDate'] as String?;

        // 1. Tombstone check
        final isTomb = await undoService.isTombstoned(platform, extId, slug);
        if (isTomb) {
          skipped++;
          continue;
        }

        // 2. Canonical duplicate check
        final canonicalKey = CanonicalProblemIdentity.computeKey(
          platform: platform,
          slug: slug,
          problemNumber: problemNumber,
          url: problemUrl,
          title: title,
          externalId: extId,
          fallbackId: item['id'] as String?,
        );
        final existingByKey =
            await db.activityDao.getActivityByCanonicalKey(canonicalKey);

        if (existingByKey != null) {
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
          problemUrl: Value(problemUrl),
          notes: Value(item['notes'] as String?),
          timeSpentMinutes: Value(item['timeSpentMinutes'] as int?),
          source: Value((item['source'] as String?) ?? 'backup_import'),
          externalId: Value(extId),
          problemNumber: Value(problemNumber),
          slug: Value(slug),
          canonicalKey: Value(canonicalKey),
          language: Value(item['language'] as String?),
          runtimeMs: Value(item['runtimeMs'] as int?),
          tags: Value(item['tags'] as String?),
          solutionCode: Value(item['solutionCode'] as String?),
        );

        final rowResult = await db.activityDao.insertActivity(companion);
        if (rowResult == 0) {
          skipped++;
        } else {
          imported++;
        }
      }
    } catch (e) {
      errors.add('Failed to parse backup JSON: $e');
    }

    return (imported: imported, skipped: skipped, errors: errors);
  }

  static Future<void> exportActivitiesToCsv(
    List<ActivityEntry> activities,
  ) async {
    final csvContent = await compute(buildCsvFromActivities, activities);

    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    final filename = 'codeorbit-history-${now.year}-$month-$day.csv';

    if (kIsWeb) {
      await Share.share(csvContent, subject: filename);
      return;
    }

    try {
      final dir = await getTemporaryDirectory();
      final hasSpace = await StorageGuard.hasSufficientSpace(dir);
      if (!hasSpace) {
        throw const StorageFullException();
      }

      final file = resolveSafeTempExportFile(dir, filename);

      await StorageGuard.guardWrite(
        () => file.writeAsBytes(utf8.encode(csvContent), flush: true),
      );

      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'text/csv')],
        subject: 'Code Orbit Practice History ($filename)',
      );
    } on StorageFullException {
      rethrow;
    } catch (_) {
      await Share.share(csvContent, subject: filename);
    }
  }

  /// Builds a complete personal-data portability JSON bundle (profile settings,
  /// connected account usernames without secrets, practice history, consents,
  /// and redacted security audit records).
  static String generateCompleteUserDataJsonString({
    required String displayName,
    required int weeklyGoal,
    required String languageCode,
    required List<ActivityEntry> activities,
    required List<ConnectedAccountEntry> accounts,
    required List<ConsentRecordEntry> consents,
    required List<SecurityAuditLogEntry> auditLogs,
  }) {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert({
      'exportFormatVersion': '2.0',
      'exportedAtUtc': DateTime.now().toUtc().toIso8601String(),
      'storageModel': 'local_only_sqlite_and_keystore',
      'profile': {
        'displayName': displayName,
        'weeklyGoal': weeklyGoal,
        'languageCode': languageCode,
      },
      'connectedAccounts': accounts
          .map(
            (a) => {
              'platform': a.platform,
              'username': a.username,
              'mode': a.mode,
              'status': a.status,
              'lastSyncAt': a.lastSyncAt?.toUtc().toIso8601String(),
              'platformTotalSolved': a.platformTotalSolved,
              'importedCount': a.importedCount,
            },
          )
          .toList(),
      'activities': activities
          .map(
            (a) => {
              'id': a.id,
              'canonicalKey': a.canonicalKey,
              'title': a.title,
              'platform': a.platform,
              'topic': a.topic,
              'difficulty': a.difficulty,
              'completionDate': a.completionDate.toUtc().toIso8601String(),
              'problemUrl': a.problemUrl,
              'notes': a.notes,
              'timeSpentMinutes': a.timeSpentMinutes,
              'source': a.source,
              'slug': a.slug,
              'language': a.language,
              'solutionCode': a.solutionCode,
            },
          )
          .toList(),
      'consentRecords': consents
          .map(
            (c) => {
              'id': c.id,
              'installationId': c.installationId,
              'documentType': c.documentType,
              'documentVersion': c.documentVersion,
              'termsVersion': c.termsVersion,
              'privacyVersion': c.privacyVersion,
              'policyRevisionId': c.policyRevisionId,
              'consentStatus': c.consentStatus,
              'acceptanceMethod': c.acceptanceMethod,
              'isMandatory': c.isMandatory,
              'storageScope': c.storageScope,
              'acceptedAtUtc': c.acceptedAtUtc.toUtc().toIso8601String(),
            },
          )
          .toList(),
      'securityAuditLogs': auditLogs
          .map(
            (s) => {
              'id': s.id,
              'eventType': s.eventType,
              'feature': s.feature,
              'actorScope': s.actorScope,
              'status': s.status,
              'metadataJson': s.metadataJson,
              'occurredAtUtc': s.occurredAtUtc.toUtc().toIso8601String(),
            },
          )
          .toList(),
    });
  }

  static Future<void> exportCompleteUserDataJson({
    required String displayName,
    required int weeklyGoal,
    required String languageCode,
    required List<ActivityEntry> activities,
    required List<ConnectedAccountEntry> accounts,
    required List<ConsentRecordEntry> consents,
    required List<SecurityAuditLogEntry> auditLogs,
  }) async {
    final jsonContent = generateCompleteUserDataJsonString(
      displayName: displayName,
      weeklyGoal: weeklyGoal,
      languageCode: languageCode,
      activities: activities,
      accounts: accounts,
      consents: consents,
      auditLogs: auditLogs,
    );

    if (kIsWeb) {
      await Share.share(jsonContent, subject: 'code_orbit_personal_data.json');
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
      final filename = 'code_orbit_personal_data_${now.year}$month$day.json';
      final file = resolveSafeTempExportFile(dir, filename);

      await StorageGuard.guardWrite(
        () => file.writeAsString(jsonContent, flush: true),
      );
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/json')],
        subject: 'CodeOrbit Complete Personal Data Export ($filename)',
      );
    } on StorageFullException {
      rethrow;
    } catch (_) {
      await Share.share(jsonContent, subject: 'CodeOrbit Personal Data Export');
    }
  }
}
