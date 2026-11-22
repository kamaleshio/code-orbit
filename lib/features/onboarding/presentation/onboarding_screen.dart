import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/features/onboarding/presentation/widgets/onboarding_illustrations.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _animController;
  int _currentPage = 0;
  bool _notificationsRequested = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('has_seen_onboarding', true);
    } catch (_) {}

    if (mounted) {
      context.go('/dashboard');
    }
  }

  Future<void> _requestNotificationPermission() async {
    final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    final androidImpl =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      await androidImpl.requestNotificationsPermission();
    }
    setState(() {
      _notificationsRequested = true;
    });
  }

  void _onNextPressed() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: ResponsiveContainer(
          child: Column(
            children: [
              // Top Bar with Skip Button
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg24,
                  vertical: AppSpacing.sm8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 48),
                    // Orbit mini brand pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md12,
                        vertical: AppSpacing.xs4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.darkSurfaceHigh,
                        borderRadius: AppRadii.pillRadius,
                        border: Border.all(
                          color: AppColors.darkBorderSubtle,
                        ),
                      ),
                      child: Text(
                        'Step ${_currentPage + 1} of 3',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    // Skip button
                    AnimatedOpacity(
                      opacity: _currentPage < 2 ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: TextButton(
                        onPressed:
                            _currentPage < 2 ? _completeOnboarding : null,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.darkTextSecondary,
                        ),
                        child: Text(
                          'Skip',
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // PageView Content
              Expanded(
                child: AnimatedBuilder(
                  animation: _animController,
                  builder: (context, child) {
                    return PageView(
                      controller: _pageController,
                      onPageChanged: (index) {
                        setState(() {
                          _currentPage = index;
                        });
                      },
                      children: [
                        _buildPage(
                          illustration: OnboardingOrbitSatellitesIllustration(
                            animationValue: _animController.value,
                          ),
                          title: 'Log Every Orbit',
                          subtitle:
                              'One unified place for LeetCode, HackerRank, Codeforces, and personal problems. Track topics, difficulties, and time spent without tab overload.',
                        ),
                        _buildPage(
                          illustration: OnboardingStreakRingsIllustration(
                            animationValue: _animController.value,
                          ),
                          title: 'Stay in Orbit',
                          subtitle:
                              'Build an unbreakable habit. Watch your weekly orbit ring fill with each day of practice, and unlock streak milestones from 3 to 30 days.',
                        ),
                        _buildPage(
                          illustration: OnboardingReminderIllustration(
                            animationValue: _animController.value,
                          ),
                          title: 'Never Miss a Day',
                          subtitle:
                              'Set a gentle daily reminder at your peak focus hour. A single ping keeps your momentum alive and your orbit unbroken.',
                          extraContent: _buildNotificationPrompt(),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // Bottom Indicator & Morphing Action Button
              Padding(
                padding: AppSpacing.pagePadding,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Animated Page Indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        final isSelected = index == _currentPage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: isSelected ? 28 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.darkBorderSubtle,
                            borderRadius: AppRadii.pillRadius,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: AppSpacing.lg24),
                    // Morphing Action Button
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: _currentPage == 2
                          ? AppButton(
                              key: const ValueKey('finish_btn'),
                              text: 'Launch Code Orbit',
                              icon: Icons.rocket_launch_rounded,
                              onPressed: _completeOnboarding,
                            )
                          : AppButton(
                              key: const ValueKey('next_btn'),
                              text: 'Continue',
                              icon: Icons.arrow_forward_rounded,
                              onPressed: _onNextPressed,
                            ),
                    ),
                    const SizedBox(height: AppSpacing.sm8),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPage({
    required Widget illustration,
    required String title,
    required String subtitle,
    Widget? extraContent,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: AppSpacing.lg24),
          illustration,
          const SizedBox(height: AppSpacing.xl32),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.displayMedium.copyWith(
              color: AppColors.darkTextPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.md12),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTypography.bodyLarge.copyWith(
              color: AppColors.darkTextSecondary,
              height: 1.5,
            ),
          ),
          if (extraContent != null) ...[
            const SizedBox(height: AppSpacing.lg24),
            extraContent,
          ],
          const SizedBox(height: AppSpacing.lg24),
        ],
      ),
    );
  }

  Widget _buildNotificationPrompt() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(
          color: AppColors.darkBorderSubtle,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.md12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily reminder alerts',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _notificationsRequested
                      ? 'Permission requested'
                      : "Notify when it's practice time",
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.darkTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (!_notificationsRequested)
            TextButton(
              onPressed: _requestNotificationPermission,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.darkSurfaceHigh,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md12,
                  vertical: AppSpacing.xs4,
                ),
              ),
              child: Text(
                'Allow',
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            const Icon(
              Icons.check_circle_rounded,
              color: AppColors.success,
              size: 20,
            ),
        ],
      ),
    );
  }
}
