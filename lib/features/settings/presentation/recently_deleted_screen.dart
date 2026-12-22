import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/app_state_view.dart';
import 'package:codeorbit/core/widgets/empty_state.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/core/widgets/skeleton_system.dart';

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
          AppButton(
            text: 'Cancel',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            foregroundColor: AppColors.darkTextSecondary,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          AppButton(
            text: 'Delete Forever',
            variant: AppButtonVariant.danger,
            isFullWidth: false,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      final undoService = ref.read(undoServiceProvider);
      await undoService.deleteForever(item.id);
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
          AppButton(
            text: 'Cancel',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            foregroundColor: AppColors.darkTextSecondary,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          AppButton(
            text: 'Empty All',
            variant: AppButtonVariant.danger,
            isFullWidth: false,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      final undoService = ref.read(undoServiceProvider);
      await undoService.emptyTrash();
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
              return AppButton(
                text: 'Empty',
                variant: AppButtonVariant.text,
                isFullWidth: false,
                foregroundColor: AppColors.error,
                onPressed: () => _emptyTrash(context, ref),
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
            loading: () => const RecentlyDeletedSkeleton(),
            error: (_, __) => OrbitPullRefreshView(
              onRefresh: () =>
                  ref.refresh(recentlyDeletedStreamProvider.future),
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(minHeight: constraints.maxHeight),
                    child: AppStateView(
                      kind: AppStateKind.databaseFailure,
                      title: 'Could not load recently deleted items',
                      message:
                          'Pull down to refresh or tap Retry to read your local trash items.',
                      onAction: () =>
                          ref.invalidate(recentlyDeletedStreamProvider),
                    ),
                  ),
                ),
              ),
            ),
            data: (items) {
              if (items.isEmpty) {
                return OrbitPullRefreshView(
                  onRefresh: () =>
                      ref.refresh(recentlyDeletedStreamProvider.future),
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: ConstrainedBox(
                        constraints:
                            BoxConstraints(minHeight: constraints.maxHeight),
                        child: const EmptyState(
                          title: 'Trash is Empty',
                          message:
                              'When you delete problems or notes, they stay here for 30 days before being removed forever.',
                        ),
                      ),
                    ),
                  ),
                );
              }

              return OrbitPullRefreshView(
                onRefresh: () =>
                    ref.refresh(recentlyDeletedStreamProvider.future),
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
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
                                  AppButton(
                                    text: 'Delete Forever',
                                    variant: AppButtonVariant.text,
                                    isFullWidth: false,
                                    icon: Icons.delete_forever_rounded,
                                    foregroundColor:
                                        AppColors.darkTextSecondary,
                                    onPressed: () =>
                                        _deleteForever(context, ref, item),
                                  ),
                                  AppButton(
                                    text: 'Restore',
                                    isFullWidth: false,
                                    icon: Icons.restore_rounded,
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
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
