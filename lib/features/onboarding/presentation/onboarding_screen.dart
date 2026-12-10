import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:codeorbit/core/constants/figma_assets.dart';
import 'package:codeorbit/core/services/cloud_sync_service.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_motion.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/haptics.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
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
                          ? TextButton(
                              onPressed: () => _goToStep(_currentStep - 1),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                '‹ Back',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontFamilyFallback: ['NotoSansTamil'],
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkTextSecondary,
                                ),
                              ),
                            )
                          : null,
                    ),

                    // Segmented 3-bar progress + STEP X OF 3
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
                              margin: EdgeInsets.only(right: index < 2 ? 3 : 0),
                              width: 26,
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
                          'STEP ${_currentStep + 1} OF 3',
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

                    // Skip button
                    SizedBox(
                      width: 72,
                      height: 48,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _finishOnboarding,
                        child: const Text(
                          'Skip',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: ['NotoSansTamil'],
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkTextSecondary,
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
                    child: ColoredBox(
                      color: AppColors.darkBackground,
                      child: child,
                    ),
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
  // STEP A: PRACTICE SETUP (Figma 46:2640)
  // ==========================================
  Widget _buildStepAAboutYou() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome to Code Orbit',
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
              'Set up your practice space. Your details stay offline on this device.',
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
                              Haptics.selectionClick();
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
                              Haptics.selectionClick();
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
            const SizedBox(height: 22),

            // Daily Reminder Time
            const Text(
              'Daily focus hour',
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
              'A gentle reminder to keep your streak going.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: ['NotoSansTamil'],
                fontSize: 12,
                height: 16 / 12,
                color: Color(0xFFAAB2BF),
              ),
            ),
            const SizedBox(height: 6),
            InkWell(
              onTap: _pickReminderTime,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                constraints: const BoxConstraints(minHeight: 58),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.darkSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF303640)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formatTime(
                                _reminderTime.hour, _reminderTime.minute),
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 15,
                              height: 20 / 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _notificationGranted
                                ? 'Notification permissions granted'
                                : 'Change time and enable reminders',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: ['NotoSansTamil'],
                              fontSize: 11,
                              height: 15 / 11,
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
                        fontSize: 23,
                        height: 1.1,
                        color: Color(0xFF87919F),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Cosmetic Orbit Ring Style
            const Text(
              'Orbit ring style',
              style: TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: ['NotoSansTamil'],
                fontSize: 14,
                height: 19 / 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFFF5F6F8),
              ),
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                _buildRingStyleOption(
                  'classic',
                  'Classic',
                  'Solar Gold',
                  FigmaAssets.onboardingRingClassic,
                ),
                const SizedBox(width: 8),
                _buildRingStyleOption(
                  'cosmic',
                  'Cosmic',
                  'Cyan Aurora',
                  FigmaAssets.onboardingRingNova,
                ),
                const SizedBox(width: 8),
                _buildRingStyleOption(
                  'minimal',
                  'Minimal',
                  'Mono Line',
                  FigmaAssets.onboardingRingPulse,
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Continue Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submitStepA,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: const Color(0xFF191404),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Continue to Accounts',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: ['NotoSansTamil'],
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRingStyleOption(
    String id,
    String title,
    String subtitle,
    String assetPath,
  ) {
    final isSelected = _orbitRingStyle == id;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _orbitRingStyle = id);
          Haptics.selectionClick();
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF2A2415)
                : AppColors.darkSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? AppColors.primary
                  : const Color(0xFF303640),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                assetPath,
                width: 16,
                height: 16,
                colorFilter: isSelected
                    ? null
                    : null,
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: const ['NotoSansTamil'],
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? AppColors.primary
                      : const Color(0xFFF5F6F8),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: ['NotoSansTamil'],
                  fontSize: 10,
                  height: 14 / 10,
                  color: Color(0xFFAAB2BF),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // STEP B: CONNECT ACCOUNTS (Figma 46:2692 & 46:2733)
  // ==========================================
  Widget _buildStepBAccounts() {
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
            'Link public usernames for live statistics, streaks, and problem history.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontFamilyFallback: ['NotoSansTamil'],
              fontSize: 13,
              height: 18 / 13,
              color: Color(0xFFAAB2BF),
            ),
          ),
          const SizedBox(height: 24),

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
                    const Text(
                      'LeetCode',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        height: 20 / 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFF5F6F8),
                      ),
                    ),
                    const Spacer(),
                    if (_leetCodeConnected)
                      Container(
                        height: 27,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF20372D),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Connected',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: ['NotoSansTamil'],
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF69E1AE),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _leetCodeController,
                        onChanged: (_) => setState(() {}),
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
                    SizedBox(
                      width: 84,
                      height: 46,
                      child: OutlinedButton(
                        onPressed:
                            _verifyingLeetCode ? null : _verifyLeetCode,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.darkSurface,
                          side: const BorderSide(color: Color(0xFF303640)),
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _verifyingLeetCode
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              )
                            : Text(
                                _leetCodePreview != null ? 'Verified' : 'Verify',
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontFamilyFallback: ['NotoSansTamil'],
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                      ),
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
                  const SizedBox(height: 11),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 6, horizontal: 6),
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
                  if (_leetCodeConnected) ...[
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
                              _leetCodeImportedCount != null
                                  ? 'Connected @${_leetCodePreview!.username} · $_leetCodeImportedCount solves imported'
                                  : '@${_leetCodePreview!.username} synced · ${_leetCodePreview!.totalSolved} total solves imported',
                              style: const TextStyle(
                                fontFamily: 'Inter',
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
                      onPressed: _connectLeetCode,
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
                    const Text(
                      'Codeforces',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        height: 20 / 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFF5F6F8),
                      ),
                    ),
                    const Spacer(),
                    if (_codeforcesConnected)
                      Container(
                        height: 27,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF20372D),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Connected',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF69E1AE),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _codeforcesController,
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
                            borderSide:
                                const BorderSide(color: Color(0xFF303640)),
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
                    SizedBox(
                      width: 84,
                      height: 46,
                      child: OutlinedButton(
                        onPressed:
                            _verifyingCodeforces ? null : _verifyCodeforces,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.darkSurface,
                          side: const BorderSide(color: Color(0xFF303640)),
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _verifyingCodeforces
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              )
                            : const Text(
                                'Verify',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                      ),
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
                  if (!_codeforcesConnected)
                    AppButton(
                      text: 'Connect @${_codeforcesPreview!.username}',
                      onPressed: _connectCodeforces,
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          // GitHub Repository Import card
          InkWell(
            onTap: () => context.push('/settings/github-repo'),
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
                          'Import from GitHub Repository',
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
                          'Sync solutions, markdown notes, and commit dates from your LeetHub repo.',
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
          const SizedBox(height: 32),

          // Continue Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => _goToStep(2),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: const Color(0xFF191404),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Continue to Cloud Sync',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: ['NotoSansTamil'],
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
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
  // STEP C: CLOUD SYNC (OPTIONAL) (Figma 46:2787)
  // ==========================================
  Widget _buildStepCCloudSync() {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxHeight - 40,
          ),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Multi-device sync',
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
                  'Optional backup for your practice activity, streak milestones, and custom notes. Tokens and secrets never leave your device.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: ['NotoSansTamil'],
                    fontSize: 13,
                    height: 18 / 13,
                    color: Color(0xFFAAB2BF),
                  ),
                ),
                const SizedBox(height: 26),

                // Local-first guarantee card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: AppColors.darkSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF303640)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Local-first guarantee',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: ['NotoSansTamil'],
                          fontSize: 16,
                          height: 22 / 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFF5F6F8),
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Code Orbit works offline without an account. Cloud sync is only needed if you practice across multiple devices.',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: ['NotoSansTamil'],
                          fontSize: 13,
                          height: 18 / 13,
                          color: Color(0xFFAAB2BF),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                const Text(
                  'Email address · Optional',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: ['NotoSansTamil'],
                    fontSize: 13,
                    height: 18 / 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFF5F6F8),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _cloudEmailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: Color(0xFFF5F6F8),
                  ),
                  decoration: InputDecoration(
                    hintText: 'you@example.com',
                    hintStyle: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: Color(0xFF87919F),
                    ),
                    filled: true,
                    fillColor: AppColors.darkSurfaceHigh,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 13, vertical: 13),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF303640)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                ),
                const Spacer(),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _finishOnboarding,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: const Color(0xFF191404),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Start in Orbit',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: ['NotoSansTamil'],
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: TextButton(
                    onPressed: _finishOnboarding,
                    child: const Text(
                      'Keep completely local & offline',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontFamilyFallback: ['NotoSansTamil'],
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFAAB2BF),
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
