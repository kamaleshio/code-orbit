import 'dart:async';

import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/constants/figma_assets.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/date_formatter.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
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
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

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

  Map<String, List<ActivityEntry>> _groupByMonth(List<ActivityEntry> list) {
    final map = <String, List<ActivityEntry>>{};
    final fmt = DateFormat('MMMM yyyy');
    for (final item in list) {
      final header = fmt.format(item.completionDate);
      map.putIfAbsent(header, () => []).add(item);
    }
    return map;
  }

  Future<void> _handleRefresh() async {
    final res =
        await ref.read(syncCoordinatorProvider).refreshAllAndCheckStatus();
    if (!mounted) return;
    if (!res.success) {
      final l10n = AppLocalizations.of(context);
      AppSnackbar.showError(
        context,
        res.errorMessage ??
            (l10n?.refreshFailedRetry ??
                'Could not complete sync. Please retry.'),
        actionLabel: res.error?.actionLabel ?? l10n?.retryAction ?? 'Retry',
        onAction: _handleRefresh,
      );
    }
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
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Figma History Header (46:457)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg20,
                  21,
                  AppSpacing.lg20,
                  10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n?.navHistory ?? AppStrings.historyTitle,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: ['NotoSansTamil'],
                        fontSize: 32,
                        height: 36 / 32,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.95,
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Find and revisit your solved problems.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: ['NotoSansTamil'],
                        fontSize: 13,
                        height: 19 / 13,
                        color: AppColors.darkTextTertiary,
                      ),
                    ),
                  ],
                ),
              ),

              // Side-by-side Search + Filters Row
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg20,
                  10,
                  AppSpacing.lg20,
                  8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: _onSearchChanged,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          color: AppColors.darkTextPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search by title',
                          hintStyle: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: ['NotoSansTamil'],
                            fontSize: 13,
                            color: AppColors.darkTextTertiary,
                          ),
                          prefixIcon: Padding(
                            padding: const EdgeInsets.all(13),
                            child: SvgPicture.asset(
                              FigmaAssets.searchIcon,
                              width: 18,
                              height: 18,
                            ),
                          ),
                          prefixIconConstraints: const BoxConstraints(
                            minWidth: 42,
                            minHeight: 42,
                          ),
                          suffixIcon: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 150),
                            child: _searchController.text.isNotEmpty
                                ? IconButton(
                                    key: const ValueKey('clear_search'),
                                    tooltip: 'Clear search',
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                      color: AppColors.darkTextSecondary,
                                    ),
                                    onPressed: _clearSearch,
                                  )
                                : const SizedBox.shrink(
                                    key: ValueKey('empty_search_suffix'),
                                  ),
                          ),
                          filled: true,
                          fillColor: AppColors.darkSurface,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 13,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: AppColors.darkBorderSubtle),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: AppColors.darkBorderSubtle),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: _openFilterSheet,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: filterState.hasActiveFilters
                              ? AppColors.goldPillBg
                              : AppColors.darkSurface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: filterState.hasActiveFilters
                                ? AppColors.goldBorder
                                : const Color(0xFF373B3F),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(
                              FigmaAssets.filterIcon,
                              width: 18,
                              height: 18,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              'Filters',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: const ['NotoSansTamil'],
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: filterState.hasActiveFilters
                                    ? AppColors.primary
                                    : AppColors.darkTextPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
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
                      AppButton(
                        text: 'Clear all',
                        variant: AppButtonVariant.text,
                        isFullWidth: false,
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        onPressed: () {
                          _clearSearch();
                          ref
                              .read(activityFilterProvider.notifier)
                              .resetFilters();
                        },
                      ),
                    ],
                  ),
                ),

              // Main Paginated List inside yellow RefreshIndicator
              Expanded(
                child: OrbitPullRefreshView(
                  onRefresh: _handleRefresh,
                  child: Builder(
                    builder: (context) {
                      if (pagedState.isLoading && pagedState.items.isEmpty) {
                        return const HistoryFullSkeleton();
                      }

                      if (pagedState.items.isEmpty) {
                        final hasFilterOrSearch =
                            _searchController.text.trim().isNotEmpty ||
                                filterState.hasActiveFilters;
                        return LayoutBuilder(
                          builder: (context, constraints) =>
                              SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight,
                              ),
                              child: !hasFilterOrSearch
                                  ? EmptyState(
                                      title:
                                          'No solves yet. Add your first problem',
                                      message:
                                          'Log a manual solve or sync your LeetCode account to build your history.',
                                      actionLabel: l10n?.logASolve ??
                                          AppStrings.logProblem,
                                      actionIcon: Icons.add_rounded,
                                      onAction: () =>
                                          showAddProblemOptionsSheet(context),
                                    )
                                  : EmptyState(
                                      title: 'No matching problems',
                                      message:
                                          'Try clearing your search query or filters to see your problems.',
                                      actionLabel: 'Clear Filters',
                                      actionIcon: Icons.refresh_rounded,
                                      onAction: () {
                                        _clearSearch();
                                        ref
                                            .read(
                                                activityFilterProvider.notifier)
                                            .resetFilters();
                                      },
                                    ),
                            ),
                          ),
                        );
                      }

                      final grouped = _groupByMonth(pagedState.items);
                      final sectionCount = grouped.keys.length;
                      final showPlatformTag =
                          ref.watch(allStatsProvider).platformCounts.length > 1;

                      return ListView.builder(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg20,
                          10,
                          AppSpacing.lg20,
                          24,
                        ),
                        itemCount: sectionCount + (pagedState.hasMore ? 1 : 0),
                        itemBuilder: (context, sectionIndex) {
                          if (sectionIndex == sectionCount) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: AppSpacing.md16,
                              ),
                              child: Center(child: OrbitLoader(size: 24)),
                            );
                          }

                          final monthHeader =
                              grouped.keys.elementAt(sectionIndex);
                          final sectionItems = grouped[monthHeader]!;

                          return StaggeredEntrance(
                            index: sectionIndex,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 19),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    monthHeader,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 16,
                                      height: 21 / 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.darkTextPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 9),
                                  Container(
                                    padding: const EdgeInsets.only(
                                      left: 12,
                                      right: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.darkSurface,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: AppColors.darkBorderSubtle,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        for (var i = 0;
                                            i < sectionItems.length;
                                            i++) ...[
                                          if (i > 0)
                                            const Divider(
                                              height: 1,
                                              thickness: 1,
                                              color: AppColors.darkBorderSubtle,
                                            ),
                                          ActivityListTile(
                                            activity: sectionItems[i],
                                            showPlatformTag: showPlatformTag,
                                            historyGrouped: true,
                                            onTap: () => context.push(
                                              '/activity/edit/${sectionItems[i].id}',
                                            ),
                                            onDelete: () => _deleteActivity(
                                                sectionItems[i]),
                                          ),
                                        ],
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
