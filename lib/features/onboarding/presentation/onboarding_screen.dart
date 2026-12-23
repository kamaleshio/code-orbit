import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:codeorbit/core/constants/figma_assets.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_motion.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/async_timeout.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/orbit_logo.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/features/integrations/data/codeforces/codeforces_client.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_error_mapper.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_public_client.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/integrations/presentation/leetcode_login_webview.dart';
import 'package:codeorbit/features/legal/domain/legal_documents.dart';
import 'package:codeorbit/features/legal/services/consent_service.dart';
import 'package:codeorbit/features/reminders/data/reminder_preferences_repository.dart';
import 'package:codeorbit/features/reminders/data/reminder_scheduler.dart';
import 'package:codeorbit/features/reminders/data/reminder_service.dart';
import 'package:codeorbit/features/settings/presentation/controllers/settings_controller.dart';
import 'package:codeorbit/main.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _currentStep = 0;
  int? _leetCodeImportedCount;
  static const int _totalSteps = 5;

  // Profile & Reminder state
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  int _weeklyGoal = 5;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);
  bool _enableOnboardingReminder = false;
  bool _notificationGranted = false;
  bool _notificationDeniedExplicitly = false;

  // Step 5 mandatory legal consent (NEVER preselected)
  bool _acceptedTermsAndPrivacy = false;

  // Step B controllers
  final _leetCodeController = TextEditingController();
  bool _verifyingLeetCode = false;
  bool _connectingLeetCode = false;
  bool _finishingOnboarding = false;
  PlatformUserStats? _leetCodePreview;
  String? _leetCodeError;
  bool _leetCodeConnected = false;
  String? _verifiedLeetCodeUsername;
  String? _connectedLeetCodeUsername;

  final _codeforcesController = TextEditingController();
  bool _verifyingCodeforces = false;
  bool _connectingCodeforces = false;
  PlatformUserStats? _codeforcesPreview;
  String? _codeforcesError;
  bool _codeforcesConnected = false;
  String? _verifiedCodeforcesHandle;
  String? _connectedCodeforcesHandle;

  final _leetCodeClient = LeetCodePublicClient();
  final _codeforcesClient = CodeforcesClient();

  // Step C controller removed (local-first honesty; GitHub auth uses Device Flow).

  @override
  void initState() {
    super.initState();
    final profile = ref.read(userProfileProvider);
    _currentStep = profile.onboardingStep.clamp(0, _totalSteps - 1);

    _nameController.text = profile.displayName;
    _weeklyGoal = profile.weeklyGoal;
    _reminderTime = TimeOfDay(
      hour: profile.reminderHour,
      minute: profile.reminderMinute,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _leetCodeController.dispose();
    _codeforcesController.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    if (step < 0 || step >= _totalSteps) return;
    setState(() => _currentStep = step);
    ref.read(userProfileProvider.notifier).saveOnboardingStep(step);
  }

  Future<void> _finishOnboarding() async {
    if (_finishingOnboarding) return;
    if (!_acceptedTermsAndPrivacy) {
      AppSnackbar.showError(
        context,
        'Please review and accept the Terms & Conditions and Privacy Policy before continuing.',
      );
      return;
    }

    setState(() => _finishingOnboarding = true);
    try {
      final profileNotifier = ref.read(userProfileProvider.notifier);
      final cleanName = _nameController.text.trim();
      if (cleanName.isNotEmpty) {
        await profileNotifier.updateDisplayName(cleanName);
      }
      await profileNotifier.updateWeeklyGoal(_weeklyGoal);
      await ref.read(weeklyGoalProvider.notifier).setGoal(_weeklyGoal);
      await profileNotifier.updateReminderTime(
        _reminderTime.hour,
        _reminderTime.minute,
      );

      // Critical legal requirement: record acceptance transactionally BEFORE
      // marking onboarding completed or navigating to dashboard.
      await ref.read(consentServiceProvider).acceptMandatoryPolicies(
            userLabel: cleanName.isNotEmpty ? cleanName : null,
            acceptanceMethod: 'onboarding_explicit_checkbox',
          );

      if (_enableOnboardingReminder && _notificationGranted) {
        try {
          await ref.read(reminderServiceProvider).saveReminder(
            title: 'Daily coding practice',
            reminderType: 'daily_practice',
            customMessage:
                'Time to keep your streak in orbit! Solve one problem today.',
            isEnabled: true,
            hour: _reminderTime.hour,
            minute: _reminderTime.minute,
            weekdays: const [1, 2, 3, 4, 5, 6, 7],
          );
          await ref.read(reminderSchedulerProvider).updateAndReschedule(
                ReminderPreferencesModel(
                  dailyFocusEnabled: true,
                  dailyFocusHour: _reminderTime.hour,
                  dailyFocusMinute: _reminderTime.minute,
                ),
              );
        } catch (_) {}
      }

      await profileNotifier.completeOnboarding();

      if (mounted) {
        context.go('/dashboard');
      }
    } catch (_) {
      if (mounted) {
        AppSnackbar.showError(
          context,
          'Could not save your legal consent record. Please retry before entering CodeOrbit.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _finishingOnboarding = false);
      }
    }
  }

  // --- Reminder Setup Actions (Contextual Permission Flow) ---
  Future<void> _configureReminderWithRationale() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: AppColors.black,
              surface: AppColors.darkSurface,
              onSurface: AppColors.darkTextPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null || !mounted) return;
    setState(() => _reminderTime = picked);

    final alreadyEnabled =
        await ref.read(notificationServiceProvider).areNotificationsEnabled();
    if (alreadyEnabled) {
      setState(() {
        _notificationGranted = true;
        _enableOnboardingReminder = true;
        _notificationDeniedExplicitly = false;
      });
      if (mounted) {
        AppSnackbar.showSuccess(
          context,
          'Reminder planned for ${_formatTime(picked.hour, picked.minute)}.',
        );
      }
      return;
    }

    if (!mounted) return;
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: const Text('Why CodeOrbit Asks for Notifications'),
        content: const Text(
          '• Why needed: Android requires permission to deliver local study reminders.\n'
          '• What uses it: Only your scheduled coding practice reminders.\n'
          '• Optional: You can continue using all CodeOrbit features without allowing notifications.\n'
          '• Change anytime: Manage permissions in Settings -> Practice Reminders or Android Settings.',
        ),
        actions: [
          AppButton(
            text: 'Continue Without',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            foregroundColor: AppColors.darkTextSecondary,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          AppButton(
            text: 'Allow Notifications',
            isFullWidth: false,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (proceed != true || !mounted) {
      setState(() => _enableOnboardingReminder = false);
      return;
    }

    final granted =
        await ref.read(notificationServiceProvider).requestPermission();
    if (!mounted) return;
    setState(() {
      _notificationGranted = granted;
      _enableOnboardingReminder = granted;
      _notificationDeniedExplicitly = !granted;
    });
    if (granted) {
      AppSnackbar.showSuccess(
        context,
        'Daily reminder set for ${_formatTime(picked.hour, picked.minute)}.',
      );
    } else {
      AppSnackbar.showInfo(
        context,
        'Notifications remain off. You can enable them anytime in Settings.',
      );
    }
  }

  String _formatTime(int hour, int minute) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final displayMin = minute.toString().padLeft(2, '0');
    return '$displayHour:$displayMin $period';
  }

  void _submitProfileStep() {
    if (_formKey.currentState?.validate() ?? false) {
      _goToStep(2);
    }
  }

  // --- Step B Actions ---
  void _onLeetCodeTextChanged(String val) {
    final trimmed = val.trim();
    final editedAwayFromVerified = _verifiedLeetCodeUsername != null &&
        trimmed.toLowerCase() != _verifiedLeetCodeUsername!.toLowerCase();
    final editedAwayFromConnected = _connectedLeetCodeUsername != null &&
        trimmed.toLowerCase() != _connectedLeetCodeUsername!.toLowerCase();

    setState(() {
      if (editedAwayFromVerified || editedAwayFromConnected) {
        _leetCodePreview = null;
        _leetCodeConnected = false;
        _leetCodeImportedCount = null;
        _verifiedLeetCodeUsername = null;
        _connectedLeetCodeUsername = null;
      }
      _leetCodeError = null;
    });
  }

  void _onCodeforcesTextChanged(String val) {
    final trimmed = val.trim();
    final editedAwayFromVerified = _verifiedCodeforcesHandle != null &&
        trimmed.toLowerCase() != _verifiedCodeforcesHandle!.toLowerCase();
    final editedAwayFromConnected = _connectedCodeforcesHandle != null &&
        trimmed.toLowerCase() != _connectedCodeforcesHandle!.toLowerCase();

    setState(() {
      if (editedAwayFromVerified || editedAwayFromConnected) {
        _codeforcesPreview = null;
        _codeforcesConnected = false;
        _verifiedCodeforcesHandle = null;
        _connectedCodeforcesHandle = null;
      }
      _codeforcesError = null;
    });
  }

  Future<void> _verifyLeetCode() async {
    if (_verifyingLeetCode || _connectingLeetCode) return;
    final username = _leetCodeController.text.trim();
    if (username.isEmpty) {
      setState(() => _leetCodeError = 'Please enter a LeetCode username.');
      return;
    }

    setState(() {
      _verifyingLeetCode = true;
      _leetCodeError = null;
      _leetCodePreview = null;
      _leetCodeConnected = false;
      _connectedLeetCodeUsername = null;
    });

    try {
      final stats = await _leetCodeClient
          .fetchUserStats(username)
          .timeout(AsyncTimeout.networkTimeout);
      if (mounted) {
        setState(() {
          _leetCodePreview = stats;
          _verifiedLeetCodeUsername = username;
          _verifyingLeetCode = false;
        });
      }
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _leetCodeError =
              'Request timed out after 15 seconds. Please try again.';
          _verifyingLeetCode = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _leetCodeError = LeetCodeErrorMapper.toFriendlyMessage(e);
          _verifyingLeetCode = false;
        });
      }
    }
  }

  Future<void> _connectLeetCode() async {
    if (_connectingLeetCode || _verifyingLeetCode) return;
    final username = _leetCodeController.text.trim();
    if (username.isEmpty) return;

    setState(() {
      _connectingLeetCode = true;
      _leetCodeError = null;
    });

    try {
      final engine = ref.read(syncEngineProvider);
      final res = await engine
          .connectAndInitialImport(
            platform: 'leetcode',
            username: username,
            mode: 'public',
          )
          .timeout(const Duration(seconds: 45));

      int resolvedImported = res.importedCount;
      try {
        final db = ref.read(databaseProvider);
        final acct =
            await db.connectedAccountDao.getAccountByPlatform('leetcode');
        if (acct != null) {
          resolvedImported = math.max(res.importedCount, acct.importedCount);
        }
      } catch (_) {}

      if (!mounted) return;
      if (res.success) {
        setState(() {
          _connectingLeetCode = false;
          _leetCodeConnected = true;
          _connectedLeetCodeUsername = username;
          _leetCodeImportedCount = resolvedImported;
        });
        AppSnackbar.showSuccess(
          context,
          'Connected as @$username ($resolvedImported solves imported).',
        );
      } else {
        setState(() {
          _connectingLeetCode = false;
          _leetCodeError = res.error ?? 'Connection failed. Please try again.';
        });
      }
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _connectingLeetCode = false;
          _leetCodeError =
              'Request timed out after 15 seconds. Please try again.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _connectingLeetCode = false;
          _leetCodeError = LeetCodeErrorMapper.toFriendlyMessage(e);
        });
      }
    }
  }

  Future<void> _verifyCodeforces() async {
    if (_verifyingCodeforces || _connectingCodeforces) return;
    final handle = _codeforcesController.text.trim();
    if (handle.isEmpty) {
      setState(() => _codeforcesError = 'Please enter a Codeforces handle.');
      return;
    }

    setState(() {
      _verifyingCodeforces = true;
      _codeforcesError = null;
      _codeforcesPreview = null;
      _codeforcesConnected = false;
      _connectedCodeforcesHandle = null;
    });

    try {
      final stats = await _codeforcesClient
          .fetchUserStats(handle)
          .timeout(AsyncTimeout.networkTimeout);
      if (mounted) {
        setState(() {
          _codeforcesPreview = stats;
          _verifiedCodeforcesHandle = handle;
          _verifyingCodeforces = false;
        });
      }
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _codeforcesError =
              'Request timed out after 15 seconds. Please try again.';
          _verifyingCodeforces = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _codeforcesError = 'Handle not found or platform unreachable.';
          _verifyingCodeforces = false;
        });
      }
    }
  }

  Future<void> _connectCodeforces() async {
    if (_connectingCodeforces || _verifyingCodeforces) return;
    final handle = _codeforcesController.text.trim();
    if (handle.isEmpty) return;

    setState(() {
      _connectingCodeforces = true;
      _codeforcesError = null;
    });

    try {
      final engine = ref.read(syncEngineProvider);
      final res = await engine
          .connectAndInitialImport(
            platform: 'codeforces',
            username: handle,
            mode: 'public',
          )
          .timeout(const Duration(seconds: 45));

      if (!mounted) return;
      if (res.success) {
        setState(() {
          _connectingCodeforces = false;
          _codeforcesConnected = true;
          _connectedCodeforcesHandle = handle;
        });
        AppSnackbar.showSuccess(context, 'Connected as @$handle.');
      } else {
        setState(() {
          _connectingCodeforces = false;
          _codeforcesError =
              res.error ?? 'Connection failed. Please try again.';
        });
      }
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _connectingCodeforces = false;
          _codeforcesError =
              'Request timed out after 15 seconds. Please try again.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _connectingCodeforces = false;
          _codeforcesError = 'Could not connect to Codeforces right now.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: ResponsiveContainer(
          child: Column(
            children: [
              // Figma Onboarding Header: ‹ Back + 3-bar progress + STEP X OF 3 + Skip
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: 72,
                      height: 48,
                      child: _currentStep > 0
                          ? AppButton(
                              text: '‹ Back',
                              variant: AppButtonVariant.text,
                              isFullWidth: false,
                              foregroundColor: AppColors.darkTextSecondary,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              textStyle: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: ['NotoSansTamil'],
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              onPressed: () => _goToStep(_currentStep - 1),
                            )
                          : null,
                    ),

                    // Segmented 5-bar progress + STEP X OF 5
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(_totalSteps, (index) {
                            final isActive = index <= _currentStep;
                            return AnimatedContainer(
                              duration: reduceMotion
                                  ? Duration.zero
                                  : AppMotion.onboardingDissolve,
                              margin: EdgeInsets.only(
                                right: index < _totalSteps - 1 ? 3 : 0,
                              ),
                              width: 22,
                              height: 3,
                              decoration: BoxDecoration(
                                color: isActive
                                    ? AppColors.primary
                                    : const Color(0xFF303640),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'STEP ${_currentStep + 1} OF $_totalSteps',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: ['NotoSansTamil'],
                            fontSize: 9,
                            height: 12 / 9,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF87919F),
                          ),
                        ),
                      ],
                    ),

                    // Skip optional steps -> lands on Step 5 Legal Acceptance (never bypasses Terms!)
                    SizedBox(
                      width: 72,
                      height: 48,
                      child: _currentStep < _totalSteps - 1
                          ? AppButton(
                              text: 'Skip',
                              variant: AppButtonVariant.text,
                              isFullWidth: false,
                              foregroundColor: AppColors.darkTextSecondary,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              textStyle: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: ['NotoSansTamil'],
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              onPressed: () => _goToStep(_totalSteps - 1),
                            )
                          : null,
                    ),
                  ],
                ),
              ),

              // Dissolve page switcher (220ms easeInOut per Figma prototype)
              Expanded(
                child: AnimatedSwitcher(
                  duration: reduceMotion
                      ? Duration.zero
                      : AppMotion.onboardingDissolve,
                  switchInCurve: AppMotion.figmaEaseInOut,
                  switchOutCurve: AppMotion.figmaEaseInOut,
                  layoutBuilder: (currentChild, previousChildren) => Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      ...previousChildren,
                      if (currentChild != null) currentChild,
                    ],
                  ),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: ColoredBox(
                      color: AppColors.darkBackground,
                      child: child,
                    ),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey(_currentStep),
                    child: switch (_currentStep) {
                      0 => _buildStep0Welcome(),
                      1 => _buildStep1ProfileSetup(),
                      2 => _buildStepBAccounts(),
                      3 => _buildStep3Reminders(),
                      _ => _buildStep4LegalAcceptance(),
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

  // ==========================================
  // STEP 1: WELCOME SCREEN
  // ==========================================
  Widget _buildStep0Welcome() {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 36),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const OrbitLogo(size: 46),
                const SizedBox(height: 14),
                const Text(
                  'Welcome to Code Orbit',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: ['NotoSansTamil'],
                    fontSize: 26,
                    height: 34 / 26,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF5F6F8),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your local-first workspace for tracking solved coding problems, saving study notes and SVG sketches, and keeping daily consistency in orbit.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: ['NotoSansTamil'],
                    fontSize: 13.5,
                    height: 19 / 13.5,
                    color: Color(0xFFAAB2BF),
                  ),
                ),
                const SizedBox(height: 16),
                _buildWelcomeFeatureCard(
                  icon: Icons.track_changes_rounded,
                  title: 'Canonical Practice Tracking',
                  description:
                      'Tracks unique solved problems separately from repeated practice attempts, manual notes, and code snippets.',
                ),
                const SizedBox(height: 10),
                _buildWelcomeFeatureCard(
                  icon: Icons.lock_outline_rounded,
                  title: 'Private by Architecture',
                  description:
                      'Zero ads and zero remote CodeOrbit servers. Platform tokens and session cookies stay exclusively in Android Keystore.',
                ),
                const SizedBox(height: 10),
                _buildWelcomeFeatureCard(
                  icon: Icons.sync_alt_rounded,
                  title: 'Optional Integrations',
                  description:
                      'Log offline anytime, or connect LeetCode, Codeforces, and GitHub only when you choose.',
                ),
                const Spacer(),
                const SizedBox(height: 16),
                AppButton(
                  text: 'Get Started',
                  icon: Icons.arrow_forward_rounded,
                  borderRadius: BorderRadius.circular(14),
                  backgroundColor: AppColors.primary,
                  foregroundColor: const Color(0xFF191404),
                  onPressed: () => _goToStep(1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeFeatureCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFF303640)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Color(0xFFF5F6F8),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    height: 17 / 12,
                    color: Color(0xFFAAB2BF),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // STEP 2: PROFILE SETUP
  // ==========================================
  Widget _buildStep1ProfileSetup() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Set up your profile',
              style: TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: ['NotoSansTamil'],
                fontSize: 28,
                height: 38 / 28,
                fontWeight: FontWeight.w700,
                color: Color(0xFFF5F6F8),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Only your display name and weekly goal are requested here. You can edit them anytime in Settings.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: ['NotoSansTamil'],
                fontSize: 13,
                height: 18 / 13,
                fontWeight: FontWeight.w400,
                color: Color(0xFFAAB2BF),
              ),
            ),
            const SizedBox(height: 24),

            // Display Name
            const Text(
              'Your name or handle',
              style: TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: ['NotoSansTamil'],
                fontSize: 14,
                height: 19 / 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFFF5F6F8),
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _nameController,
              maxLength: 30,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: ['NotoSansTamil'],
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Color(0xFFF5F6F8),
              ),
              decoration: InputDecoration(
                hintText: 'e.g. Alex',
                hintStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  color: Color(0xFF87919F),
                ),
                filled: true,
                fillColor: AppColors.darkSurfaceHigh,
                counterText: '',
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF303640)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.error),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.error),
                ),
              ),
              validator: UserProfile.validateDisplayName,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Shown in your greetings and profile.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: ['NotoSansTamil'],
                      fontSize: 11,
                      height: 15 / 11,
                      color: Color(0xFF87919F),
                    ),
                  ),
                ),
                Text(
                  '${_nameController.text.length}/30',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    height: 15 / 11,
                    color: Color(0xFF87919F),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Weekly Practice Goal Stepper (1 to 14, default 3)
            const Text(
              'Weekly practice target',
              style: TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: ['NotoSansTamil'],
                fontSize: 14,
                height: 19 / 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFFF5F6F8),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Choose how many solves complete your weekly orbit.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: ['NotoSansTamil'],
                fontSize: 12,
                height: 16 / 12,
                color: Color(0xFFAAB2BF),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              constraints: const BoxConstraints(minHeight: 62),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.darkSurface,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: const Color(0xFF303640)),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _weeklyGoal > 1
                          ? () {
                              setState(() => _weeklyGoal--);
                            }
                          : null,
                      child: Center(
                        child: Text(
                          '−',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: _weeklyGoal > 1
                                ? AppColors.primary
                                : AppColors.darkTextTertiary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$_weeklyGoal',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 24,
                            height: 30 / 24,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        Text(
                          _weeklyGoal == 1
                              ? 'problem / week'
                              : 'problems / week',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: ['NotoSansTamil'],
                            fontSize: 11,
                            height: 15 / 11,
                            color: Color(0xFFAAB2BF),
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _weeklyGoal < 14
                          ? () {
                              setState(() => _weeklyGoal++);
                            }
                          : null,
                      child: Center(
                        child: Text(
                          '+',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 21,
                            fontWeight: FontWeight.w600,
                            color: _weeklyGoal < 14
                                ? AppColors.primary
                                : AppColors.darkTextTertiary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            AppButton(
              text: 'Continue to Platforms',
              borderRadius: BorderRadius.circular(14),
              backgroundColor: AppColors.primary,
              foregroundColor: const Color(0xFF191404),
              textStyle: const TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: ['NotoSansTamil'],
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              onPressed: _submitProfileStep,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // STEP B: CONNECT ACCOUNTS (Figma 46:2692 & 46:2733)
  // ==========================================
  Widget _buildStatusBadge({
    required bool isBusy,
    required bool isConnected,
    AppLocalizations? l10n,
  }) {
    final String label;
    final Color bgColor;
    final Color fgColor;

    if (isBusy) {
      label = l10n?.statusVerifying ?? 'Verifying';
      bgColor = const Color(0xFF332A17);
      fgColor = AppColors.primary;
    } else if (isConnected) {
      label = l10n?.statusConnected ?? 'Connected';
      bgColor = const Color(0xFF20372D);
      fgColor = const Color(0xFF69E1AE);
    } else {
      label = l10n?.statusNotConnected ?? 'Not connected';
      bgColor = AppColors.darkSurfaceHigh;
      fgColor = AppColors.darkTextTertiary;
    }

    return Container(
      height: 27,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Inter',
          fontFamilyFallback: const ['NotoSansTamil'],
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fgColor,
        ),
      ),
    );
  }

  Widget _buildStepBAccounts() {
    final l10n = AppLocalizations.of(context);
    final lcTrimmed = _leetCodeController.text.trim();
    final lcMatchesVerified = _verifiedLeetCodeUsername != null &&
        lcTrimmed.toLowerCase() == _verifiedLeetCodeUsername!.toLowerCase();
    final lcMatchesConnected = _leetCodeConnected &&
        _connectedLeetCodeUsername != null &&
        lcTrimmed.toLowerCase() == _connectedLeetCodeUsername!.toLowerCase();
    final lcBusy = _verifyingLeetCode || _connectingLeetCode;

    final cfTrimmed = _codeforcesController.text.trim();
    final cfMatchesVerified = _verifiedCodeforcesHandle != null &&
        cfTrimmed.toLowerCase() == _verifiedCodeforcesHandle!.toLowerCase();
    final cfMatchesConnected = _codeforcesConnected &&
        _connectedCodeforcesHandle != null &&
        cfTrimmed.toLowerCase() == _connectedCodeforcesHandle!.toLowerCase();
    final cfBusy = _verifyingCodeforces || _connectingCodeforces;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Connect your practice',
            style: TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: ['NotoSansTamil'],
              fontSize: 28,
              height: 38 / 28,
              fontWeight: FontWeight.w700,
              color: Color(0xFFF5F6F8),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Optional. Read what each integration accesses before connecting:',
            style: TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: ['NotoSansTamil'],
              fontSize: 13,
              height: 18 / 13,
              color: Color(0xFFAAB2BF),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.darkSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF303640)),
            ),
            child: const Text(
              '• LeetCode / Codeforces: Read-only access to fetch solved stats & accepted submissions.\n'
              '• GitHub (OAuth Device Flow): Write-enabled only to the repository you choose (`public_repo` default, `repo` only if you toggle private access).',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11.5,
                height: 16 / 11.5,
                color: Color(0xFFAAB2BF),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // LeetCode Card with Live Preview
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.darkSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF303640)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SvgPicture.asset(
                      FigmaAssets.onboardingPlatformMarkerLeetCode,
                      width: 8,
                      height: 8,
                    ),
                    const SizedBox(width: 9),
                    const Expanded(
                      child: Text(
                        'LeetCode',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          height: 20 / 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFF5F6F8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildStatusBadge(
                      isBusy: lcBusy,
                      isConnected: lcMatchesConnected,
                      l10n: l10n,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _leetCodeController,
                        readOnly: lcBusy,
                        onChanged: _onLeetCodeTextChanged,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFF5F6F8),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Username (e.g. your_handle)',
                          hintStyle: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF87919F),
                          ),
                          filled: true,
                          fillColor: AppColors.darkSurfaceHigh,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 13, vertical: 13),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: _leetCodeController.text.isNotEmpty
                                  ? AppColors.primary
                                  : const Color(0xFF303640),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: AppColors.primary),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    AppButton(
                      text: lcMatchesVerified && _leetCodePreview != null
                          ? (l10n?.verifiedAction ?? 'Verified')
                          : (l10n?.verifyAction ?? 'Verify'),
                      variant: AppButtonVariant.outlined,
                      isFullWidth: false,
                      minWidth: 96,
                      isLoading: _verifyingLeetCode,
                      isSuccess: lcMatchesVerified && _leetCodePreview != null,
                      backgroundColor: AppColors.darkSurface,
                      borderColor: const Color(0xFF303640),
                      foregroundColor: AppColors.primary,
                      loadingSpinnerColor: AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      textStyle: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: ['NotoSansTamil'],
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      onPressed: lcBusy ? null : _verifyLeetCode,
                    ),
                  ],
                ),
                if (_leetCodeError != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _leetCodeError!,
                          style: AppTypography.bodySmall
                              .copyWith(color: AppColors.error),
                        ),
                      ),
                      AppButton(
                        text: l10n?.retryAction ?? 'Retry',
                        variant: AppButtonVariant.text,
                        isFullWidth: false,
                        foregroundColor: AppColors.primary,
                        onPressed: lcBusy
                            ? null
                            : (lcMatchesVerified && _leetCodePreview != null
                                ? _connectLeetCode
                                : _verifyLeetCode),
                      ),
                    ],
                  ),
                ],
                if (_leetCodePreview != null && lcMatchesVerified) ...[
                  const SizedBox(height: 11),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                    decoration: BoxDecoration(
                      color: AppColors.darkSurfaceHigh,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildStatPreviewCol(
                            'Total',
                            '${_leetCodePreview!.totalSolved}',
                            AppColors.primary,
                          ),
                        ),
                        Expanded(
                          child: _buildStatPreviewCol(
                            'Easy',
                            '${_leetCodePreview!.easySolved}',
                            const Color(0xFF69E1AE),
                          ),
                        ),
                        Expanded(
                          child: _buildStatPreviewCol(
                            'Medium',
                            '${_leetCodePreview!.mediumSolved}',
                            const Color(0xFFFFAA4D),
                          ),
                        ),
                        Expanded(
                          child: _buildStatPreviewCol(
                            'Hard',
                            '${_leetCodePreview!.hardSolved}',
                            const Color(0xFFFF7988),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (lcMatchesConnected) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF20342D),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 16,
                            color: Color(0xFF7FE5BA),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${l10n?.connectedAsUser(_leetCodePreview!.username) ?? 'Connected as @${_leetCodePreview!.username}'} · ${l10n?.solvesImportedCount(_leetCodeImportedCount ?? 0) ?? '${_leetCodeImportedCount ?? 0} solves imported'}',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: ['NotoSansTamil'],
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF7FE5BA),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 10),
                    AppButton(
                      text: 'Connect @${_leetCodePreview!.username}',
                      isLoading: _connectingLeetCode,
                      onPressed: lcBusy ? null : _connectLeetCode,
                    ),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Codeforces Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.darkSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF303640)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SvgPicture.asset(
                      FigmaAssets.onboardingPlatformMarkerCodeChef,
                      width: 8,
                      height: 8,
                    ),
                    const SizedBox(width: 9),
                    const Expanded(
                      child: Text(
                        'Codeforces',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          height: 20 / 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFF5F6F8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildStatusBadge(
                      isBusy: cfBusy,
                      isConnected: cfMatchesConnected,
                      l10n: l10n,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _codeforcesController,
                        readOnly: cfBusy,
                        onChanged: _onCodeforcesTextChanged,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFF5F6F8),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Handle (e.g. tourist)',
                          hintStyle: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF87919F),
                          ),
                          filled: true,
                          fillColor: AppColors.darkSurfaceHigh,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 13, vertical: 13),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: _codeforcesController.text.isNotEmpty
                                  ? AppColors.primary
                                  : const Color(0xFF303640),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: AppColors.primary),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    AppButton(
                      text: cfMatchesVerified && _codeforcesPreview != null
                          ? (l10n?.verifiedAction ?? 'Verified')
                          : (l10n?.verifyAction ?? 'Verify'),
                      variant: AppButtonVariant.outlined,
                      isFullWidth: false,
                      minWidth: 96,
                      isLoading: _verifyingCodeforces,
                      isSuccess:
                          cfMatchesVerified && _codeforcesPreview != null,
                      backgroundColor: AppColors.darkSurface,
                      borderColor: const Color(0xFF303640),
                      foregroundColor: AppColors.primary,
                      loadingSpinnerColor: AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      textStyle: const TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: ['NotoSansTamil'],
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      onPressed: cfBusy ? null : _verifyCodeforces,
                    ),
                  ],
                ),
                if (_codeforcesError != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _codeforcesError!,
                          style: AppTypography.bodySmall
                              .copyWith(color: AppColors.error),
                        ),
                      ),
                      AppButton(
                        text: l10n?.retryAction ?? 'Retry',
                        variant: AppButtonVariant.text,
                        isFullWidth: false,
                        foregroundColor: AppColors.primary,
                        onPressed: cfBusy
                            ? null
                            : (cfMatchesVerified && _codeforcesPreview != null
                                ? _connectCodeforces
                                : _verifyCodeforces),
                      ),
                    ],
                  ),
                ],
                if (_codeforcesPreview != null && cfMatchesVerified) ...[
                  const SizedBox(height: 11),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.darkSurfaceHigh,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatPreviewCol('Handle',
                            _codeforcesPreview!.username, AppColors.codeforces),
                        _buildStatPreviewCol(
                            'Rating',
                            '${_codeforcesPreview!.rating ?? 'Unrated'}',
                            AppColors.primary),
                        _buildStatPreviewCol(
                            'Rank',
                            _codeforcesPreview!.rank ?? 'Practice',
                            AppColors.darkTextPrimary),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (cfMatchesConnected)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF20342D),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 16,
                            color: Color(0xFF7FE5BA),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n?.connectedAsUser(
                                      _codeforcesPreview!.username) ??
                                  'Connected as @${_codeforcesPreview!.username}',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: ['NotoSansTamil'],
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF7FE5BA),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    AppButton(
                      text: 'Connect @${_codeforcesPreview!.username}',
                      isLoading: _connectingCodeforces,
                      onPressed: cfBusy ? null : _connectCodeforces,
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Full LeetCode History Sign-In card
          AppTapSurface(
            onTap: () {
              Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => const LeetCodeLoginWebView(),
                ),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.darkSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF303640)),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sign in to LeetCode (Full History)',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: ['NotoSansTamil'],
                            fontSize: 14,
                            height: 19 / 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFF5F6F8),
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Import all accepted solves, source code, notes, and solve dates directly.',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: ['NotoSansTamil'],
                            fontSize: 12,
                            height: 16 / 12,
                            color: Color(0xFFAAB2BF),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    '›',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 22,
                      color: Color(0xFF87919F),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // GitHub OAuth Device Flow Setup Card
          Consumer(
            builder: (context, ref, _) {
              final ghUser = ref.watch(gitHubUserFutureProvider).valueOrNull;
              final repoSettings =
                  ref.watch(repoSettingsStreamProvider).valueOrNull;
              final isGhConnected = ghUser != null;
              return AppTapSurface(
                onTap: () => context.push('/settings/github-repo'),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.darkSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF303640)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'GitHub Portfolio Sync (Optional)',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      color: Color(0xFFF5F6F8),
                                    ),
                                  ),
                                ),
                                _buildStatusBadge(
                                  isBusy: false,
                                  isConnected: isGhConnected,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isGhConnected
                                  ? 'Signed in as @${ghUser.login}'
                                      '${(repoSettings != null && repoSettings.repoName.isNotEmpty) ? ' -> ${repoSettings.repoOwner}/${repoSettings.repoName}' : ''}'
                                  : 'Uses Device Flow (`public_repo` by default). Commits solutions only to a repository you choose.',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                height: 16 / 12,
                                color: Color(0xFFAAB2BF),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        '›',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 22,
                          color: Color(0xFF87919F),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 28),

          // Continue Button
          AppButton(
            text: 'Continue to Reminders',
            borderRadius: BorderRadius.circular(14),
            backgroundColor: AppColors.primary,
            foregroundColor: const Color(0xFF191404),
            textStyle: const TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: ['NotoSansTamil'],
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            onPressed: () => _goToStep(3),
          ),
          const SizedBox(height: 8),
          AppButton(
            text: 'Skip connections for now',
            variant: AppButtonVariant.text,
            foregroundColor: const Color(0xFFAAB2BF),
            onPressed: () => _goToStep(3),
          ),
        ],
      ),
    );
  }

  Widget _buildStatPreviewCol(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            height: 19 / 14,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: ['NotoSansTamil'],
            fontSize: 10,
            height: 14 / 10,
            color: Color(0xFFAAB2BF),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // STEP 4: PRACTICE REMINDERS (OPTIONAL)
  // ==========================================
  Widget _buildStep3Reminders() {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 40),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Practice reminders (Optional)',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: ['NotoSansTamil'],
                    fontSize: 28,
                    height: 38 / 28,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF5F6F8),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Only enable notifications if you want local coding study reminders. You can skip now or manage multiple custom schedules anytime in Settings.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: ['NotoSansTamil'],
                    fontSize: 13,
                    height: 18 / 13,
                    color: Color(0xFFAAB2BF),
                  ),
                ),
                const SizedBox(height: 20),
                InkWell(
                  onTap: _configureReminderWithRationale,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: AppColors.darkSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _enableOnboardingReminder
                            ? AppColors.primary
                            : const Color(0xFF303640),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.notifications_active_outlined,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _enableOnboardingReminder
                                    ? 'Daily Reminder: ${_formatTime(_reminderTime.hour, _reminderTime.minute)}'
                                    : 'Set a daily reminder (${_formatTime(_reminderTime.hour, _reminderTime.minute)})',
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _enableOnboardingReminder
                                    ? 'Notification permission granted · Tap to change time'
                                    : (_notificationDeniedExplicitly
                                        ? 'Notification permission denied — app still works fully'
                                        : 'Tap to choose time (explains permission before requesting)'),
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  color: Color(0xFFAAB2BF),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Text(
                          '›',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 22,
                            color: Color(0xFF87919F),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (_notificationDeniedExplicitly)
                  AppButton(
                    text: 'Open Notification Settings',
                    variant: AppButtonVariant.outlined,
                    onPressed: () => ref
                        .read(notificationServiceProvider)
                        .openSystemNotificationSettings(),
                  ),
                const Spacer(),
                const SizedBox(height: 24),
                AppButton(
                  text: 'Continue to Terms & Privacy',
                  borderRadius: BorderRadius.circular(14),
                  backgroundColor: AppColors.primary,
                  foregroundColor: const Color(0xFF191404),
                  onPressed: () => _goToStep(4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // STEP 5: TERMS & PRIVACY EXPLICIT ACCEPTANCE
  // ==========================================
  Widget _buildStep4LegalAcceptance() {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 40),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Terms & Privacy Policy',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: ['NotoSansTamil'],
                    fontSize: 28,
                    height: 38 / 28,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF5F6F8),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Please review our Terms & Conditions and Privacy Policy before entering CodeOrbit. Nothing is accepted until you explicitly check the box below.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: ['NotoSansTamil'],
                    fontSize: 13,
                    height: 18 / 13,
                    color: Color(0xFFAAB2BF),
                  ),
                ),
                const SizedBox(height: 18),
                _buildLegalDocTile(
                  title:
                      'Terms & Conditions (v${LegalDocumentsRegistry.currentTermsVersion})',
                  subtitle:
                      'Effective ${LegalDocumentsRegistry.effectiveDateLabel} · Covers app scope, platform integrations & responsibilities',
                  onTap: () => context.push('/legal/terms'),
                ),
                const SizedBox(height: 10),
                _buildLegalDocTile(
                  title:
                      'Privacy Policy (v${LegalDocumentsRegistry.currentPrivacyVersion})',
                  subtitle:
                      'Local SQLite storage, Keystore credentials, no backend server, user rights & deletion',
                  onTap: () => context.push('/legal/privacy'),
                ),
                const Spacer(),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.darkSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _acceptedTermsAndPrivacy
                          ? AppColors.primary
                          : const Color(0xFF303640),
                    ),
                  ),
                  child: CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: AppColors.primary,
                    checkColor: AppColors.black,
                    value: _acceptedTermsAndPrivacy,
                    onChanged: _finishingOnboarding
                        ? null
                        : (v) => setState(
                              () => _acceptedTermsAndPrivacy = v ?? false,
                            ),
                    title: const Text(
                      'I have read and accept the CodeOrbit Terms & Conditions (v${LegalDocumentsRegistry.currentTermsVersion}) and Privacy Policy (v${LegalDocumentsRegistry.currentPrivacyVersion}).',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12.5,
                        height: 17 / 12.5,
                        color: Color(0xFFF5F6F8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                AppButton(
                  text: 'Accept and Enter Code Orbit',
                  isLoading: _finishingOnboarding,
                  borderRadius: BorderRadius.circular(14),
                  backgroundColor: AppColors.primary,
                  foregroundColor: const Color(0xFF191404),
                  textStyle: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: ['NotoSansTamil'],
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  onPressed: _acceptedTermsAndPrivacy && !_finishingOnboarding
                      ? _finishOnboarding
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegalDocTile({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFF303640)),
        ),
        child: Row(
          children: [
            const Icon(Icons.description_outlined, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Color(0xFFF5F6F8),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Color(0xFFAAB2BF),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.open_in_new_rounded,
              size: 18,
              color: Color(0xFF87919F),
            ),
          ],
        ),
      ),
    );
  }
}
