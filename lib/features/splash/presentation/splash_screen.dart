import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_motion.dart';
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

  late final Animation<double> _scaleAnimation;
  late final Animation<double> _tiltAnimation;
  late final Animation<double> _dotTravelAnimation;
  late final Animation<double> _wordmarkOpacityAnimation;
  late final Animation<double> _taglineOpacityAnimation;
  late final Animation<double> _glowOpacityAnimation;
  late final Animation<double> _exitFadeAnimation;

  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    _warmUpFontsAndShaders();

    // Figma Launch (100ms) -> Logo reveal (660ms easeInOut) -> Hold (380ms) -> Dissolve (270ms) = 1410ms
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.splash,
    );

    const revealCurve = Interval(0.07, 0.54, curve: Curves.easeInOut);

    _scaleAnimation = Tween<double>(begin: 68.0 / 104.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: revealCurve),
    );

    // -13 deg (-0.227 rad) -> -34 deg (-0.593 rad) matching Figma Launch -> Logo reveal
    _tiltAnimation = Tween<double>(
      begin: -13 * math.pi / 180,
      end: -34 * math.pi / 180,
    ).animate(
      CurvedAnimation(parent: _controller, curve: revealCurve),
    );

    _dotTravelAnimation = Tween<double>(
      begin: -math.pi * 0.72,
      end: -math.pi * 0.16,
    ).animate(
      CurvedAnimation(parent: _controller, curve: revealCurve),
    );

    _wordmarkOpacityAnimation = Tween<double>(begin: 0.10, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.10, 0.54, curve: Curves.easeInOut),
      ),
    );

    _taglineOpacityAnimation = Tween<double>(begin: 0.12, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.16, 0.56, curve: Curves.easeInOut),
      ),
    );

    _glowOpacityAnimation = Tween<double>(begin: 0.35, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: revealCurve),
    );

    _exitFadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.81, 1.0, curve: Curves.easeInOut),
      ),
    );

    _controller.forward();

    _timer = Timer(AppMotion.splash, _checkDestination);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 0.75; // Revealed state without animation
      _timer?.cancel();
      _timer = Timer(const Duration(milliseconds: 350), _checkDestination);
    }
  }

  void _warmUpFontsAndShaders() {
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
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final opacity = reduceMotion ? 1.0 : _exitFadeAnimation.value;
          final glowAlpha = reduceMotion ? 1.0 : _glowOpacityAnimation.value;
          final emblemScale = reduceMotion ? 1.0 : _scaleAnimation.value;
          final emblemTilt =
              reduceMotion ? -34 * math.pi / 180 : _tiltAnimation.value;
          final dotAngle =
              reduceMotion ? -math.pi * 0.16 : _dotTravelAnimation.value;
          final wordmarkOpacity =
              reduceMotion ? 1.0 : _wordmarkOpacityAnimation.value;
          final taglineOpacity =
              reduceMotion ? 1.0 : _taglineOpacityAnimation.value;

          return Opacity(
            opacity: opacity,
            child: SizedBox.expand(
              child: Stack(
                alignment: Alignment.center,
                children: [
                // Atmospheric radial yellow glow matching Figma Launch -> Logo reveal
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, -0.06),
                        radius: 0.72,
                        colors: [
                          AppColors.primary
                              .withValues(alpha: 0.15 * glowAlpha),
                          AppColors.primary
                              .withValues(alpha: 0.04 * glowAlpha),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),

                // Concentric orbital guide rings (246px & 208px)
                Transform.translate(
                  offset: const Offset(0, -18),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 246,
                        height: 246,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.goldTileBg
                                .withValues(alpha: 0.45 * glowAlpha),
                          ),
                        ),
                      ),
                      Container(
                        width: 208,
                        height: 208,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.goldBorder
                                .withValues(alpha: 0.55 * glowAlpha),
                          ),
                        ),
                      ),
                      Transform.scale(
                        scale: emblemScale,
                        child: Container(
                          width: 104,
                          height: 104,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1F1D17),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: AppColors.goldBorder,
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary
                                    .withValues(alpha: 0.16 * glowAlpha),
                                blurRadius: 32,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Transform.rotate(
                              angle: emblemTilt + math.pi / 6,
                              child: OrbitLogo(
                                size: 68,
                                bracketColor: AppColors.primary,
                                ringColor: AppColors.primary,
                                dotColor: AppColors.primary,
                                progress: 1.0,
                                dotAngle: dotAngle,
                                bracketSlide: 1.0,
                                bracketOpacity: 1.0,
                                dotOpacity: 1.0,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Wordmark & tagline positioned below emblem
                Positioned(
                  bottom: MediaQuery.sizeOf(context).height * 0.24,
                  left: 24,
                  right: 24,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Opacity(
                        opacity: wordmarkOpacity,
                        child: Text(
                          'CODE ORBIT',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 4.2,
                            color: AppColors.darkTextPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Opacity(
                        opacity: taglineOpacity,
                        child: Text(
                          'SOLVE · SYNC · STAY IN ORBIT',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.6,
                            color: AppColors.darkTextTertiary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ),
          );
        },
      ),
    );
  }
}
