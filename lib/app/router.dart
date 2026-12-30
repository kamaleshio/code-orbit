import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:codeorbit/core/widgets/app_logo.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:codeorbit/features/activity/presentation/add_edit_activity_screen.dart';
import 'package:codeorbit/features/dashboard/presentation/dashboard_screen.dart';
import 'package:codeorbit/features/history/presentation/history_screen.dart';
import 'package:codeorbit/features/insights/presentation/insights_screen.dart';
import 'package:codeorbit/features/integrations/presentation/connected_accounts_screen.dart';
import 'package:codeorbit/features/integrations/presentation/github_repo_screen.dart';
import 'package:codeorbit/features/integrations/presentation/platform_detail_screen.dart';
import 'package:codeorbit/features/integrations/presentation/solve_on_leetcode_screen.dart';
import 'package:codeorbit/features/legal/presentation/consent_management_screen.dart';
import 'package:codeorbit/features/legal/presentation/legal_reacceptance_screen.dart';
import 'package:codeorbit/features/legal/presentation/privacy_policy_screen.dart';
import 'package:codeorbit/features/legal/presentation/terms_and_conditions_screen.dart';
import 'package:codeorbit/features/onboarding/presentation/onboarding_screen.dart';
import 'package:codeorbit/features/rewards/presentation/collection_screen.dart';
import 'package:codeorbit/features/settings/presentation/diagnostics_screen.dart';
import 'package:codeorbit/features/settings/presentation/edit_profile_screen.dart';
import 'package:codeorbit/features/settings/presentation/recently_deleted_screen.dart';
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
        return ScaffoldWithNavBar(
          selectedIndex: _tabIndexForPath(state.uri.path),
          onNavigateTab: (index) => context.go(_shellTabPaths[index]),
          child: child,
        );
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
      path: '/settings/platform/:platform',
      name: 'platform-detail',
      builder: (context, state) => PlatformDetailScreen(
        platform: state.pathParameters['platform'] ?? 'leetcode',
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/settings/github-repo',
      name: 'github-repo',
      builder: (context, state) => const GitHubRepoScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/settings/profile',
      name: 'edit-profile',
      builder: (context, state) => const EditProfileScreen(),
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
                AppLogo(
                  size: 72,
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

const List<String> _shellTabPaths = <String>[
  '/dashboard',
  '/history',
  '/collection',
  '/insights',
  '/settings',
];

int _tabIndexForPath(String path) {
  if (path.startsWith('/dashboard')) return 0;
  if (path.startsWith('/history')) return 1;
  if (path.startsWith('/collection')) return 2;
  if (path.startsWith('/insights')) return 3;
  if (path.startsWith('/settings')) return 4;
  return 0;
}

class ScaffoldWithNavBar extends StatefulWidget {
  const ScaffoldWithNavBar({
    this.child = const SizedBox.shrink(),
    this.pages,
    this.selectedIndex,
    this.initialIndex = 0,
    this.onNavigateTab,
    super.key,
  });

  final Widget child;
  final List<Widget>? pages;
  final int? selectedIndex;
  final int initialIndex;
  final ValueChanged<int>? onNavigateTab;

  @override
  State<ScaffoldWithNavBar> createState() => _ScaffoldWithNavBarState();
}

class _ScaffoldWithNavBarState extends State<ScaffoldWithNavBar> {
  late int _currentIndex;
  late final PageController _pageController;
  int? _programmaticTarget;

  int get _pageCount => widget.pages?.length ?? 5;

  @override
  void initState() {
    super.initState();
    _currentIndex =
        (widget.selectedIndex ?? widget.initialIndex).clamp(0, _pageCount - 1);
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void didUpdateWidget(covariant ScaffoldWithNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incoming = widget.selectedIndex;
    if (incoming == null || incoming == _currentIndex) return;
    final clamped = incoming.clamp(0, _pageCount - 1);
    _currentIndex = clamped;
    final currentPageRound = _pageController.hasClients
        ? (_pageController.page?.round() ?? _currentIndex)
        : _currentIndex;
    if (currentPageRound != clamped && _programmaticTarget != clamped) {
      _animateOrJumpToPage(clamped);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _animateOrJumpToPage(int index) {
    if (!_pageController.hasClients) return;
    final reduced = MotionPolicy.resolve(context).reduced;
    if (reduced) {
      _programmaticTarget = index;
      _pageController.jumpToPage(index);
      _programmaticTarget = null;
      return;
    }
    _programmaticTarget = index;
    _pageController
        .animateToPage(
      index,
      duration: AppMotion.navDissolve,
      curve: AppMotion.figmaEaseOut,
    )
        .whenComplete(() {
      if (mounted && _programmaticTarget == index) {
        _programmaticTarget = null;
      }
    });
  }

  void _onItemTapped(int index) {
    final target = index.clamp(0, _pageCount - 1);
    if (target == _currentIndex) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = target);
    _animateOrJumpToPage(target);
    widget.onNavigateTab?.call(target);
  }

  void _onPageChanged(int index) {
    if (_programmaticTarget != null && index != _programmaticTarget) {
      return;
    }
    final changed = _currentIndex != index;
    if (changed) {
      HapticFeedback.selectionClick();
      setState(() => _currentIndex = index);
      widget.onNavigateTab?.call(index);
    }
    if (_programmaticTarget == index) {
      _programmaticTarget = null;
    }
  }

  List<Widget> _buildPages() {
    final customPages = widget.pages;
    if (customPages != null && customPages.isNotEmpty) {
      return customPages
          .map((page) => _KeepAliveTabPage(child: page))
          .toList(growable: false);
    }
    return const <Widget>[
      _KeepAliveTabPage(child: DashboardScreen()),
      _KeepAliveTabPage(child: HistoryScreen()),
      _KeepAliveTabPage(child: CollectionScreen()),
      _KeepAliveTabPage(child: InsightsScreen()),
      _KeepAliveTabPage(child: SettingsScreen()),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reduceMotion = MotionPolicy.resolve(context).reduced;
    final pages = _buildPages();

    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentIndex != 0) {
          _onItemTapped(0);
        }
      },
      child: Scaffold(
        body: PageView.builder(
          controller: _pageController,
          physics: const PageScrollPhysics(parent: ClampingScrollPhysics()),
          itemCount: pages.length,
          onPageChanged: _onPageChanged,
          itemBuilder: (context, index) => pages[index],
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: AppColors.navBarBg,
            border: Border(
              top: BorderSide(color: Color(0xFF2A2D31)),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedAlign(
                  alignment: Alignment(
                    _pageCount <= 1
                        ? 0
                        : -1.0 + (2.0 * _currentIndex / (_pageCount - 1)),
                    0,
                  ),
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  curve: AppMotion.figmaEaseOut,
                  child: FractionallySizedBox(
                    widthFactor: 1 / _pageCount,
                    child: Center(
                      child: Container(
                        width: 28,
                        height: 2.5,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: AppRadii.fullBorder,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: _NavBarItem(
                          activeAsset: FigmaAssets.navDashboardActive,
                          inactiveAsset: FigmaAssets.navDashboardInactive,
                          label: l10n?.navDashboard ?? AppStrings.navDashboard,
                          isSelected: _currentIndex == 0,
                          onTap: () => _onItemTapped(0),
                        ),
                      ),
                      Expanded(
                        child: _NavBarItem(
                          activeAsset: FigmaAssets.navHistoryActive,
                          inactiveAsset: FigmaAssets.navHistoryInactive,
                          label: l10n?.navHistory ?? AppStrings.navHistory,
                          isSelected: _currentIndex == 1,
                          onTap: () => _onItemTapped(1),
                        ),
                      ),
                      Expanded(
                        child: _NavBarItem(
                          activeAsset: FigmaAssets.navCollectionActive,
                          inactiveAsset: FigmaAssets.navCollectionInactive,
                          label:
                              l10n?.navCollection ?? AppStrings.navCollection,
                          isSelected: _currentIndex == 2,
                          onTap: () => _onItemTapped(2),
                        ),
                      ),
                      Expanded(
                        child: _NavBarItem(
                          activeAsset: FigmaAssets.navInsightsActive,
                          inactiveAsset: FigmaAssets.navInsightsInactive,
                          label: l10n?.navInsights ?? AppStrings.navInsights,
                          isSelected: _currentIndex == 3,
                          onTap: () => _onItemTapped(3),
                        ),
                      ),
                      Expanded(
                        child: _NavBarItem(
                          activeAsset: FigmaAssets.navSettingsActive,
                          inactiveAsset: FigmaAssets.navSettingsInactive,
                          label: l10n?.navSettings ?? AppStrings.navSettings,
                          isSelected: _currentIndex == 4,
                          onTap: () => _onItemTapped(4),
                        ),
                      ),
                    ],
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

class _KeepAliveTabPage extends StatefulWidget {
  const _KeepAliveTabPage({required this.child});

  final Widget child;

  @override
  State<_KeepAliveTabPage> createState() => _KeepAliveTabPageState();
}

class _KeepAliveTabPageState extends State<_KeepAliveTabPage>
    with AutomaticKeepAliveClientMixin<_KeepAliveTabPage> {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

Page<void> _buildTabTransitionPage(
  BuildContext context,
  GoRouterState state,
  Widget child,
) {
  // Top-level transitions and page caching are handled by ScaffoldWithNavBar's
  // PageView so route changes remain synchronized without double fades or rebuilds.
  return NoTransitionPage<void>(key: state.pageKey, child: child);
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
                child: AnimatedScale(
                  scale: isSelected && !reduceMotion ? 1.06 : 1.0,
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  curve: AppMotion.figmaEaseOut,
                  child: SvgPicture.asset(
                    isSelected ? activeAsset : inactiveAsset,
                    width: 20,
                    height: 20,
                  ),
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
