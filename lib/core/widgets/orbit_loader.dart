import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:codeorbit/core/constants/figma_assets.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';

/// Signature orbital loading indicator matching Figma's orbiting dot emblem.
class OrbitLoader extends StatefulWidget {
  const OrbitLoader({
    super.key,
    this.size = 48,
    this.message,
  });

  final double size;
  final String? message;

  @override
  State<OrbitLoader> createState() => _OrbitLoaderState();
}

class _OrbitLoaderState extends State<OrbitLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MotionPolicy.resolve(context).reduced) {
      _controller.stop();
      _controller.value = 0.25;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MotionPolicy.resolve(context).reduced;
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Semantics(
          label: widget.message ?? 'Loading',
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final angle = reduceMotion
                    ? math.pi * 0.25
                    : _controller.value * 2 * math.pi;
                return CustomPaint(
                  painter: _OrbitOrbPainter(
                    angle: angle,
                    isRefreshing: !reduceMotion,
                  ),
                );
              },
            ),
          ),
        ),
        if (widget.message != null) ...[
          const SizedBox(height: 12),
          Text(
            widget.message!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.darkTextSecondary,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

/// 24px Figma pull-to-refresh orb with orbiting satellite dot (`38:2463`).
class OrbitPullRefreshOrb extends StatefulWidget {
  const OrbitPullRefreshOrb({
    super.key,
    this.size = 24,
    this.progress = 0.0,
    this.isRefreshing = false,
  });

  final double size;
  final double progress;
  final bool isRefreshing;

  @override
  State<OrbitPullRefreshOrb> createState() => _OrbitPullRefreshOrbState();
}

class _OrbitPullRefreshOrbState extends State<OrbitPullRefreshOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1140),
    );
    if (widget.isRefreshing) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant OrbitPullRefreshOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (widget.isRefreshing && !reduceMotion) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else if (!widget.isRefreshing && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller.stop();
    } else if (widget.isRefreshing && !_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MotionPolicy.resolve(context).reduced;
    final normProgress = widget.progress.clamp(0.0, 1.0);

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (!widget.isRefreshing || reduceMotion) {
            return Transform.rotate(
              angle: reduceMotion ? 0.0 : normProgress * math.pi * 0.75,
              child: SvgPicture.asset(
                FigmaAssets.refreshOrbReady,
                width: widget.size,
                height: widget.size,
              ),
            );
          }
          // 4-phase Figma Pull-to-refresh loader (Ready -> Refreshing -> Orbit -> Finishing)
          final t = _controller.value;
          final String asset;
          final double overflowFactor;
          if (t < 0.34) {
            asset = FigmaAssets.refreshOrbRefreshing;
            overflowFactor = 1.225;
          } else if (t < 0.68) {
            asset = FigmaAssets.refreshOrbOrbit;
            overflowFactor = 1.414;
          } else {
            asset = FigmaAssets.refreshOrbFinishing;
            overflowFactor = 1.225;
          }
          final extraPad = widget.size * (overflowFactor - 1.0) / 2;
          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Positioned(
                left: -extraPad,
                top: -extraPad,
                right: -extraPad,
                bottom: -extraPad,
                child: Transform.rotate(
                  angle: t * 2 * math.pi,
                  child: SvgPicture.asset(
                    asset,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OrbitOrbPainter extends CustomPainter {
  const _OrbitOrbPainter({
    required this.angle,
    required this.isRefreshing,
  });

  final double angle;
  final bool isRefreshing;
  static const double _pullProgress = 1.0;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.42;

    // Subtle atmospheric radial glow when refreshing
    if (isRefreshing || _pullProgress > 0.3) {
      final glowAlpha = isRefreshing ? 0.22 : (0.16 * _pullProgress);
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.primary.withValues(alpha: glowAlpha),
            AppColors.primary.withValues(alpha: 0.0),
          ],
        ).createShader(
            Rect.fromCircle(center: center, radius: size.width * 0.65));
      canvas.drawCircle(center, size.width * 0.65, glowPaint);
    }

    // Track ring
    final ringPaint = Paint()
      ..color = AppColors.darkBorder.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (size.width * 0.08).clamp(1.5, 3.0);
    canvas.drawCircle(center, radius, ringPaint);

    // Golden orbital arc
    final arcSweep = isRefreshing
        ? math.pi * 1.15
        : (math.pi * 0.65 * _pullProgress.clamp(0.25, 1.0));
    final arcPaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: arcSweep,
        colors: [
          AppColors.primary.withValues(alpha: 0.1),
          AppColors.primary.withValues(alpha: 0.95),
        ],
        transform: GradientRotation(angle - arcSweep),
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = (size.width * 0.095).clamp(1.8, 3.4);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      angle - arcSweep,
      arcSweep,
      false,
      arcPaint,
    );

    // Center core orb
    final corePaint = Paint()
      ..color = AppColors.primary.withValues(alpha: isRefreshing ? 0.95 : 0.85)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, (size.width * 0.14).clamp(2.5, 5.5), corePaint);

    // Orbiting satellite dot
    final dotOffset = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    final dotRadius = (size.width * 0.11).clamp(2.2, 4.5);
    canvas.drawCircle(
      dotOffset,
      dotRadius + 1.5,
      Paint()..color = AppColors.primary.withValues(alpha: 0.3),
    );
    canvas.drawCircle(
      dotOffset,
      dotRadius,
      Paint()..color = AppColors.primary,
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitOrbPainter oldDelegate) {
    return oldDelegate.angle != angle ||
        oldDelegate.isRefreshing != isRefreshing;
  }
}

/// Native pull-to-refresh wrapper using Code Orbit's yellow accent
/// `RefreshIndicator` so no static "Pull to refresh" banner occupies layout
/// when idle; the indicator appears only while pulling or refreshing.
class OrbitPullRefreshView extends StatefulWidget {
  const OrbitPullRefreshView({
    super.key,
    required this.onRefresh,
    required this.child,
    this.isRefreshing = false,
    this.triggerHaptics = true,
  });

  final Future<void> Function() onRefresh;
  final Widget child;
  final bool isRefreshing;
  final bool triggerHaptics;

  @override
  State<OrbitPullRefreshView> createState() => _OrbitPullRefreshViewState();
}

class _OrbitPullRefreshViewState extends State<OrbitPullRefreshView> {
  Future<void>? _activeRefresh;

  Future<void> _handleRefresh() async {
    final existing = _activeRefresh;
    if (existing != null) {
      return existing;
    }
    final future = () async {
      try {
        await widget.onRefresh();
        if (mounted && widget.triggerHaptics) {
          await HapticFeedback.lightImpact();
        }
      } finally {
        _activeRefresh = null;
      }
    }();
    _activeRefresh = future;
    return future;
  }

  @override
  Widget build(BuildContext context) {
    final indicator = RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.darkSurface,
      onRefresh: _handleRefresh,
      child: widget.child,
    );

    if (!widget.isRefreshing) {
      return indicator;
    }

    return Stack(
      children: [
        indicator,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: LinearProgressIndicator(
              minHeight: 2,
              backgroundColor: Colors.transparent,
              color: AppColors.primary.withValues(alpha: 0.85),
            ),
          ),
        ),
      ],
    );
  }
}
