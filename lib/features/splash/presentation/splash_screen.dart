import 'dart:async';
import 'dart:math' as math;
import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/orbit_logo.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

    _warmUpFontsAndShaders();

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
        curve: const Interval(0.70, 0.95, curve: Curves.easeIn),
      ),
    );

    _wordmarkSlideAnimation = Tween<double>(begin: 16.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.70, 0.95, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();

    // After animation finishes (~2.3s), navigate to Onboarding or Dashboard
    _timer = Timer(const Duration(milliseconds: 2300), _checkDestination);
  }

  void _warmUpFontsAndShaders() {
    // Warm up typography glyph cache during splash
    for (final style in [
      AppTypography.displayLarge,
      AppTypography.headingMedium,
      AppTypography.bodyMedium,
      AppTypography.codeNumber,
    ]) {
      final painter = TextPainter(
        text: TextSpan(text: 'Code Orbit 0123456789', style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.dispose();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _checkDestination() async {
    if (_navigated || !mounted) return;
    _navigated = true;

    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;

    if (!mounted) return;

    if (hasSeenOnboarding) {
      context.go('/dashboard');
    } else {
      context.go('/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated Vector Logo
                Transform.scale(
                  scale: 1.0 + (_bracketSlideAnimation.value * 0.05),
                  child: OrbitLogo(
                    size: 96,
                    bracketSlide: _bracketSlideAnimation.value,
                    bracketOpacity: _bracketOpacityAnimation.value,
                    progress: _ringProgressAnimation.value,
                    dotAngle: _dotTravelAnimation.value,
                    dotOpacity: _dotOpacityAnimation.value,
                  ),
                ),
                const SizedBox(height: 28),

                // Animated Wordmark
                Transform.translate(
                  offset: Offset(0, _wordmarkSlideAnimation.value),
                  child: Opacity(
                    opacity: _wordmarkOpacityAnimation.value,
                    child: Column(
                      children: [
                        Text(
                          AppStrings.appName.toUpperCase(),
                          style: AppTypography.displayLarge.copyWith(
                            color: AppColors.white,
                            letterSpacing: 4.0,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppStrings.appTagline,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextSecondary,
                            letterSpacing: 1.0,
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
    );
  }
}
