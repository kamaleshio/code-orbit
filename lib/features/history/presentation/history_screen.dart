import 'dart:async';

import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/date_formatter.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/widgets/empty_state.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/core/widgets/shimmer.dart';
import 'package:codeorbit/core/widgets/staggered_entrance.dart';
import 'package:codeorbit/features/activity/presentation/add_problem_chooser.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/history/presentation/widgets/activity_list_tile.dart';
import 'package:codeorbit/features/history/presentation/widgets/history_filter_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      unawaited(ref.read(pagedActivitiesProvider.notifier).loadNextPage());
    }
  }

  void _onSearchChanged(String val) {
    ref.read(activityFilterProvider.notifier).setSearch(val);
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(activityFilterProvider.notifier).setSearch('', immediate: true);
  }

  Future<void> _deleteActivity(ActivityEntry activity) async {
    final undoService = ref.read(undoServiceProvider);
    final entity = await undoService.softDeleteActivity(activity);
    await Haptics.lightImpact();

    if (mounted) {
      unawaited(ref.read(pagedActivitiesProvider.notifier).loadFirstPage());
      UndoService.showUndoSnackbar(
        context: context,
        message: 'Deleted "${activity.title}".',
        onUndo: () async {
          await undoService.restore(entity.id);
          unawaited(ref.read(pagedActivitiesProvider.notifier).loadFirstPage());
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

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const HistoryFilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filterState = ref.watch(activityFilterProvider);
    final pagedState = ref.watch(pagedActivitiesProvider);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: Text(
          AppStrings.historyTitle,
          style: AppTypography.headingMedium,
        ),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: filterState.hasActiveFilters,
              backgroundColor: AppColors.primary,
              smallSize: 8,
              child: const Icon(Icons.filter_list_rounded),
            ),
            tooltip: 'Filter problems',
            onPressed: _openFilterSheet,
          ),
        ],
      ),
      body: ResponsiveContainer(
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.darkSurface,
          onRefresh: () =>
              ref.read(pagedActivitiesProvider.notifier).loadFirstPage(),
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
                  style: AppTypography.bodyMedium,
                  decoration: InputDecoration(
                    hintText: 'Search problems by title...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.darkTextSecondary,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.darkTextSecondary,
                            ),
                            onPressed: _clearSearch,
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.darkSurface,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md16,
                      vertical: AppSpacing.md12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: AppRadii.inputRadius,
                      borderSide: const BorderSide(
                        color: AppColors.darkBorderSubtle,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppRadii.inputRadius,
                      borderSide: const BorderSide(
                        color: AppColors.darkBorderSubtle,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppRadii.inputRadius,
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),

              // Active filter tags row
              if (filterState.hasActiveFilters)
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageMargin,
                  ),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      if (filterState.platform != null)
                        _buildFilterTag(
                          filterState.platform!,
                          () => ref
                              .read(activityFilterProvider.notifier)
                              .setPlatform(null),
                        ),
                      if (filterState.topic != null)
                        _buildFilterTag(
                          filterState.topic!,
                          () => ref
                              .read(activityFilterProvider.notifier)
                              .setTopic(null),
                        ),
                      if (filterState.difficulty != null)
                        _buildFilterTag(
                          filterState.difficulty!,
                          () => ref
                              .read(activityFilterProvider.notifier)
                              .setDifficulty(null),
                        ),
                      if (filterState.startDate != null)
                        _buildFilterTag(
                          'From: ${DateFormatter.formatIso(filterState.startDate!)}',
                          () => ref
                              .read(activityFilterProvider.notifier)
                              .setDateRange(null, filterState.endDate),
                        ),
                      TextButton(
                        onPressed: () {
                          _clearSearch();
                          ref
                              .read(activityFilterProvider.notifier)
                              .resetFilters();
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          visualDensity: VisualDensity.compact,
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

              // Main Paginated List
              Expanded(
                child: Builder(
                  builder: (context) {
                    if (pagedState.isLoading && pagedState.items.isEmpty) {
                      return ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.pageMargin,
                          vertical: AppSpacing.md12,
                        ),
                        itemCount: 5,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppSpacing.sm8),
                        itemBuilder: (_, __) => const ActivityCardSkeleton(),
                      );
                    }

                    if (pagedState.items.isEmpty) {
                      final hasFilterOrSearch =
                          _searchController.text.trim().isNotEmpty ||
                              filterState.hasActiveFilters;
                      if (!hasFilterOrSearch) {
                        return EmptyState(
                          title: 'No solves yet. Add your first problem',
                          message:
                              'Log a manual solve or sync your LeetCode account to build your history.',
                          actionLabel: AppStrings.logProblem,
                          actionIcon: Icons.add_rounded,
                          onAction: () => showAddProblemOptionsSheet(context),
                        );
                      }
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

                    final grouped = _groupByDate(pagedState.items);
                    final sectionCount = grouped.keys.length;

                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.pageMargin,
                        vertical: AppSpacing.sm8,
                      ),
                      itemCount: sectionCount + (pagedState.hasMore ? 1 : 0),
                      itemBuilder: (context, sectionIndex) {
                        // Loading footer for keyset pagination
                        if (sectionIndex == sectionCount) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.md16,
                            ),
                            child: Center(child: OrbitLoader(size: 24)),
                          );
                        }

                        final header = grouped.keys.elementAt(sectionIndex);
                        final sectionItems = grouped[header]!;

                        return StaggeredEntrance(
                          index: sectionIndex,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 6,
                                  bottom: 4,
                                  left: AppSpacing.xs4,
                                  right: AppSpacing.xs4,
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      header,
                                      style: AppTypography.labelMedium.copyWith(
                                        color: AppColors.darkTextSecondary,
                                        fontWeight: FontWeight.w600,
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
                              ...sectionItems.map((activity) {
                                final showPlatformTag = ref
                                        .watch(allStatsProvider)
                                        .platformCounts
                                        .length >
                                    1;
                                return ActivityListTile(
                                  activity: activity,
                                  showPlatformTag: showPlatformTag,
                                  onTap: () => context
                                      .push('/activity/edit/${activity.id}'),
                                  onDelete: () => _deleteActivity(activity),
                                );
                              }),
                              const SizedBox(height: 4),
                            ],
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
