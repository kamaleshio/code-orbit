import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/orbit_logo.dart';
import 'package:codeorbit/features/rewards/domain/rewards_config.dart';
import 'package:codeorbit/features/rewards/presentation/accepted_and_pushed_overlay.dart';
import 'package:codeorbit/features/rewards/services/rewards_service.dart';

class SuccessMomentSheet extends ConsumerStatefulWidget {
  const SuccessMomentSheet({
    required this.problemTitle,
    required this.difficulty,
    required this.topic,
    this.newMilestoneTitle,
    this.pushedToRepo,
    this.commitUrl,
    this.pendingPush = false,
    this.streakDays,
    super.key,
  });

  final String problemTitle;
  final String difficulty;
  final String topic;
  final String? newMilestoneTitle;
  final String? pushedToRepo;
  final String? commitUrl;
  final bool pendingPush;
  final int? streakDays;

  static Future<void> show(
    BuildContext context, {
    required String problemTitle,
    required String difficulty,
    required String topic,
    String? newMilestoneTitle,
    String? pushedToRepo,
    String? commitUrl,
    bool pendingPush = false,
    int? streakDays,
  }) async {
    if (pushedToRepo != null || pendingPush) {
      await AcceptedAndPushedOverlay.show(
        context,
        problemTitle: problemTitle,
        difficulty: difficulty,
        pushedToRepo: pushedToRepo,
        commitUrl: commitUrl,
        pendingPush: pendingPush,
        streakDays: streakDays ?? 0,
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SuccessMomentSheet(
        problemTitle: problemTitle,
        difficulty: difficulty,
        topic: topic,
        newMilestoneTitle: newMilestoneTitle,
        pushedToRepo: pushedToRepo,
        commitUrl: commitUrl,
        pendingPush: pendingPush,
        streakDays: streakDays,
      ),
    );
  }

  @override
  ConsumerState<SuccessMomentSheet> createState() => _SuccessMomentSheetState();
}

class _SuccessMomentSheetState extends ConsumerState<SuccessMomentSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    final reduceMotion = ref.read(userProfileProvider).reduceMotion;

    _animController = AnimationController(
      vsync: this,
      duration: reduceMotion
          ? const Duration(milliseconds: 100)
          : const Duration(milliseconds: 600),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutBack,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeIn,
    );

    _animController.forward();
    AppHaptics.mediumImpact();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  int get _stardustReward {
    final diff = widget.difficulty.toLowerCase();
    if (diff == 'hard') return StardustRules.hardProblem;
    if (diff == 'medium') return StardustRules.mediumProblem;
    return StardustRules.easyProblem;
  }

  @override
  Widget build(BuildContext context) {
    final rewards = ref.watch(rewardsProvider);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(color: AppColors.darkBorder),
        ),
      ),
      padding: EdgeInsets.only(
        left: AppSpacing.lg24,
        right: AppSpacing.lg24,
        top: AppSpacing.lg24,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl32,
      ),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Cosmic Handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.darkBorder,
                  borderRadius: AppRadii.fullBorder,
                ),
              ),
              const SizedBox(height: AppSpacing.lg24),

              // Glowing Logo / Badge
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.15),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.6),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 18,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Center(
                  child: OrbitLogo(size: 40),
                ),
              ),
              const SizedBox(height: AppSpacing.md16),

              Text(
                'Orbit Advance!',
                style: AppTypography.headingLarge.copyWith(
                  color: AppColors.darkTextPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs4),
              Text(
                widget.problemTitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.darkTextSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg24),

              // Rewards summary card
              AppCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // Stardust earned
                    Column(
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.auto_awesome,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: AppSpacing.xs4),
                            Text(
                              '+$_stardustReward',
                              style: AppTypography.headingMedium.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs4),
                        Text(
                          'Stardust',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: 1,
                      height: 36,
                      color: AppColors.darkBorderSubtle,
                    ),
                    // Topic
                    Column(
                      children: [
                        Text(
                          widget.topic.isNotEmpty ? widget.topic : 'General',
                          style: AppTypography.headingMedium.copyWith(
                            color: AppColors.darkTextPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs4),
                        Text(
                          'Topic Constellation',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: 1,
                      height: 36,
                      color: AppColors.darkBorderSubtle,
                    ),
                    // Difficulty
                    Column(
                      children: [
                        Text(
                          widget.difficulty,
                          style: AppTypography.headingMedium.copyWith(
                            color: _getDifficultyColor(widget.difficulty),
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs4),
                        Text(
                          'Tier',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              if (widget.newMilestoneTitle != null) ...[
                const SizedBox(height: AppSpacing.md16),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: AppRadii.cardRadius,
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.military_tech_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
                      const SizedBox(width: AppSpacing.sm8),
                      Expanded(
                        child: Text(
                          'Milestone Unlocked: ${widget.newMilestoneTitle}!',
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.lg24),
              // Next step motivator
              Text(
                rewards.nextRewardSummary,
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.darkTextTertiary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg24),

              // Action button
              AppButton(
                text: 'Return to Orbit',
                icon: Icons.check_circle_outline_rounded,
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getDifficultyColor(String diff) {
    final lower = diff.toLowerCase();
    if (lower == 'hard') return AppColors.error;
    if (lower == 'medium') return AppColors.primary;
    return AppColors.success;
  }
}
