import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/orbit_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _timer;

  late final Animation<double> _bracketSlideAnimation;
  late final Animation<double> _bracketOpacityAnimation;
  late final Animation<double> _ringProgressAnimation;
  late final Animation<double> _dotTravelAnimation;
  late final Animation<double> _dotOpacityAnimation;
  late final Animation<double> _wordmarkOpacityAnimation;
  late final Animation<double> _wordmarkSlideAnimation;

  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    // 0.0 -> 0.35: Brackets slide in from left and right with bounce
    _bracketSlideAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOutBack),
      ),
    );

    _bracketOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.20, curve: Curves.easeIn),
      ),
    );

    // 0.25 -> 0.65: Orbit ring draws itself
    _ringProgressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.25, 0.65, curve: Curves.easeInOutCubic),
      ),
    );

    // 0.55 -> 0.85: Dot travels around the ring once
    _dotTravelAnimation = Tween<double>(begin: 0.0, end: 2 * math.pi).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.55, 0.85, curve: Curves.easeInOut),
      ),
    );

    _dotOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.50, 0.60, curve: Curves.easeIn),
      ),
    );

    // 0.70 -> 0.95: Wordmark fades and rises in
    _wordmarkOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.70, 0.95, curve: Curves.easeOut),
      ),
    );

    _wordmarkSlideAnimation = Tween<double>(begin: 18.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.70, 0.95, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();

    _timer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) {
        _navigateNext();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _navigateNext() async {
    if (_navigated || !mounted) return;
    _navigated = true;
    _timer?.cancel();

    try {
      final prefs = await SharedPreferences.getInstance();
      final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;

      if (!mounted) return;
      if (hasSeenOnboarding) {
        context.go('/dashboard');
      } else {
        context.go('/onboarding');
      }
    } catch (_) {
      if (mounted) {
        context.go('/dashboard');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: GestureDetector(
        onTap: _navigateNext,
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OrbitLogo(
                    size: 96,
                    bracketSlide: _bracketSlideAnimation.value,
                    bracketOpacity: _bracketOpacityAnimation.value,
                    progress: _ringProgressAnimation.value,
                    dotAngle: _dotTravelAnimation.value,
                    dotOpacity: _dotOpacityAnimation.value,
                  ),
                  const SizedBox(height: 32),
                  Transform.translate(
                    offset: Offset(0, _wordmarkSlideAnimation.value),
                    child: Opacity(
                      opacity: _wordmarkOpacityAnimation.value.clamp(0.0, 1.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            AppStrings.appName.toUpperCase(),
                            style: AppTypography.displayMedium.copyWith(
                              color: AppColors.darkTextPrimary,
                              letterSpacing: 6,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'KEEPS YOU IN ORBIT',
                            style: AppTypography.codeSmall.copyWith(
                              color: AppColors.primary,
                              letterSpacing: 3,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
