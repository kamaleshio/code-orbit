import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:codeorbit/core/services/cloud_sync_service.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_motion.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/features/integrations/data/codeforces/codeforces_client.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_public_client.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/settings/presentation/controllers/settings_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _currentStep = 0;
  int? _leetCodeImportedCount;

  // Step A controllers
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  int _weeklyGoal = 3;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);
  String _orbitRingStyle = 'classic';
  bool _notificationGranted = false;

  // Step B controllers
  final _leetCodeController = TextEditingController();
  bool _verifyingLeetCode = false;
  PlatformUserStats? _leetCodePreview;
  String? _leetCodeError;
  bool _leetCodeConnected = false;

  final _codeforcesController = TextEditingController();
  bool _verifyingCodeforces = false;
  PlatformUserStats? _codeforcesPreview;
  String? _codeforcesError;
  bool _codeforcesConnected = false;

  final _leetCodeClient = LeetCodePublicClient();
  final _codeforcesClient = CodeforcesClient();

  // Step C controller
  final _cloudEmailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final profile = ref.read(userProfileProvider);
    _currentStep = profile.onboardingStep.clamp(0, 2);

    _nameController.text = profile.displayName;
    _weeklyGoal = profile.weeklyGoal;
    _reminderTime = TimeOfDay(
      hour: profile.reminderHour,
      minute: profile.reminderMinute,
    );
    _orbitRingStyle = profile.orbitRingStyle;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _leetCodeController.dispose();
    _codeforcesController.dispose();
    _cloudEmailController.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    if (step < 0 || step > 2) return;
    setState(() => _currentStep = step);
    ref.read(userProfileProvider.notifier).saveOnboardingStep(step);
  }

  Future<void> _finishOnboarding() async {
    // Save Step A profile details
    final profileNotifier = ref.read(userProfileProvider.notifier);
    if (_nameController.text.trim().isNotEmpty) {
      await profileNotifier.updateDisplayName(_nameController.text.trim());
    }
    await profileNotifier.updateWeeklyGoal(_weeklyGoal);
    await ref.read(weeklyGoalProvider.notifier).setGoal(_weeklyGoal);
    await profileNotifier.updateOrbitRingStyle(_orbitRingStyle);
    await profileNotifier.updateReminderTime(
        _reminderTime.hour, _reminderTime.minute);

    // Save optional Step C cloud sync
    final cloudEmail = _cloudEmailController.text.trim();
    if (cloudEmail.isNotEmpty && cloudEmail.contains('@')) {
      await ref.read(cloudSyncProvider.notifier).signInOrCreate(cloudEmail);
    }

    await profileNotifier.completeOnboarding();

    if (mounted) {
      context.go('/dashboard');
    }
  }

  // --- Step A Actions ---
  Future<void> _pickReminderTime() async {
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

    if (picked != null) {
      setState(() => _reminderTime = picked);
      // Explain and ask notification permission at the moment it is configured
      final notifService = ref.read(notificationServiceProvider);
      final granted = await notifService.requestPermission();
      setState(() => _notificationGranted = granted);
      if (mounted && granted) {
        AppSnackbar.showSuccess(context,
            'Daily reminder set for ${_formatTime(picked.hour, picked.minute)}');
      }
    }
  }

  String _formatTime(int hour, int minute) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final displayMin = minute.toString().padLeft(2, '0');
    return '$displayHour:$displayMin $period';
  }

  void _submitStepA() {
    if (_formKey.currentState?.validate() ?? false) {
      _goToStep(1);
    }
  }

  // --- Step B Actions ---
  Future<void> _verifyLeetCode() async {
    final username = _leetCodeController.text.trim();
    if (username.isEmpty) return;

    setState(() {
      _verifyingLeetCode = true;
      _leetCodeError = null;
      _leetCodePreview = null;
    });

    try {
      final stats = await _leetCodeClient.fetchUserStats(username);
      if (mounted) {
        setState(() {
          _leetCodePreview = stats;
          _verifyingLeetCode = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _leetCodeError = 'User not found or platform unreachable';
          _verifyingLeetCode = false;
        });
      }
    }
  }

  Future<void> _connectLeetCode() async {
    final username = _leetCodeController.text.trim();
    if (username.isEmpty) return;

    final engine = ref.read(syncEngineProvider);
    final res = await engine.connectAndInitialImport(
      platform: 'leetcode',
      username: username,
      mode: 'public',
    );

    if (mounted) {
      if (res.success) {
        setState(() {
          _leetCodeConnected = true;
          _leetCodeImportedCount = res.importedCount;
        });
        AppSnackbar.showSuccess(context,
            'Connected @$username with ${res.importedCount} solves imported.');
      } else {
        AppSnackbar.showError(context, res.error ?? 'Connection failed');
      }
    }
  }

  Future<void> _verifyCodeforces() async {
    final handle = _codeforcesController.text.trim();
    if (handle.isEmpty) return;

    setState(() {
      _verifyingCodeforces = true;
      _codeforcesError = null;
      _codeforcesPreview = null;
    });

    try {
      final stats = await _codeforcesClient.fetchUserStats(handle);
      if (mounted) {
        setState(() {
          _codeforcesPreview = stats;
          _verifyingCodeforces = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _codeforcesError = 'Handle not found or platform unreachable';
          _verifyingCodeforces = false;
        });
      }
    }
  }

  Future<void> _connectCodeforces() async {
    final handle = _codeforcesController.text.trim();
    if (handle.isEmpty) return;

    final engine = ref.read(syncEngineProvider);
    final res = await engine.connectAndInitialImport(
      platform: 'codeforces',
      username: handle,
      mode: 'public',
    );

    if (mounted) {
      if (res.success) {
        setState(() => _codeforcesConnected = true);
        AppSnackbar.showSuccess(context, 'Connected @$handle successfully.');
      } else {
        AppSnackbar.showError(context, res.error ?? 'Connection failed');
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
              // Figma Onboarding Header: Back + 3-bar progress + Step badge + Skip
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg20,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (_currentStep > 0)
                      GestureDetector(
                        onTap: () => _goToStep(_currentStep - 1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.darkSurface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.darkBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.chevron_left_rounded,
                                size: 16,
                                color: AppColors.darkTextPrimary,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                'Back',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkTextPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 64),

                    // Segmented 3-bar progress + Step X of 3 label
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(3, (index) {
                            final isActive = index <= _currentStep;
                            return AnimatedContainer(
                              duration: reduceMotion
                                  ? Duration.zero
                                  : AppMotion.onboardingDissolve,
                              margin: EdgeInsets.only(right: index < 2 ? 5 : 0),
                              width: 26,
                              height: 3,
                              decoration: BoxDecoration(
                                color: isActive
                                    ? AppColors.primary
                                    : const Color(0xFF303640),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Step ${_currentStep + 1} of 3',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: _currentStep > 0
                                ? AppColors.primary
                                : AppColors.darkTextTertiary,
                          ),
                        ),
                      ],
                    ),

                    // Skip button
                    SizedBox(
                      width: 64,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: _finishOnboarding,
                          child: Text(
                            'Skip',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkTextSecondary,
                            ),
                          ),
                        ),
                      ),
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
                    child: child,
                  ),
                  child: KeyedSubtree(
                    key: ValueKey(_currentStep),
                    child: switch (_currentStep) {
                      0 => _buildStepAAboutYou(),
                      1 => _buildStepBAccounts(),
                      _ => _buildStepCCloudSync(),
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
  // STEP A: ABOUT YOU
  // ==========================================
  Widget _buildStepAAboutYou() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.pageMargin),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome to Code Orbit',
              style: AppTypography.headingLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Set up your practice space. All details are kept offline on your device.',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xl24),

            // Display Name
            Text(
              'Your Name or Handle',
              style: AppTypography.labelLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'e.g. Alex',
                prefixIcon: Icon(Icons.person_outline_rounded),
                helperText: 'Shows in your daily greetings and profile header.',
              ),
              validator: UserProfile.validateDisplayName,
              maxLength: 30,
            ),
            const SizedBox(height: AppSpacing.lg20),

            // Weekly Practice Goal Stepper (1 to 14, default 3)
            Text(
              'Weekly Practice Target',
              style: AppTypography.labelLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'How many problems complete your weekly orbit ring.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md16,
                vertical: AppSpacing.sm8,
              ),
              decoration: BoxDecoration(
                color: AppColors.darkSurface,
                borderRadius: AppRadii.cardRadius,
                border: Border.all(color: AppColors.darkBorderSubtle),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                    color: _weeklyGoal > 1
                        ? AppColors.primary
                        : AppColors.darkTextTertiary,
                    onPressed: _weeklyGoal > 1
                        ? () {
                            setState(() => _weeklyGoal--);
                            Haptics.selectionClick();
                          }
                        : null,
                  ),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$_weeklyGoal',
                          style: AppTypography.displayLarge.copyWith(
                            fontSize: 28,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          _weeklyGoal == 1
                              ? 'problem / week'
                              : 'problems / week',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextSecondary,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline_rounded),
                    color: _weeklyGoal < 14
                        ? AppColors.primary
                        : AppColors.darkTextTertiary,
                    onPressed: _weeklyGoal < 14
                        ? () {
                            setState(() => _weeklyGoal++);
                            Haptics.selectionClick();
                          }
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl24),

            // Daily Reminder Time
            Text(
              'Daily Focus Hour',
              style: AppTypography.labelLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Code Orbit sends a single, gentle ping to protect your streak momentum.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.darkTextSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm8),
            InkWell(
              onTap: _pickReminderTime,
              borderRadius: AppRadii.cardRadius,
              child: AppCard(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.alarm_rounded,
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
                            _formatTime(
                                _reminderTime.hour, _reminderTime.minute),
                            style: AppTypography.labelLarge.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          Text(
                            _notificationGranted
                                ? 'Notification permissions granted'
                                : 'Tap to change time & enable reminders',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.darkTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded,
                        color: AppColors.darkTextTertiary),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl24),

            // Cosmetic Orbit Ring Style
            Text(
              'Orbit Ring Style',
              style: AppTypography.labelLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.sm8),
            Row(
              children: [
                _buildRingStyleOption('classic', 'Classic', 'Solar Gold'),
                const SizedBox(width: AppSpacing.sm8),
                _buildRingStyleOption('cosmic', 'Cosmic', 'Cyan Aurora'),
                const SizedBox(width: AppSpacing.sm8),
                _buildRingStyleOption('minimal', 'Minimal', 'Mono Line'),
              ],
            ),
            const SizedBox(height: AppSpacing.xl32),

            // Continue Button
            AppButton(
              text: 'Continue to Accounts',
              onPressed: _submitStepA,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRingStyleOption(String id, String title, String subtitle) {
    final isSelected = _orbitRingStyle == id;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _orbitRingStyle = id);
          Haptics.selectionClick();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.12)
                : AppColors.darkSurface,
            borderRadius: AppRadii.cardRadius,
            border: Border.all(
              color:
                  isSelected ? AppColors.primary : AppColors.darkBorderSubtle,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.darkTextTertiary,
                    width: id == 'minimal' ? 1.5 : 3,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: AppTypography.labelMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.darkTextPrimary,
                ),
              ),
              Text(
                subtitle,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 10,
                  color: AppColors.darkTextTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // STEP B: ADD YOUR ACCOUNTS
  // ==========================================
  Widget _buildStepBAccounts() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.pageMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Connect Your Practice',
            style: AppTypography.headingLarge.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Link public usernames for live statistics, streaks, and problem history.',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.darkTextSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xl24),

          // LeetCode Card with Live Preview
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.leetCode,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm8),
                    Text(
                      'LeetCode',
                      style: AppTypography.labelLarge.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    if (_leetCodeConnected)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF20342D),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF345346)),
                        ),
                        child: const Text(
                          'Connected',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF8BE8C1),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _leetCodeController,
                        decoration: const InputDecoration(
                          hintText: 'Username (e.g. your_handle)',
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm8),
                    OutlinedButton(
                      onPressed: _verifyingLeetCode ? null : _verifyLeetCode,
                      child: _verifyingLeetCode
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Verify'),
                    ),
                  ],
                ),
                if (_leetCodeError != null) ...[
                  const SizedBox(height: 6),
                  Text(_leetCodeError!,
                      style: AppTypography.bodySmall
                          .copyWith(color: AppColors.error)),
                ],
            if (_leetCodePreview != null) ...[
              const SizedBox(height: AppSpacing.md12),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md12),
                decoration: BoxDecoration(
                  color: const Color(0xFF15181C),
                  borderRadius: AppRadii.mdBorder,
                  border: Border.all(color: AppColors.darkBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatPreviewCol(
                        'Total',
                        '${_leetCodePreview!.totalSolved}',
                        AppColors.primary),
                    _buildStatPreviewCol('Easy',
                        '${_leetCodePreview!.easySolved}', AppColors.easy),
                    _buildStatPreviewCol(
                        'Medium',
                        '${_leetCodePreview!.mediumSolved}',
                        AppColors.medium),
                    _buildStatPreviewCol('Hard',
                        '${_leetCodePreview!.hardSolved}', AppColors.hard),
                  ],
                ),
              ),
              if (_leetCodeConnected) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF20342D),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF345346)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline_rounded,
                        size: 16,
                        color: Color(0xFF69E1AE),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _leetCodeImportedCount != null
                              ? 'Connected @${_leetCodePreview!.username} · $_leetCodeImportedCount solves imported'
                              : 'Connected @${_leetCodePreview!.username}',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF8BE8C1),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                const SizedBox(height: AppSpacing.sm8),
                AppButton(
                  text: 'Connect @${_leetCodePreview!.username}',
                  onPressed: _connectLeetCode,
                ),
              ],
            ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md16),

          // Codeforces Card with Live Preview
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.codeforces,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm8),
                    Text(
                      'Codeforces',
                      style: AppTypography.labelLarge.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    if (_codeforcesConnected)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF20342D),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF345346)),
                        ),
                        child: const Text(
                          'Connected',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF8BE8C1),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _codeforcesController,
                        decoration: const InputDecoration(
                          hintText: 'Handle (e.g. tourist)',
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm8),
                    OutlinedButton(
                      onPressed:
                          _verifyingCodeforces ? null : _verifyCodeforces,
                      child: _verifyingCodeforces
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Verify'),
                    ),
                  ],
                ),
                if (_codeforcesError != null) ...[
                  const SizedBox(height: 6),
                  Text(_codeforcesError!,
                      style: AppTypography.bodySmall
                          .copyWith(color: AppColors.error)),
                ],
                if (_codeforcesPreview != null) ...[
                  const SizedBox(height: AppSpacing.md12),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md12),
                    decoration: BoxDecoration(
                      color: AppColors.darkSurfaceHigh,
                      borderRadius: AppRadii.mdBorder,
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
                  const SizedBox(height: AppSpacing.sm8),
                  if (!_codeforcesConnected)
                    AppButton(
                      text: 'Connect @${_codeforcesPreview!.username}',
                      onPressed: _connectCodeforces,
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md16),

          // GitHub Device Flow & Repository Import Action
          AppCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.folder_zip_outlined,
                  color: AppColors.primary, size: 24),
              title: Text(
                'Import from GitHub Repository',
                style: AppTypography.labelLarge
                    .copyWith(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                'Sync solutions, markdown notes, and commit dates from your LeetHub repo.',
                style: AppTypography.bodySmall
                    .copyWith(color: AppColors.darkTextSecondary),
              ),
              trailing: const Icon(Icons.chevron_right_rounded,
                  color: AppColors.darkTextTertiary),
              onTap: () => context.push('/settings/github-repo'),
            ),
          ),
          const SizedBox(height: AppSpacing.xl32),

          // Continue Button
          AppButton(
            text: 'Continue to Cloud Sync',
            onPressed: () => _goToStep(2),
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
          style: AppTypography.labelLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.darkTextTertiary,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // STEP C: CLOUD SYNC (OPTIONAL)
  // ==========================================
  Widget _buildStepCCloudSync() {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxHeight - AppSpacing.pageMargin * 2,
          ),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
          Row(
            children: [
              Text(
                'Multi-Device Sync',
                style: AppTypography.headingLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: AppSpacing.sm8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.darkSurfaceHigh,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Optional',
                  style: AppTypography.codeSmall.copyWith(
                    color: AppColors.darkTextTertiary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Your practice activity, streak milestones, and custom notes are backed up securely. Tokens and secrets never leave your device.',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.darkTextSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.xl24),

          // Cloud Account Preview Card
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.cloud_outlined,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Local-First Guarantee',
                            style: AppTypography.labelLarge.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Code Orbit works 100% offline without an account. Cloud sync is only needed if you practice across multiple devices.',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.darkTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg24),

          // Email Input (Optional)
          TextFormField(
            controller: _cloudEmailController,
            keyboardType: TextInputType.emailAddress,
            style: AppTypography.bodyMedium
                .copyWith(color: AppColors.darkTextPrimary),
            decoration: const InputDecoration(
              labelText: 'Email Address (Optional)',
              hintText: 'you@example.com',
              prefixIcon: Icon(Icons.email_outlined, color: AppColors.primary),
            ),
          ),
          const Spacer(),

          // Actions
          AppButton(
            text: 'Start in Orbit',
            onPressed: _finishOnboarding,
          ),
          const SizedBox(height: AppSpacing.md12),
          Center(
            child: TextButton(
              onPressed: _finishOnboarding,
              child: Text(
                'Keep completely local & offline',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.darkTextTertiary,
                ),
              ),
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
