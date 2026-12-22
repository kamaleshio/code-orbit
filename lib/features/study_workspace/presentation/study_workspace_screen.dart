import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/features/study_workspace/presentation/widgets/problem_statement_view.dart';
import 'package:codeorbit/features/study_workspace/presentation/widgets/scratchpad_view.dart';
import 'package:codeorbit/features/study_workspace/presentation/widgets/topics_view.dart';
import 'package:codeorbit/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final activityByIdProvider =
    FutureProvider.family<ActivityEntry?, String>((ref, id) async {
  final db = ref.watch(databaseProvider);
  return db.activityDao.getActivityById(id);
});

class StudyWorkspaceScreen extends ConsumerStatefulWidget {
  const StudyWorkspaceScreen({
    super.key,
    required this.activityId,
  });

  final String activityId;

  @override
  ConsumerState<StudyWorkspaceScreen> createState() =>
      _StudyWorkspaceScreenState();
}

class _StudyWorkspaceScreenState extends ConsumerState<StudyWorkspaceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _activeTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this)
      ..addListener(_handleTabChange);
  }

  void _handleTabChange() {
    if (_activeTabIndex != _tabController.index && mounted) {
      setState(() => _activeTabIndex = _tabController.index);
    }
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_handleTabChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activityAsync = ref.watch(activityByIdProvider(widget.activityId));

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.darkSurface,
        elevation: 0,
        title: activityAsync.when(
          loading: () => const Text('Study Workspace'),
          error: (_, __) => const Text('Study Workspace'),
          data: (act) => Text(
            act != null
                ? '${act.problemNumber != null ? '${act.problemNumber}. ' : ''}${act.title}'
                : 'Study Workspace',
            style: AppTypography.headingSmall.copyWith(
              color: AppColors.darkTextPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.darkTextSecondary,
          labelStyle: AppTypography.labelMedium.copyWith(
            fontWeight: FontWeight.bold,
          ),
          tabs: const [
            Tab(
                icon: Icon(Icons.description_outlined, size: 20),
                text: 'Problem'),
            Tab(icon: Icon(Icons.draw_outlined, size: 20), text: 'Scratchpad'),
            Tab(icon: Icon(Icons.topic_outlined, size: 20), text: 'Topics'),
          ],
        ),
      ),
      body: SafeArea(
        child: activityAsync.when(
          loading: () => const Center(child: OrbitLoader(size: 44)),
          error: (err, _) => Center(
            child: Text(
              'Error loading problem: $err',
              style: AppTypography.bodyMedium.copyWith(color: AppColors.error),
            ),
          ),
          data: (activity) {
            if (activity == null) {
              return Center(
                child: Text(
                  'Problem not found.',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.darkTextSecondary,
                  ),
                ),
              );
            }

            final firstTag = (activity.tags ?? '')
                .split(',')
                .map((t) => t.trim())
                .firstWhere((t) => t.isNotEmpty, orElse: () => 'Binary Search');

            return TabBarView(
              controller: _tabController,
              // Disable horizontal tab swiping while Scratchpad (index 1) is
              // active so freehand SketchCanvas strokes never conflict.
              physics: _activeTabIndex == 1
                  ? const NeverScrollableScrollPhysics()
                  : const ClampingScrollPhysics(),
              children: [
                // 1. Problem Statement
                ProblemStatementView(activity: activity),

                // 2. Scratchpad (memo.txt + sketches)
                ScratchpadView(activity: activity),

                // 3. Topics (Topic notes + Templates + Solved list)
                TopicsView(initialTopic: firstTag),
              ],
            );
          },
        ),
      ),
    );
  }
}
