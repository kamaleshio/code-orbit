import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/date_formatter.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/empty_state.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/core/widgets/staggered_entrance.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/history/presentation/widgets/activity_list_tile.dart';
import 'package:codeorbit/features/history/presentation/widgets/history_filter_sheet.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    ref.read(activityFilterProvider.notifier).setSearch(val);
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(activityFilterProvider.notifier).setSearch('');
  }

  Future<void> _deleteActivity(ActivityEntry activity) async {
    final repo = ref.read(activityRepositoryProvider);
    await repo.deleteActivity(activity.id);
    await Haptics.lightImpact();

    if (mounted) {
      AppSnackbar.showAction(
        context,
        'Problem "${activity.title}" removed',
        actionLabel: 'UNDO',
        onAction: () async {
          await repo.restoreActivity(activity);
          await Haptics.selectionClick();
        },
      );
    }
  }

  Map<String, List<ActivityEntry>> _groupByDate(List<ActivityEntry> list) {
    final map = <String, List<ActivityEntry>>{};
    for (final item in list) {
      final header = DateFormatter.relativeDate(item.completionDate);
      map.putIfAbsent(header, () => []).add(item);
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final filterState = ref.watch(activityFilterProvider);
    final filteredAsync = ref.watch(filteredActivitiesStreamProvider);
    final allAsync = ref.watch(allActivitiesStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: Text(
          AppStrings.navHistory,
          style: AppTypography.headingLarge.copyWith(
            color: AppColors.darkTextPrimary,
          ),
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.filter_list_rounded),
                tooltip: 'Filter',
                onPressed: () => HistoryFilterSheet.show(context),
              ),
              if (filterState.hasActiveFilters)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.sm8),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.black,
        elevation: 4,
        onPressed: () => context.push('/activity/add'),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageMargin,
                  vertical: AppSpacing.sm8,
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.darkTextPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search problems by title...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.darkTextTertiary,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: _clearSearch,
                          )
                        : null,
                  ),
                ),
              ),

              // Active Filter Tags Row
              if (filterState.hasActiveFilters)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageMargin,
                    vertical: AppSpacing.xs4,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        if (filterState.platform != null)
                          _buildFilterTag(
                            'Platform: ${filterState.platform}',
                            () => ref
                                .read(activityFilterProvider.notifier)
                                .setPlatform(null),
                          ),
                        if (filterState.difficulty != null)
                          _buildFilterTag(
                            'Difficulty: ${filterState.difficulty}',
                            () => ref
                                .read(activityFilterProvider.notifier)
                                .setDifficulty(null),
                          ),
                        if (filterState.topic != null)
                          _buildFilterTag(
                            'Topic: ${filterState.topic}',
                            () => ref
                                .read(activityFilterProvider.notifier)
                                .setTopic(null),
                          ),
                        if (filterState.startDate != null)
                          _buildFilterTag(
                            'Date range active',
                            () => ref
                                .read(activityFilterProvider.notifier)
                                .setDateRange(null, null),
                          ),
                        TextButton(
                          onPressed: () => ref
                              .read(activityFilterProvider.notifier)
                              .resetFilters(),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: Text(
                            'Clear all',
                            style: AppTypography.codeSmall.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Main List / Empty State
              Expanded(
                child: allAsync.when(
                  loading: () => const Center(child: OrbitLoader()),
                  error: (err, _) => Center(child: Text('Error: $err')),
                  data: (allActivities) {
                    if (allActivities.isEmpty) {
                      return EmptyState(
                        title: AppStrings.emptyHistoryTitle,
                        message: AppStrings.emptyHistoryMessage,
                        actionLabel: AppStrings.logProblem,
                        actionIcon: Icons.add_rounded,
                        onAction: () => context.push('/activity/add'),
                      );
                    }

                    return filteredAsync.when(
                      loading: () => const Center(child: OrbitLoader()),
                      error: (err, _) => Center(child: Text('Error: $err')),
                      data: (filteredList) {
                        if (filteredList.isEmpty) {
                          return EmptyState(
                            title: 'No matching problems',
                            message:
                                'Try clearing your search query or filters to see your problems.',
                            actionLabel: 'Clear Filters',
                            actionIcon: Icons.refresh_rounded,
                            onAction: () {
                              _clearSearch();
                              ref
                                  .read(activityFilterProvider.notifier)
                                  .resetFilters();
                            },
                          );
                        }

                        final grouped = _groupByDate(filteredList);

                        return RefreshIndicator(
                          color: AppColors.primary,
                          backgroundColor: AppColors.darkSurface,
                          onRefresh: () async {
                            ref.invalidate(filteredActivitiesStreamProvider);
                          },
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.pageMargin,
                              vertical: AppSpacing.md12,
                            ),
                            itemCount: grouped.keys.length,
                            itemBuilder: (context, sectionIndex) {
                              final header =
                                  grouped.keys.elementAt(sectionIndex);
                              final sectionItems = grouped[header]!;

                              return StaggeredEntrance(
                                index: sectionIndex,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Section Date Header
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: AppSpacing.sm8,
                                        horizontal: AppSpacing.xs4,
                                      ),
                                      child: Row(
                                        children: [
                                          Text(
                                            header.toUpperCase(),
                                            style:
                                                AppTypography.codeSmall.copyWith(
                                              color: AppColors.primary,
                                              letterSpacing: 1.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.sm8),
                                          Expanded(
                                            child: Container(
                                              height: 1,
                                              color: AppColors.darkBorderSubtle,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Section Items
                                    ...sectionItems.map((activity) {
                                      return ActivityListTile(
                                        activity: activity,
                                        onTap: () => context.push(
                                            '/activity/edit/${activity.id}'),
                                        onDelete: () =>
                                            _deleteActivity(activity),
                                      );
                                    }),
                                    const SizedBox(height: AppSpacing.sm8),
                                  ],
                                ),
                              );
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterTag(String label, VoidCallback onRemove) {
    return Container(
      margin: const EdgeInsets.only(right: AppSpacing.sm8),
      padding: const EdgeInsets.only(left: 10, right: 4, top: 4, bottom: 4),
      decoration: BoxDecoration(
        color: AppColors.darkSurfaceHigh,
        borderRadius: AppRadii.pillRadius,
        border: Border.all(color: AppColors.darkBorderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTypography.codeSmall.copyWith(
              color: AppColors.darkTextSecondary,
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onRemove,
            borderRadius: BorderRadius.circular(12),
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: Icon(
                Icons.close_rounded,
                size: 14,
                color: AppColors.darkTextSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
