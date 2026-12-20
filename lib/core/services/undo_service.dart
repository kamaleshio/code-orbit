import 'dart:async';
import 'dart:convert';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/features/activity/data/repositories/activity_repository.dart';
import 'package:codeorbit/main.dart';

/// Represents an item in Recently Deleted with 30-day auto-purge retention.
class DeletedEntity {
  const DeletedEntity({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.title,
    required this.payload,
    required this.deletedAt,
    this.platform,
    this.externalId,
    this.slug,
    this.reason,
  });

  factory DeletedEntity.fromRow(Map<String, dynamic> row) {
    return DeletedEntity(
      id: row['id'] as String,
      entityType: row['entity_type'] as String,
      entityId: row['entity_id'] as String,
      title: row['title'] as String,
      payload: jsonDecode(row['payload'] as String) as Map<String, dynamic>,
      deletedAt: DateTime.fromMillisecondsSinceEpoch(row['deleted_at'] as int),
      platform: row['platform'] as String?,
      externalId: row['external_id'] as String?,
      slug: row['slug'] as String?,
      reason: row['reason'] as String?,
    );
  }

  final String id;
  final String entityType; // 'activity', 'scratchpad', 'sketch', 'topic_note'
  final String entityId;
  final String title;
  final Map<String, dynamic> payload;
  final DateTime deletedAt;
  final String? platform;
  final String? externalId;
  final String? slug;
  final String? reason;

  DateTime get expiresAt => deletedAt.add(const Duration(days: 30));

  int get daysRemaining {
    final diff = expiresAt.difference(DateTime.now());
    if (diff.isNegative) return 0;
    return (diff.inSeconds / 86400).ceil();
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'entity_type': entityType,
      'entity_id': entityId,
      'title': title,
      'payload': jsonEncode(payload),
      'deleted_at': deletedAt.millisecondsSinceEpoch,
      'platform': platform,
      'external_id': externalId,
      'slug': slug,
      'reason': reason,
    };
  }
}

/// Central undo coordinator managing soft-deletes, 30-day retention, tombstones,
/// and staged undo windows for disconnect and wipe operations.
class UndoService {
  UndoService(this._db, [this._ref]);

  final AppDatabase _db;
  final Ref? _ref;
  static const _uuid = Uuid();
  bool _tableInitialized = false;

  /// Ensures SQLite tombstones and deleted_entities tables exist
  Future<void> _initTable() async {
    if (_tableInitialized) return;
    try {
      await _db.customStatement('''
        CREATE TABLE IF NOT EXISTS tombstones (
          id TEXT PRIMARY KEY NOT NULL,
          entity_type TEXT NOT NULL,
          entity_id TEXT NOT NULL,
          title TEXT NOT NULL,
          payload TEXT NOT NULL,
          deleted_at INTEGER NOT NULL,
          platform TEXT,
          external_id TEXT,
          slug TEXT,
          reason TEXT,
          is_permanent INTEGER NOT NULL DEFAULT 0
        );
      ''');
      final info =
          await _db.customSelect('PRAGMA table_info(tombstones);').get();
      final hasReason = info.any(
        (r) => (r.data['name'] as String?)?.toLowerCase() == 'reason',
      );
      if (!hasReason) {
        await _db.customStatement(
          'ALTER TABLE tombstones ADD COLUMN reason TEXT;',
        );
      }
      await _db.customStatement('''
        CREATE INDEX IF NOT EXISTS idx_tombstones_lookup 
        ON tombstones(platform, external_id, slug);
      ''');
      _tableInitialized = true;
      await autoPurgeExpired();
    } catch (_) {}
  }

  Future<void> ensureTombstonesTable() => _initTable();

  /// Checks if an external problem was deleted so repeated sync doesn't silently recreate it.
  Future<bool> isTombstoned(
    String platform, [
    String? externalId,
    String? slug,
  ]) async {
    await _initTable();
    try {
      final rows = await _db.customSelect(
        'SELECT id FROM tombstones WHERE platform = ? AND (external_id = ? OR slug = ?) LIMIT 1;',
        variables: [
          drift.Variable.withString(platform.toLowerCase()),
          drift.Variable.withString(externalId ?? ''),
          drift.Variable.withString(slug ?? ''),
        ],
      ).get();
      return rows.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Removes tombstone so user can explicitly re-import an item.
  Future<void> removeTombstone(String platform, String externalIdOrSlug) async {
    await _initTable();
    try {
      await _db.customStatement(
        'DELETE FROM tombstones WHERE platform = ? AND (external_id = ? OR slug = ?);',
        [platform.toLowerCase(), externalIdOrSlug, externalIdOrSlug],
      );
    } catch (_) {}
  }

  /// Soft deletes an ActivityEntry: saves full payload to tombstones,
  /// deletes from active activities table, and returns the DeletedEntity.
  Future<DeletedEntity> softDeleteActivity(
    ActivityEntry activity, {
    String? reason,
  }) async {
    await _initTable();
    final tombstoneId = _uuid.v4();

    final payload = {
      'id': activity.id,
      'title': activity.title,
      'platform': activity.platform,
      'topic': activity.topic,
      'difficulty': activity.difficulty,
      'completionDate': activity.completionDate.millisecondsSinceEpoch,
      'problemUrl': activity.problemUrl,
      'notes': activity.notes,
      'timeSpentMinutes': activity.timeSpentMinutes,
      'createdAt': activity.createdAt.millisecondsSinceEpoch,
      'source': activity.source,
      'externalId': activity.externalId,
      'problemNumber': activity.problemNumber,
      'slug': activity.slug,
      'solvedAt': activity.solvedAt?.millisecondsSinceEpoch,
      'firstAcceptedAt': activity.firstAcceptedAt?.millisecondsSinceEpoch,
      'language': activity.language,
      'runtimeMs': activity.runtimeMs,
      'runtimePercentile': activity.runtimePercentile,
      'memoryBytes': activity.memoryBytes,
      'memoryPercentile': activity.memoryPercentile,
      'tags': activity.tags,
      'solutionCode': activity.solutionCode,
      'githubSyncState': activity.githubSyncState,
      'githubPath': activity.githubPath,
    };

    final entity = DeletedEntity(
      id: tombstoneId,
      entityType: 'activity',
      entityId: activity.id,
      title: activity.title,
      payload: payload,
      deletedAt: DateTime.now(),
      platform: activity.platform.toLowerCase(),
      externalId: activity.externalId,
      slug: activity.slug,
      reason: reason,
    );

    await _db.customStatement(
      '''
      INSERT OR REPLACE INTO tombstones (id, entity_type, entity_id, title, payload, deleted_at, platform, external_id, slug, reason, is_permanent)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0);
      ''',
      [
        entity.id,
        entity.entityType,
        entity.entityId,
        entity.title,
        jsonEncode(entity.payload),
        entity.deletedAt.millisecondsSinceEpoch,
        entity.platform,
        entity.externalId,
        entity.slug,
        entity.reason,
      ],
    );

    // Delete from active activities table
    if (_ref != null) {
      await _ref.read(activityRepositoryProvider).deleteActivity(activity.id);
    } else {
      await (_db.delete(_db.activities)..where((t) => t.id.equals(activity.id)))
          .go();
    }

    return entity;
  }

  /// Restores a deleted entity back to its original table and removes tombstone.
  Future<bool> restore(String tombstoneId) async {
    await _initTable();
    try {
      final rows = await _db.customSelect(
        'SELECT * FROM tombstones WHERE id = ? LIMIT 1;',
        variables: [drift.Variable.withString(tombstoneId)],
      ).get();

      if (rows.isEmpty) return false;
      final entity = DeletedEntity.fromRow(rows.first.data);

      if (entity.entityType == 'activity') {
        final p = entity.payload;
        final companion = ActivitiesCompanion.insert(
          id: p['id'] as String,
          title: p['title'] as String,
          platform: p['platform'] as String,
          topic: p['topic'] as String,
          difficulty: p['difficulty'] as String,
          completionDate:
              DateTime.fromMillisecondsSinceEpoch(p['completionDate'] as int),
          problemUrl: drift.Value(p['problemUrl'] as String?),
          notes: drift.Value(p['notes'] as String?),
          timeSpentMinutes: drift.Value(p['timeSpentMinutes'] as int?),
          createdAt: drift.Value(p['createdAt'] != null
              ? DateTime.fromMillisecondsSinceEpoch(p['createdAt'] as int)
              : DateTime.now()),
          source: drift.Value((p['source'] as String?) ?? 'manual'),
          externalId: drift.Value(p['externalId'] as String?),
          problemNumber: drift.Value(p['problemNumber'] as String?),
          slug: drift.Value(p['slug'] as String?),
          solvedAt: drift.Value(p['solvedAt'] != null
              ? DateTime.fromMillisecondsSinceEpoch(p['solvedAt'] as int)
              : null),
          language: drift.Value(p['language'] as String?),
          runtimeMs: drift.Value(p['runtimeMs'] as int?),
          runtimePercentile:
              drift.Value((p['runtimePercentile'] as num?)?.toDouble()),
          memoryBytes: drift.Value(p['memoryBytes'] as int?),
          memoryPercentile:
              drift.Value((p['memoryPercentile'] as num?)?.toDouble()),
          tags: drift.Value(p['tags'] as String?),
          solutionCode: drift.Value(p['solutionCode'] as String?),
          githubSyncState:
              drift.Value((p['githubSyncState'] as String?) ?? 'none'),
          githubPath: drift.Value(p['githubPath'] as String?),
        );

        if (_ref != null) {
          await _ref.read(activityRepositoryProvider).insertActivity(companion);
        } else {
          await _db.into(_db.activities).insert(companion);
        }
      }

      // Remove from tombstones
      await _db.customStatement(
        'DELETE FROM tombstones WHERE id = ?;',
        [tombstoneId],
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Lists all recently deleted items sorted newest first.
  Future<List<DeletedEntity>> listRecentlyDeleted() async {
    await _initTable();
    try {
      final rows = await _db
          .customSelect(
            'SELECT * FROM tombstones WHERE is_permanent = 0 ORDER BY deleted_at DESC;',
          )
          .get();

      return rows.map((r) => DeletedEntity.fromRow(r.data)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<DeletedEntity>> getRecentlyDeleted() => listRecentlyDeleted();

  /// Permanently deletes an item from Recently Deleted, retaining tombstone to stop re-import.
  Future<void> deletePermanently(String tombstoneId) async {
    await _initTable();
    try {
      await _db.customStatement(
        'UPDATE tombstones SET is_permanent = 1, payload = "{}" WHERE id = ?;',
        [tombstoneId],
      );
    } catch (_) {}
  }

  Future<void> permanentDelete(String tombstoneId) =>
      deletePermanently(tombstoneId);

  Future<void> deleteForever(String tombstoneId) =>
      deletePermanently(tombstoneId);

  /// Empties all items from Recently Deleted, retaining tombstones.
  Future<void> emptyTrash() async {
    await _initTable();
    try {
      await _db.customStatement(
        'UPDATE tombstones SET is_permanent = 1, payload = "{}";',
      );
    } catch (_) {}
  }

  /// Purges expired items older than 30 days automatically.
  Future<int> autoPurgeExpired() async {
    try {
      final cutoff = DateTime.now()
          .subtract(const Duration(days: 30))
          .millisecondsSinceEpoch;
      final rows = await _db.customSelect(
        'DELETE FROM tombstones WHERE deleted_at < ? RETURNING id;',
        variables: [drift.Variable.withInt(cutoff)],
      ).get();
      return rows.length;
    } catch (_) {
      return 0;
    }
  }

  /// Shows standard 7-second undo snackbar with countdown and haptic feedback.
  static void showUndoSnackbar({
    required BuildContext context,
    required String message,
    required Future<void> Function() onUndo,
    Duration duration = const Duration(seconds: 7),
  }) {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: duration,
        backgroundColor: AppColors.darkSurfaceHigh,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.cardRadius,
          side: BorderSide(color: AppColors.darkBorder),
        ),
        margin: const EdgeInsets.all(16),
        content: Row(
          children: [
            const Icon(
              Icons.restore_rounded,
              color: AppColors.primary,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
              ),
            ),
          ],
        ),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: AppColors.primary,
          onPressed: () async {
            await Haptics.selectionClick();
            await onUndo();
          },
        ),
      ),
    );
  }

  /// Staged 10-second undo countdown for high-stakes actions like account disconnect or clear data.
  static Future<bool> showStagedConfirmationSheet({
    required BuildContext context,
    required String title,
    required String description,
    required String confirmButtonText,
    Duration gracePeriod = const Duration(seconds: 10),
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _StagedConfirmationDialog(
        title: title,
        description: description,
        confirmButtonText: confirmButtonText,
        gracePeriod: gracePeriod,
      ),
    );
    return result ?? false;
  }
}

class _StagedConfirmationDialog extends StatefulWidget {
  const _StagedConfirmationDialog({
    required this.title,
    required this.description,
    required this.confirmButtonText,
    required this.gracePeriod,
  });

  final String title;
  final String description;
  final String confirmButtonText;
  final Duration gracePeriod;

  @override
  State<_StagedConfirmationDialog> createState() =>
      _StagedConfirmationDialogState();
}

class _StagedConfirmationDialogState extends State<_StagedConfirmationDialog> {
  late int _secondsRemaining;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _secondsRemaining = widget.gracePeriod.inSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        if (_secondsRemaining > 1) {
          _secondsRemaining--;
        } else {
          _secondsRemaining = 0;
          _timer?.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canConfirm = _secondsRemaining == 0;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(color: AppColors.darkBorder),
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.darkBorder,
              borderRadius: AppRadii.pillRadius,
            ),
          ),
          const SizedBox(height: 20),
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.warning,
            size: 40,
          ),
          const SizedBox(height: 16),
          Text(
            widget.title,
            style: AppTypography.headingMedium.copyWith(
              color: AppColors.darkTextPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            widget.description,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.darkTextSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(
                    'Cancel',
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.darkTextSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canConfirm
                        ? AppColors.error
                        : AppColors.darkSurfaceHigh,
                    foregroundColor:
                        canConfirm ? Colors.white : AppColors.darkTextTertiary,
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadii.cardRadius,
                    ),
                  ),
                  onPressed:
                      canConfirm ? () => Navigator.of(context).pop(true) : null,
                  child: Text(
                    canConfirm
                        ? widget.confirmButtonText
                        : '${widget.confirmButtonText} (${_secondsRemaining}s)',
                    style: AppTypography.labelMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

final undoServiceProvider = Provider<UndoService>((ref) {
  final db = ref.watch(databaseProvider);
  return UndoService(db, ref);
});
