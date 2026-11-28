import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/empty_state.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';

final recentlyDeletedStreamProvider =
    FutureProvider.autoDispose<List<DeletedEntity>>((ref) async {
  final undoService = ref.watch(undoServiceProvider);
  return undoService.listRecentlyDeleted();
});

class RecentlyDeletedScreen extends ConsumerWidget {
  const RecentlyDeletedScreen({super.key});

  Future<void> _restoreItem(
    BuildContext context,
    WidgetRef ref,
    DeletedEntity item,
  ) async {
    final undoService = ref.read(undoServiceProvider);
    final success = await undoService.restore(item.id);
    if (context.mounted) {
      if (success) {
        ref.invalidate(recentlyDeletedStreamProvider);
        await Haptics.lightImpact();
        if (!context.mounted) return;
        AppSnackbar.showSuccess(context, 'Restored "${item.title}" to orbit.');
      } else {
        AppSnackbar.showError(context, 'Could not restore "${item.title}".');
      }
    }
  }

  Future<void> _deleteForever(
    BuildContext context,
    WidgetRef ref,
    DeletedEntity item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.cardRadius,
          side: BorderSide(color: AppColors.darkBorder),
        ),
        title: Text(
          'Delete Forever?',
          style: AppTypography.headingSmall
              .copyWith(color: AppColors.darkTextPrimary),
        ),
        content: Text(
          'Permanently delete "${item.title}"? This cannot be undone.',
          style: AppTypography.bodyMedium
              .copyWith(color: AppColors.darkTextSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete Forever'),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      final undoService = ref.read(undoServiceProvider);
      await undoService.deleteForever(item.id);
      await Haptics.lightImpact();
      if (!context.mounted) return;
      ref.invalidate(recentlyDeletedStreamProvider);
      AppSnackbar.showInfo(context, 'Permanently deleted "${item.title}".');
    }
  }

  Future<void> _emptyTrash(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.cardRadius,
          side: BorderSide(color: AppColors.darkBorder),
        ),
        title: Text(
          'Empty Trash?',
          style: AppTypography.headingSmall
              .copyWith(color: AppColors.darkTextPrimary),
        ),
        content: Text(
          'Permanently delete all items in Recently Deleted? This action is irreversible.',
          style: AppTypography.bodyMedium
              .copyWith(color: AppColors.darkTextSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Empty All'),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      final undoService = ref.read(undoServiceProvider);
      await undoService.emptyTrash();
      await Haptics.heavyImpact();
      if (!context.mounted) return;
      ref.invalidate(recentlyDeletedStreamProvider);
      AppSnackbar.showSuccess(context, 'Trash emptied.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deletedItemsAsync = ref.watch(recentlyDeletedStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: const Text('Recently Deleted'),
        actions: [
          deletedItemsAsync.maybeWhen(
            data: (items) {
              if (items.isEmpty) return const SizedBox.shrink();
              return TextButton(
                onPressed: () => _emptyTrash(context, ref),
                child: Text(
                  'Empty',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),
          const SizedBox(width: AppSpacing.sm8),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: deletedItemsAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
            error: (err, _) => Center(
              child: Text(
                'Could not load recently deleted items.',
                style: AppTypography.bodyMedium
                    .copyWith(color: AppColors.darkTextSecondary),
              ),
            ),
            data: (items) {
              if (items.isEmpty) {
                return const EmptyState(
                  title: 'Trash is Empty',
                  message:
                      'When you delete problems or notes, they stay here for 30 days before being removed forever.',
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(AppSpacing.pageMargin),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final daysLeft = item.daysRemaining;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md12),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.darkSurfaceHigh,
                                  borderRadius: AppRadii.pillRadius,
                                  border: Border.all(
                                      color: AppColors.darkBorderSubtle),
                                ),
                                child: Text(
                                  item.platform != null
                                      ? '${item.platform!.toUpperCase()} · ${item.entityType.toUpperCase()}'
                                      : item.entityType.toUpperCase(),
                                  style: AppTypography.labelSmall.copyWith(
                                    color: AppColors.primary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                daysLeft == 1
                                    ? '1 day left'
                                    : '$daysLeft days left',
                                style: AppTypography.bodySmall.copyWith(
                                  color: daysLeft <= 3
                                      ? AppColors.warning
                                      : AppColors.darkTextTertiary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm8),
                          Text(
                            item.title,
                            style: AppTypography.labelLarge.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkTextPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md12),
                          SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              alignment: WrapAlignment.end,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: AppSpacing.sm8,
                              runSpacing: AppSpacing.xs4,
                              children: [
                                TextButton.icon(
                                  icon: const Icon(
                                    Icons.delete_forever_rounded,
                                    size: 16,
                                    color: AppColors.darkTextSecondary,
                                  ),
                                  label: const Text('Delete Forever'),
                                  style: TextButton.styleFrom(
                                    foregroundColor:
                                        AppColors.darkTextSecondary,
                                    minimumSize: const Size(0, 38),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  onPressed: () =>
                                      _deleteForever(context, ref, item),
                                ),
                                ElevatedButton.icon(
                                  icon: const Icon(
                                    Icons.restore_rounded,
                                    size: 16,
                                    color: AppColors.black,
                                  ),
                                  label: const Text('Restore'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: AppColors.black,
                                    minimumSize: const Size(0, 38),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.md12,
                                      vertical: AppSpacing.xs4,
                                    ),
                                  ),
                                  onPressed: () =>
                                      _restoreItem(context, ref, item),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
