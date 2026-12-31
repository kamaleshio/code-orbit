import 'dart:convert';
import 'dart:io';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/repositories/codeorbit_repository.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/core/utils/canonical_problem_identity.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_mapper.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_submission_deduplicator.dart';
import 'package:codeorbit/features/integrations/domain/deduplicator.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class LeetCodeExportImportResult {
  const LeetCodeExportImportResult({
    required this.success,
    required this.parsedCount,
    required this.uniqueCount,
    required this.importedCount,
    required this.updatedCount,
    required this.withCodeCount,
    this.error,
  });

  final bool success;
  final int parsedCount;
  final int uniqueCount;
  final int importedCount;
  final int updatedCount;
  final int withCodeCount;
  final String? error;
}

/// Tier 2b local exporter/file importer for official LeetCode JSON or CSV dumps.
/// Allows importing complete history & source code offline without automating login.
class LeetCodeExportImporter {
  LeetCodeExportImporter({
    required AppDatabase db,
    CodeOrbitRepository? repository,
  })  : _db = db,
        _repo = repository ?? CodeOrbitRepository(db);

  final AppDatabase _db;
  final CodeOrbitRepository _repo;

  Future<LeetCodeExportImportResult> importFromFile(
    File file, {
    bool updateConnectedAccount = false,
  }) async {
    if (!file.existsSync()) {
      return const LeetCodeExportImportResult(
        success: false,
        parsedCount: 0,
        uniqueCount: 0,
        importedCount: 0,
        updatedCount: 0,
        withCodeCount: 0,
        error: 'Selected file does not exist.',
      );
    }
    final content = await file.readAsString();
    return importFromRawContent(
      content,
      updateConnectedAccount: updateConnectedAccount,
    );
  }

  Future<LeetCodeExportImportResult> importFromRawContent(
    String raw, {
    bool updateConnectedAccount = false,
  }) async {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return const LeetCodeExportImportResult(
        success: false,
        parsedCount: 0,
        uniqueCount: 0,
        importedCount: 0,
        updatedCount: 0,
        withCodeCount: 0,
        error: 'Export content is empty.',
      );
    }

    late final List<PlatformSubmission> parsed;
    try {
      if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
        parsed = parseJsonSubmissions(trimmed);
      } else {
        parsed = parseCsvSubmissions(trimmed);
      }
    } on FormatException catch (e) {
      return LeetCodeExportImportResult(
        success: false,
        parsedCount: 0,
        uniqueCount: 0,
        importedCount: 0,
        updatedCount: 0,
        withCodeCount: 0,
        error: e.message,
      );
    } catch (_) {
      return const LeetCodeExportImportResult(
        success: false,
        parsedCount: 0,
        uniqueCount: 0,
        importedCount: 0,
        updatedCount: 0,
        withCodeCount: 0,
        error: 'Could not parse LeetCode JSON or CSV export format.',
      );
    }

    if (parsed.isEmpty) {
      return const LeetCodeExportImportResult(
        success: false,
        parsedCount: 0,
        uniqueCount: 0,
        importedCount: 0,
        updatedCount: 0,
        withCodeCount: 0,
        error: 'No accepted LeetCode submissions found in export.',
      );
    }

    for (final rawSub in parsed) {
      final rawKey = CanonicalProblemIdentity.computeKey(
        platform: 'LeetCode',
        slug: rawSub.problemSlug,
        problemNumber: rawSub.problemNumber,
        url: rawSub.problemUrl,
        title: rawSub.problemTitle,
        externalId: rawSub.id,
      );
      await _db.foundationDao.recordPracticeEvent(
        PracticeEventsCompanion.insert(
          id: const Uuid().v4(),
          canonicalKey: rawKey,
          platform: 'leetcode',
          externalSubmissionId: Value(rawSub.id),
          occurredAt: rawSub.solvedAt,
          language: Value(rawSub.language ?? 'unknown'),
          status: const Value('accepted'),
          runtimeMs: Value(rawSub.runtimeMs),
          memoryBytes: Value(rawSub.memoryBytes),
          source: const Value('leetcode_export'),
        ),
      );
    }

    final deduped =
        LeetCodeSubmissionDeduplicator.deduplicateByProblemAndLanguage(parsed);
    final targets = deduped.latestPerProblemAndLang;
    final earliestBySlug = deduped.earliestSolvedAtBySlug;

    final working =
        List<ActivityEntry>.from(await _db.activityDao.getAllActivities());
    var importedCount = 0;
    var updatedCount = 0;
    var withCodeCount = 0;

    for (final sub in targets) {
      if (sub.solutionCode != null && sub.solutionCode!.trim().isNotEmpty) {
        withCodeCount++;
      }

      // Respect tombstones
      try {
        final cleanSlug = sub.problemSlug.trim();
        final dead = cleanSlug.isNotEmpty
            ? await _db.customSelect(
                'SELECT id FROM tombstones WHERE platform = ? AND (external_id = ? OR slug = ?) LIMIT 1;',
                variables: [
                  Variable.withString('leetcode'),
                  Variable.withString(sub.id),
                  Variable.withString(cleanSlug),
                ],
              ).get()
            : await _db.customSelect(
                'SELECT id FROM tombstones WHERE platform = ? AND external_id = ? LIMIT 1;',
                variables: [
                  Variable.withString('leetcode'),
                  Variable.withString(sub.id),
                ],
              ).get();
        if (dead.isNotEmpty) continue;
      } catch (_) {}

      final canonicalKey = CanonicalProblemIdentity.computeKey(
        platform: 'LeetCode',
        slug: sub.problemSlug,
        problemNumber: sub.problemNumber,
        url: sub.problemUrl,
        title: sub.problemTitle,
        externalId: sub.id,
      );
      final firstAt = earliestBySlug[sub.problemSlug] ?? sub.solvedAt;
      final eval = ActivityDeduplicator.evaluate(
        existingActivities: working,
        platform: 'LeetCode',
        externalId: sub.id,
        slug: sub.problemSlug,
        solvedAt: sub.solvedAt,
        title: sub.problemTitle,
        problemNumber: sub.problemNumber,
        url: sub.problemUrl,
      );

      final hasNewCode =
          sub.solutionCode != null && sub.solutionCode!.trim().isNotEmpty;
      final hasNewNotes = sub.notes != null && sub.notes!.trim().isNotEmpty;

      await _db.transaction(() async {
        switch (eval.action) {
          case DeduplicationAction.skipDuplicate:
          case DeduplicationAction.mergeWithManual:
          case DeduplicationAction.updateSynced:
            final matched = eval.matchedEntry!;
            final matchedHasCode = matched.solutionCode != null &&
                matched.solutionCode!.trim().isNotEmpty;
            if (matched.source.toLowerCase() == 'manual' && matchedHasCode) {
              await _repo.upsertProblemAndSolve(
                platform: 'leetcode',
                platformProblemId: sub.problemNumber ??
                    (sub.problemSlug.isNotEmpty ? sub.problemSlug : sub.id),
                titleSlug: sub.problemSlug,
                title: matched.title,
                difficulty: matched.difficulty,
                url: matched.problemUrl,
                solvedAt: matched.solvedAt ?? matched.completionDate,
                language: matched.language,
                code: matched.solutionCode,
                notes: matched.notes,
                isManualEdit: true,
              );
            }
            final preserveCode = matched.source.toLowerCase() == 'manual' ||
                (!hasNewCode && matchedHasCode);
            final preserveNotes =
                matched.notes != null && matched.notes!.trim().isNotEmpty;

            await _db.activityDao.updateActivity(
              ActivitiesCompanion(
                id: Value(matched.id),
                difficulty: sub.difficulty.isNotEmpty &&
                        sub.difficulty.toLowerCase() != 'unknown' &&
                        matched.difficulty == 'Unknown'
                    ? Value(sub.difficulty)
                    : const Value.absent(),
                language: sub.language != null
                    ? Value(sub.language)
                    : const Value.absent(),
                runtimeMs: sub.runtimeMs != null
                    ? Value(sub.runtimeMs)
                    : const Value.absent(),
                memoryBytes: sub.memoryBytes != null
                    ? Value(sub.memoryBytes)
                    : const Value.absent(),
                tags: sub.tags.isNotEmpty
                    ? Value(jsonEncode(sub.tags))
                    : const Value.absent(),
                notes: (!preserveNotes && hasNewNotes)
                    ? Value(sub.notes!.trim())
                    : const Value.absent(),
                solutionCode: (!preserveCode && hasNewCode)
                    ? Value(sub.solutionCode)
                    : const Value.absent(),
                githubSyncState: (!preserveCode &&
                        hasNewCode &&
                        matched.githubSyncState != 'synced')
                    ? const Value('pending')
                    : const Value.absent(),
              ),
            );
            if (!preserveCode && hasNewCode) {
              updatedCount++;
            }
          case DeduplicationAction.insertNew:
            final companion = LeetCodeMapper.toActivityCompanion(
              sub,
              firstAcceptedAt: firstAt,
              latestAcceptedAt: sub.solvedAt,
              source: 'leetcode_export',
            );
            await _db.activityDao.insertActivity(companion);
            final inserted = await _db.activityDao
                    .getActivityById(companion.id.value) ??
                await _db.activityDao.getActivityByCanonicalKey(canonicalKey);
            if (inserted != null) {
              final idx = working.indexWhere((a) => a.id == inserted.id);
              if (idx >= 0) {
                working[idx] = inserted;
              } else {
                working.add(inserted);
                importedCount++;
              }
            }
        }

        await _repo.upsertProblemAndSolve(
          platform: 'leetcode',
          platformProblemId: sub.problemNumber ??
              (sub.problemSlug.isNotEmpty ? sub.problemSlug : sub.id),
          titleSlug: sub.problemSlug,
          title: sub.problemTitle,
          difficulty: sub.difficulty.isEmpty ? 'Unknown' : sub.difficulty,
          topics: sub.tags,
          url: sub.problemUrl,
          solvedAt: sub.solvedAt,
          language: sub.language,
          code: sub.solutionCode,
          codeSource: hasNewCode ? 'remote' : 'none',
          notes: sub.notes,
          runtimeMs: sub.runtimeMs,
          memoryBytes: sub.memoryBytes,
          isManualEdit: false,
        );
      });
    }

    final lcActivities =
        working.where((a) => a.platform.toLowerCase() == 'leetcode').toList();
    final visibleLc = lcActivities
        .map(CanonicalProblemIdentity.computeKeyForEntry)
        .toSet()
        .length;
    final withCodeUniqueCount = lcActivities
        .where((a) => a.solutionCode?.trim().isNotEmpty ?? false)
        .map(CanonicalProblemIdentity.computeKeyForEntry)
        .toSet()
        .length;

    if (updateConnectedAccount) {
      final existingAcct =
          await _db.connectedAccountDao.getAccountByPlatform('leetcode');
      final now = DateTime.now();
      final isPartialExport = withCodeUniqueCount < visibleLc;
      if (existingAcct == null || existingAcct.mode != 'github_oauth') {
        await _db.connectedAccountDao.upsertAccount(
          ConnectedAccountsCompanion(
            id: const Value('leetcode'),
            platform: const Value('leetcode'),
            username: Value(
              existingAcct != null && existingAcct.username.trim().isNotEmpty
                  ? existingAcct.username
                  : 'Offline Export',
            ),
            mode: const Value('local_export'),
            status: Value(isPartialExport ? 'partial_sync' : 'synced'),
            lastSyncAt: Value(now),
            lastSyncAddedCount: Value(importedCount + updatedCount),
            importedCount: Value(visibleLc),
            platformTotalSolved: Value(visibleLc),
            lastErrorCode: Value(isPartialExport ? 'PARTIAL_SYNC' : null),
            lastErrorMessage: Value(
              isPartialExport
                  ? 'Imported $visibleLc unique solves ($withCodeUniqueCount with code, ${visibleLc - withCodeUniqueCount} missing code).'
                  : null,
            ),
            updatedAt: Value(now),
          ),
        );
      } else {
        await _db.connectedAccountDao.updateSyncStatus(
          platform: 'leetcode',
          status: existingAcct.status,
          lastSyncAt: now,
          importedDelta: 0,
        );
      }
      await _repo.recordSyncAttempt(
        source: 'leetcode',
        status: 'idle',
        attemptAt: now,
        successAt: now,
      );
    }

    AppLogger.instance.info(
      'leetcode_export_reconcile',
      feature: 'leetcode_export_importer',
      message:
          'reconcile: fetched=${parsed.length} -> unique=$visibleLc -> stored=${importedCount + updatedCount} -> withCode=$withCodeUniqueCount',
    );

    return LeetCodeExportImportResult(
      success: true,
      parsedCount: parsed.length,
      uniqueCount: targets.length,
      importedCount: importedCount,
      updatedCount: updatedCount,
      withCodeCount: withCodeCount,
    );
  }

  static List<PlatformSubmission> parseJsonSubmissions(String rawJson) {
    final decoded = jsonDecode(rawJson);
    final List<dynamic> items;
    if (decoded is List<dynamic>) {
      items = decoded;
    } else if (decoded is Map<String, dynamic>) {
      final dump = decoded['submissions_dump'] ??
          decoded['submissions'] ??
          decoded['data'];
      if (dump is List<dynamic>) {
        items = dump;
      } else {
        throw const FormatException(
          'Expected JSON array or object with "submissions_dump" list.',
        );
      }
    } else {
      throw const FormatException('Unsupported JSON structure.');
    }

    final results = <PlatformSubmission>[];
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      if (item is! Map<String, dynamic>) continue;
      final status = (item['status_display'] ??
              item['statusDisplay'] ??
              item['status'] ??
              'Accepted')
          .toString()
          .trim()
          .toLowerCase();
      if (status.isNotEmpty &&
          status != 'accepted' &&
          status != 'ac' &&
          status != '10') {
        continue;
      }

      final slug =
          (item['title_slug'] ?? item['titleSlug'] ?? item['slug'] ?? '')
              .toString()
              .trim();
      final title =
          (item['title'] ?? item['problemTitle'] ?? slug).toString().trim();
      final normalizedSlug = ActivityDeduplicator.normalizeSlug(
        slug.isNotEmpty ? slug : title,
      );
      if (normalizedSlug.isEmpty) continue;

      final solvedAt = _parseTimestamp(
        item['timestamp'] ?? item['solvedAt'] ?? item['solved_at'],
      );
      final lang =
          (item['lang'] ?? item['language'] ?? 'unknown').toString().trim();
      final code = item['code']?.toString() ?? item['solutionCode']?.toString();
      final notes = item['notes']?.toString();
      final difficulty =
          (item['difficulty']?.toString().trim().isNotEmpty ?? false)
              ? item['difficulty'].toString().trim()
              : 'Unknown';
      final rawTags = item['tags'] ?? item['topicTags'];
      final tags = <String>[];
      if (rawTags is List) {
        for (final t in rawTags) {
          if (t is String && t.trim().isNotEmpty) {
            tags.add(t.trim());
          } else if (t is Map && t['name'] != null) {
            tags.add(t['name'].toString().trim());
          }
        }
      }
      final subId =
          (item['id'] ?? item['submissionId'] ?? 'exp_${normalizedSlug}_$i')
              .toString();

      results.add(
        PlatformSubmission(
          id: subId,
          platform: 'LeetCode',
          problemTitle: title.isNotEmpty ? title : normalizedSlug,
          problemSlug: normalizedSlug,
          problemNumber: item['questionId']?.toString() ??
              item['question_id']?.toString() ??
              item['problem_id']?.toString(),
          difficulty: difficulty,
          solvedAt: solvedAt,
          language: lang.isEmpty ? null : lang,
          solutionCode: (code != null && code.trim().isNotEmpty) ? code : null,
          runtimeMs: _parseRuntimeMs(item['runtime_ms'] ?? item['runtime']),
          memoryBytes:
              _parseMemoryBytes(item['memory_bytes'] ?? item['memory']),
          tags: tags,
          notes: (notes != null && notes.trim().isNotEmpty) ? notes : null,
          problemUrl: 'https://leetcode.com/problems/$normalizedSlug/',
        ),
      );
    }
    return results;
  }

  static List<PlatformSubmission> parseCsvSubmissions(String rawCsv) {
    final rows = parseRfc4180Csv(rawCsv);
    if (rows.length < 2) {
      throw const FormatException(
        'CSV export must contain a header row and at least one problem row.',
      );
    }

    final header = rows.first.map((h) => h.trim().toLowerCase()).toList();
    int col(List<String> names) {
      for (final n in names) {
        final idx = header.indexOf(n);
        if (idx >= 0) return idx;
      }
      return -1;
    }

    final titleIdx = col(['title', 'problem_name', 'problem']);
    final slugIdx = col(['titleslug', 'title_slug', 'slug']);
    final statusIdx = col(['status', 'status_display', 'statusdisplay']);
    final diffIdx = col(['difficulty']);
    final langIdx = col(['lang', 'language']);
    final codeIdx = col(['code', 'solution', 'solution_code']);
    final dateIdx = col(['solved_at', 'timestamp', 'date']);
    final notesIdx = col(['notes']);
    final urlIdx = col(['url', 'problem_url']);
    final idIdx = col(['id', 'problem_id', 'question_id']);

    if (titleIdx < 0 && slugIdx < 0) {
      throw const FormatException(
        'CSV header must include a "title" or "slug" column.',
      );
    }

    final out = <PlatformSubmission>[];
    for (var i = 1; i < rows.length; i++) {
      final r = rows[i];
      String cell(int idx) => (idx >= 0 && idx < r.length) ? r[idx].trim() : '';

      final status = cell(statusIdx).toLowerCase();
      if (status.isNotEmpty && status != 'accepted' && status != 'ac') {
        continue;
      }
      final rawTitle = cell(titleIdx);
      var rawSlug = cell(slugIdx);
      if (rawSlug.isEmpty && urlIdx >= 0) {
        rawSlug =
            RegExp('/problems/([^/]+)').firstMatch(cell(urlIdx))?.group(1) ??
                '';
      }
      final normSlug = ActivityDeduplicator.normalizeSlug(
        rawSlug.isNotEmpty ? rawSlug : rawTitle,
      );
      if (normSlug.isEmpty) continue;

      final code = cell(codeIdx);
      final notes = cell(notesIdx);
      final lang = cell(langIdx);
      final diff = cell(diffIdx);
      final rawId = cell(idIdx);
      final runtimeMs = _parseRuntimeMs(cell(col(['runtime_ms', 'runtime'])));
      final memoryBytes =
          _parseMemoryBytes(cell(col(['memory_bytes', 'memory'])));

      out.add(
        PlatformSubmission(
          id: rawId.isNotEmpty ? rawId : 'csv_${normSlug}_$i',
          platform: 'LeetCode',
          problemTitle: rawTitle.isNotEmpty ? rawTitle : normSlug,
          problemSlug: normSlug,
          problemNumber: RegExp(r'^\d+$').hasMatch(rawId) ? rawId : null,
          difficulty: diff.isNotEmpty ? diff : 'Unknown',
          solvedAt: _parseTimestamp(cell(dateIdx)),
          language: lang.isEmpty ? null : lang,
          solutionCode: code.isNotEmpty ? code : null,
          runtimeMs: runtimeMs,
          memoryBytes: memoryBytes,
          notes: notes.isNotEmpty ? notes : null,
          problemUrl: cell(urlIdx).isNotEmpty
              ? cell(urlIdx)
              : 'https://leetcode.com/problems/$normSlug/',
        ),
      );
    }
    return out;
  }

  /// Standards-compliant RFC 4180 CSV parser supporting quoted newlines and `""`.
  static List<List<String>> parseRfc4180Csv(String input) {
    final normalized = input.startsWith('\uFEFF') ? input.substring(1) : input;
    final rows = <List<String>>[];
    var row = <String>[];
    final field = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < normalized.length; i++) {
      final ch = normalized[i];
      if (inQuotes) {
        if (ch == '"') {
          if (i + 1 < normalized.length && normalized[i + 1] == '"') {
            field.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          field.write(ch);
        }
      } else {
        if (ch == '"') {
          inQuotes = true;
        } else if (ch == ',') {
          row.add(field.toString());
          field.clear();
        } else if (ch == '\r' || ch == '\n') {
          if (ch == '\r' &&
              i + 1 < normalized.length &&
              normalized[i + 1] == '\n') {
            i++;
          }
          row.add(field.toString());
          field.clear();
          if (row.any((c) => c.isNotEmpty) || rows.isNotEmpty) {
            rows.add(row);
          }
          row = <String>[];
        } else {
          field.write(ch);
        }
      }
    }

    if (field.isNotEmpty || row.isNotEmpty) {
      row.add(field.toString());
      if (row.any((c) => c.isNotEmpty)) {
        rows.add(row);
      }
    }
    return rows;
  }

  static int? _parseRuntimeMs(Object? raw) {
    if (raw == null) return null;
    if (raw is num) return raw.toInt() > 0 ? raw.toInt() : null;
    final match = RegExp(r'(\d+)').firstMatch(raw.toString());
    return match != null ? int.tryParse(match.group(1)!) : null;
  }

  static int? _parseMemoryBytes(Object? raw) {
    if (raw == null) return null;
    if (raw is num) return raw.toInt() > 0 ? raw.toInt() : null;
    final text = raw.toString().trim();
    if (text.isEmpty) return null;
    final match = RegExp(r'([\d.]+)').firstMatch(text);
    final val = match != null ? double.tryParse(match.group(1)!) : null;
    if (val == null || val <= 0) return null;
    final lower = text.toLowerCase();
    if (lower.contains('kb')) return (val * 1024).round();
    if (lower.contains('mb')) return (val * 1024 * 1024).round();
    return val.round();
  }

  static DateTime _parseTimestamp(Object? raw) {
    if (raw == null) return DateTime.now();
    if (raw is num) {
      final v = raw.toInt();
      if (v <= 0) return DateTime.now();
      return v > 10000000000
          ? DateTime.fromMillisecondsSinceEpoch(v, isUtc: true).toLocal()
          : DateTime.fromMillisecondsSinceEpoch(v * 1000, isUtc: true)
              .toLocal();
    }
    final s = raw.toString().trim();
    if (s.isEmpty) return DateTime.now();
    final asInt = int.tryParse(s);
    if (asInt != null && asInt > 0) {
      return asInt > 10000000000
          ? DateTime.fromMillisecondsSinceEpoch(asInt, isUtc: true).toLocal()
          : DateTime.fromMillisecondsSinceEpoch(asInt * 1000, isUtc: true)
              .toLocal();
    }
    return DateTime.tryParse(s)?.toLocal() ?? DateTime.now();
  }
}
