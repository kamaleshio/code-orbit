import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

class ShimmerBox extends StatefulWidget {
  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = AppRadii.smBorder,
  });

  final double width;
  final double height;
  final BorderRadius borderRadius;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              stops: [
                (_controller.value - 0.3).clamp(0.0, 1.0),
                _controller.value.clamp(0.0, 1.0),
                (_controller.value + 0.3).clamp(0.0, 1.0),
              ],
              colors: const [
                AppColors.darkSurfaceHigh,
                AppColors.darkBorder,
                AppColors.darkSurfaceHigh,
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Exact-height skeleton for an activity card (avoids CLS during fetch).
class ActivityCardSkeleton extends StatelessWidget {
  const ActivityCardSkeleton({super.key});

  /// Exact height matching ActivityListTile (84 px).
  static const double targetHeight = 84;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: targetHeight,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md12),
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: AppRadii.cardRadius,
          border: Border.all(color: AppColors.darkBorderSubtle),
        ),
        child: const Row(
          children: [
            ShimmerBox(
              width: 44,
              height: 44,
              borderRadius: AppRadii.smBorder,
            ),
            SizedBox(width: AppSpacing.md12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ShimmerBox(width: 140, height: 16),
                  SizedBox(height: AppSpacing.xs4),
                  ShimmerBox(width: 200, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Exact-height skeleton for the dashboard streak & orbit card (190 px).
class DashboardMetricSkeleton extends StatelessWidget {
  const DashboardMetricSkeleton({super.key});

  static const double targetHeight = 190;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: targetHeight,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md16),
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: AppRadii.cardRadius,
          border: Border.all(color: AppColors.darkBorderSubtle),
        ),
        child: const Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ShimmerBox(width: 120, height: 14),
                  SizedBox(height: AppSpacing.sm8),
                  ShimmerBox(width: 80, height: 32),
                  SizedBox(height: AppSpacing.sm8),
                  ShimmerBox(width: 140, height: 14),
                ],
              ),
            ),
            ShimmerBox(
              width: 130,
              height: 130,
              borderRadius: BorderRadius.all(Radius.circular(65)),
            ),
          ],
        ),
      ),
    );
  }
}
