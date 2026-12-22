import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/constants/figma_assets.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_motion.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/orbit_logo.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:codeorbit/features/activity/presentation/add_edit_activity_screen.dart';
import 'package:codeorbit/features/dashboard/presentation/dashboard_screen.dart';
import 'package:codeorbit/features/history/presentation/history_screen.dart';
import 'package:codeorbit/features/insights/presentation/insights_screen.dart';
import 'package:codeorbit/features/integrations/presentation/connected_accounts_screen.dart';
import 'package:codeorbit/features/integrations/presentation/github_repo_screen.dart';
import 'package:codeorbit/features/integrations/presentation/solve_on_leetcode_screen.dart';
import 'package:codeorbit/features/legal/presentation/consent_management_screen.dart';
import 'package:codeorbit/features/legal/presentation/legal_reacceptance_screen.dart';
import 'package:codeorbit/features/legal/presentation/privacy_policy_screen.dart';
import 'package:codeorbit/features/legal/presentation/terms_and_conditions_screen.dart';
import 'package:codeorbit/features/onboarding/presentation/onboarding_screen.dart';
import 'package:codeorbit/features/rewards/presentation/collection_screen.dart';
import 'package:codeorbit/features/settings/presentation/diagnostics_screen.dart';
import 'package:codeorbit/features/settings/presentation/recently_deleted_screen.dart';
import 'package:codeorbit/features/settings/presentation/reminders_screen.dart';
import 'package:codeorbit/features/settings/presentation/settings_screen.dart';
import 'package:codeorbit/features/splash/presentation/splash_screen.dart';
import 'package:codeorbit/features/study_workspace/presentation/study_workspace_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'shell');

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      name: 'onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/legal/accept',
      name: 'legal-accept',
      builder: (context, state) => const LegalReacceptanceScreen(),
    ),
    GoRoute(
      path: '/legal/terms',
      name: 'legal-terms',
      builder: (context, state) => const TermsAndConditionsScreen(),
    ),
    GoRoute(
      path: '/legal/privacy',
      name: 'legal-privacy',
      builder: (context, state) => const PrivacyPolicyScreen(),
    ),
    GoRoute(
      path: '/legal/consent',
      name: 'legal-consent',
      builder: (context, state) => const ConsentManagementScreen(),
    ),
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return ScaffoldWithNavBar(child: child);
      },
      routes: [
        GoRoute(
          path: '/dashboard',
          name: 'dashboard',
          pageBuilder: (context, state) => _buildTabTransitionPage(
            context,
            state,
            const DashboardScreen(),
          ),
        ),
        GoRoute(
          path: '/history',
          name: 'history',
          pageBuilder: (context, state) => _buildTabTransitionPage(
            context,
            state,
            const HistoryScreen(),
          ),
        ),
        GoRoute(
          path: '/collection',
          name: 'collection',
          pageBuilder: (context, state) => _buildTabTransitionPage(
            context,
            state,
            const CollectionScreen(),
          ),
        ),
        GoRoute(
          path: '/insights',
          name: 'insights',
          pageBuilder: (context, state) => _buildTabTransitionPage(
            context,
            state,
            const InsightsScreen(),
          ),
        ),
        GoRoute(
          path: '/settings',
          name: 'settings',
          pageBuilder: (context, state) => _buildTabTransitionPage(
            context,
            state,
            const SettingsScreen(),
          ),
        ),
      ],
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/settings/reminders',
      name: 'reminders',
      builder: (context, state) => const RemindersScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/settings/recently-deleted',
      name: 'recently-deleted',
      builder: (context, state) => const RecentlyDeletedScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/settings/diagnostics',
      name: 'diagnostics',
      builder: (context, state) => const DiagnosticsScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/settings/connected-accounts',
      name: 'connected-accounts',
      builder: (context, state) => const ConnectedAccountsScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/settings/github-repo',
      name: 'github-repo',
      builder: (context, state) => const GitHubRepoScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/study-workspace/:id',
      name: 'study-workspace',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return StudyWorkspaceScreen(activityId: id);
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/activity/add',
      name: 'add-activity',
      builder: (context, state) => const AddEditActivityScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/activity/solve-leetcode',
      name: 'solve-on-leetcode',
      builder: (context, state) => const SolveOnLeetCodeScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/activity/edit/:id',
      name: 'edit-activity',
      builder: (context, state) {
        final id = state.pathParameters['id'];
        return AddEditActivityScreen(activityId: id);
      },
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    backgroundColor: AppColors.darkBackground,
    body: SafeArea(
      child: ResponsiveContainer(
        child: Padding(
          padding: AppSpacing.pagePadding,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OrbitLogo(
                  size: 80,
                  onTap: () => context.go('/dashboard'),
                ),
                const SizedBox(height: AppSpacing.lg24),
                Text(
                  '404 - Lost in Space',
                  style: AppTypography.headingLarge.copyWith(
                    color: AppColors.darkTextPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm8),
                Text(
                  'The orbit you are trying to reach does not exist or has decayed.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.darkTextSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl32),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 220),
                  child: AppButton(
                    text: AppStrings.backToDashboard,
                    icon: Icons.rocket_launch_rounded,
                    onPressed: () => context.go('/dashboard'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  ),
);

class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({
    required this.child,
    super.key,
  });

  final Widget child;

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/dashboard')) return 0;
    if (location.startsWith('/history')) return 1;
    if (location.startsWith('/collection')) return 2;
    if (location.startsWith('/insights')) return 3;
    if (location.startsWith('/settings')) return 4;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/dashboard');
      case 1:
        context.go('/history');
      case 2:
        context.go('/collection');
      case 3:
        context.go('/insights');
      case 4:
        context.go('/settings');
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _calculateSelectedIndex(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.navBarBg,
          border: Border(
            top: BorderSide(color: Color(0xFF2A2D31)),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: _NavBarItem(
                    activeAsset: FigmaAssets.navDashboardActive,
                    inactiveAsset: FigmaAssets.navDashboardInactive,
                    label: l10n?.navDashboard ?? AppStrings.navDashboard,
                    isSelected: currentIndex == 0,
                    onTap: () => _onItemTapped(0, context),
                  ),
                ),
                Expanded(
                  child: _NavBarItem(
                    activeAsset: FigmaAssets.navHistoryActive,
                    inactiveAsset: FigmaAssets.navHistoryInactive,
                    label: l10n?.navHistory ?? AppStrings.navHistory,
                    isSelected: currentIndex == 1,
                    onTap: () => _onItemTapped(1, context),
                  ),
                ),
                Expanded(
                  child: _NavBarItem(
                    activeAsset: FigmaAssets.navCollectionActive,
                    inactiveAsset: FigmaAssets.navCollectionInactive,
                    label: l10n?.navCollection ?? AppStrings.navCollection,
                    isSelected: currentIndex == 2,
                    onTap: () => _onItemTapped(2, context),
                  ),
                ),
                Expanded(
                  child: _NavBarItem(
                    activeAsset: FigmaAssets.navInsightsActive,
                    inactiveAsset: FigmaAssets.navInsightsInactive,
                    label: l10n?.navInsights ?? AppStrings.navInsights,
                    isSelected: currentIndex == 3,
                    onTap: () => _onItemTapped(3, context),
                  ),
                ),
                Expanded(
                  child: _NavBarItem(
                    activeAsset: FigmaAssets.navSettingsActive,
                    inactiveAsset: FigmaAssets.navSettingsInactive,
                    label: l10n?.navSettings ?? AppStrings.navSettings,
                    isSelected: currentIndex == 4,
                    onTap: () => _onItemTapped(4, context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Page<void> _buildTabTransitionPage(
  BuildContext context,
  GoRouterState state,
  Widget child,
) {
  final reduceMotion = MotionPolicy.resolve(context).reduced;
  final bgColor = Theme.of(context).brightness == Brightness.dark
      ? AppColors.darkBackground
      : AppColors.lightBackground;
  if (reduceMotion) {
    return NoTransitionPage<void>(key: state.pageKey, child: child);
  }
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: AppMotion.navDissolve,
    reverseTransitionDuration: Duration.zero,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: AppMotion.figmaEaseOut,
        ),
        child: ColoredBox(
          color: bgColor,
          child: child,
        ),
      );
    },
  );
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.activeAsset,
    required this.inactiveAsset,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String activeAsset;
  final String inactiveAsset;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MotionPolicy.resolve(context).reduced;
    return Semantics(
      selected: isSelected,
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.mdBorder,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                curve: AppMotion.figmaEaseOut,
                padding:
                    const EdgeInsets.symmetric(horizontal: 13, vertical: 4),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.navPillBg : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SvgPicture.asset(
                  isSelected ? activeAsset : inactiveAsset,
                  width: 20,
                  height: 20,
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: const ['NotoSansTamil'],
                    fontSize: 10,
                    height: 14 / 10,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.darkTextTertiary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
