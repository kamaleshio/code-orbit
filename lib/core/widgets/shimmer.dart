import 'package:flutter/material.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';

/// Figma-aligned skeleton pulse placeholder (`#333944` <-> `#404755`).
/// Respects `MediaQuery.disableAnimationsOf(context)`.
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
    // Figma Skeleton loading <-> Skeleton pulse cycle:
    // 420ms ease-in-out up, ~300ms hold, 340ms ease-out down (~1060ms total).
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1060),
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MotionPolicy.resolve(context).reduced) {
      _controller.stop();
      _controller.value = 0.0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _pulseFactor(double t) {
    // 0..0.396 (420ms): easeInOut 0 -> 1
    // 0.396..0.679 (300ms): hold 1
    // 0.679..1.0 (340ms): easeOut 1 -> 0
    if (t < 0.396) {
      return Curves.easeInOut.transform((t / 0.396).clamp(0.0, 1.0));
    }
    if (t < 0.679) {
      return 1.0;
    }
    return 1.0 -
        Curves.easeOut.transform(((t - 0.679) / 0.321).clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final baseColor = isDark ? AppColors.skeletonBase : const Color(0xFFE5E7EB);
    final pulseColor =
        isDark ? AppColors.skeletonPulse : const Color(0xFFF3F4F6);

    if (reduceMotion) {
      return Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: widget.borderRadius,
          color: baseColor,
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final factor = _pulseFactor(_controller.value);
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            color: Color.lerp(baseColor, pulseColor, factor),
          ),
        );
      },
    );
  }
}

/// Alias for semantic clarity when writing Figma pulse skeletons.
typedef SkeletonPulseBox = ShimmerBox;

class ActivityCardSkeleton extends StatelessWidget {
  const ActivityCardSkeleton({super.key});

  /// Must match actual ActivityListTile height to avoid layout shift.
  static const double targetHeight = 84;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: targetHeight,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          border: Border.all(
            color: isDark ? const Color(0xFF2B303A) : AppColors.lightBorder,
          ),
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
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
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

class DashboardMetricSkeleton extends StatelessWidget {
  const DashboardMetricSkeleton({super.key});

  static const double targetHeight = 190;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: targetHeight,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: const BorderRadius.all(Radius.circular(18)),
          border: Border.all(
            color: isDark ? const Color(0xFF2B303A) : AppColors.lightBorder,
          ),
        ),
        child: const Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(width: 120, height: 14),
                  SizedBox(height: AppSpacing.sm8),
                  ShimmerBox(width: 80, height: 38),
                  SizedBox(height: AppSpacing.sm8),
                  ShimmerBox(width: 150, height: 14),
                ],
              ),
            ),
            ShimmerBox(
              width: 110,
              height: 110,
              borderRadius: BorderRadius.all(Radius.circular(55)),
            ),
          ],
        ),
      ),
    );
  }
}

class MilestonesSkeleton extends StatelessWidget {
  const MilestonesSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.all(Radius.circular(18)),
        border: Border.all(
          color: isDark ? const Color(0xFF2B303A) : AppColors.lightBorder,
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: 140, height: 18),
          SizedBox(height: AppSpacing.md16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  ShimmerBox(
                    width: 52,
                    height: 52,
                    borderRadius: BorderRadius.all(Radius.circular(26)),
                  ),
                  SizedBox(height: 6),
                  ShimmerBox(width: 24, height: 12),
                  SizedBox(height: 4),
                  ShimmerBox(width: 60, height: 10),
                ],
              ),
              Column(
                children: [
                  ShimmerBox(
                    width: 52,
                    height: 52,
                    borderRadius: BorderRadius.all(Radius.circular(26)),
                  ),
                  SizedBox(height: 6),
                  ShimmerBox(width: 24, height: 12),
                  SizedBox(height: 4),
                  ShimmerBox(width: 60, height: 10),
                ],
              ),
              Column(
                children: [
                  ShimmerBox(
                    width: 52,
                    height: 52,
                    borderRadius: BorderRadius.all(Radius.circular(26)),
                  ),
                  SizedBox(height: 6),
                  ShimmerBox(width: 24, height: 12),
                  SizedBox(height: 4),
                  ShimmerBox(width: 60, height: 10),
                ],
              ),
              Column(
                children: [
                  ShimmerBox(
                    width: 52,
                    height: 52,
                    borderRadius: BorderRadius.all(Radius.circular(26)),
                  ),
                  SizedBox(height: 6),
                  ShimmerBox(width: 24, height: 12),
                  SizedBox(height: 4),
                  ShimmerBox(width: 60, height: 10),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ChartCardSkeleton extends StatelessWidget {
  const ChartCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 240,
      padding: const EdgeInsets.all(AppSpacing.md16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.all(Radius.circular(18)),
        border: Border.all(
          color: isDark ? const Color(0xFF2B303A) : AppColors.lightBorder,
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ShimmerBox(width: 150, height: 18),
              ShimmerBox(width: 60, height: 14),
            ],
          ),
          SizedBox(height: AppSpacing.md16),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ShimmerBox(width: 28, height: 60),
                ShimmerBox(width: 28, height: 110),
                ShimmerBox(width: 28, height: 80),
                ShimmerBox(width: 28, height: 140),
                ShimmerBox(width: 28, height: 95),
                ShimmerBox(width: 28, height: 120),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardFullSkeleton extends StatelessWidget {
  const DashboardFullSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg20,
        vertical: AppSpacing.md16,
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: 200, height: 34),
          SizedBox(height: 8),
          ShimmerBox(width: 140, height: 28),
          SizedBox(height: 16),
          ShimmerBox(
            width: double.infinity,
            height: 48,
            borderRadius: AppRadii.mdBorder,
          ),
          SizedBox(height: AppSpacing.md16),
          DashboardMetricSkeleton(),
          SizedBox(height: AppSpacing.md12),
          Row(
            children: [
              Expanded(
                child: ShimmerBox(
                  width: double.infinity,
                  height: 80,
                  borderRadius: AppRadii.cardRadius,
                ),
              ),
              SizedBox(width: AppSpacing.md12),
              Expanded(
                child: ShimmerBox(
                  width: double.infinity,
                  height: 80,
                  borderRadius: AppRadii.cardRadius,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md16),
          ShimmerBox(
            width: double.infinity,
            height: 88,
            borderRadius: AppRadii.cardRadius,
          ),
          SizedBox(height: AppSpacing.md16),
          ActivityCardSkeleton(),
          SizedBox(height: AppSpacing.sm8),
          ActivityCardSkeleton(),
        ],
      ),
    );
  }
}

class InsightsFullSkeleton extends StatelessWidget {
  const InsightsFullSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg20,
        vertical: AppSpacing.md16,
      ),
      children: const [
        ShimmerBox(width: 130, height: 34),
        SizedBox(height: 8),
        ShimmerBox(width: 220, height: 14),
        SizedBox(height: AppSpacing.lg20),
        ChartCardSkeleton(),
        SizedBox(height: AppSpacing.md16),
        ShimmerBox(
          width: double.infinity,
          height: 140,
          borderRadius: AppRadii.cardRadius,
        ),
        SizedBox(height: AppSpacing.md16),
        MilestonesSkeleton(),
      ],
    );
  }
}

/// Figma `History / Skeleton loading` & `Skeleton pulse`.
class HistoryFullSkeleton extends StatelessWidget {
  const HistoryFullSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg20,
        vertical: AppSpacing.md16,
      ),
      children: [
        const ShimmerBox(
          width: 104,
          height: 12,
          borderRadius: BorderRadius.all(Radius.circular(6)),
        ),
        const SizedBox(height: 10),
        _HistoryGroupSkeletonCard(isDark: isDark),
        const SizedBox(height: 15),
        const ShimmerBox(
          width: 104,
          height: 12,
          borderRadius: BorderRadius.all(Radius.circular(6)),
        ),
        const SizedBox(height: 10),
        _HistoryGroupSkeletonCard(isDark: isDark),
      ],
    );
  }
}

class _HistoryGroupSkeletonCard extends StatelessWidget {
  const _HistoryGroupSkeletonCard({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(
          color: isDark ? const Color(0xFF2B303A) : AppColors.lightBorder,
        ),
      ),
      child: const Column(
        children: [
          _HistoryRowSkeleton(titleWidth: 120),
          SizedBox(height: 25),
          _HistoryRowSkeleton(titleWidth: 138),
          SizedBox(height: 25),
          _HistoryRowSkeleton(titleWidth: 156),
        ],
      ),
    );
  }
}

class _HistoryRowSkeleton extends StatelessWidget {
  const _HistoryRowSkeleton({this.titleWidth = 138});

  final double titleWidth;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const ShimmerBox(
          width: 27,
          height: 27,
          borderRadius: BorderRadius.all(Radius.circular(7)),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerBox(
                width: titleWidth,
                height: 10,
                borderRadius: const BorderRadius.all(Radius.circular(5)),
              ),
              const SizedBox(height: 8),
              const ShimmerBox(
                width: 88,
                height: 7,
                borderRadius: BorderRadius.all(Radius.circular(3.5)),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        const ShimmerBox(
          width: 37,
          height: 8,
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
      ],
    );
  }
}

/// Figma Collection skeleton pulse card group.
class CollectionFullSkeleton extends StatelessWidget {
  const CollectionFullSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg20,
        vertical: AppSpacing.md16,
      ),
      children: const [
        ShimmerBox(
          width: double.infinity,
          height: 112,
          borderRadius: AppRadii.cardRadius,
        ),
        SizedBox(height: 16),
        ShimmerBox(
          width: double.infinity,
          height: 92,
          borderRadius: AppRadii.cardRadius,
        ),
        SizedBox(height: 12),
        ShimmerBox(
          width: double.infinity,
          height: 92,
          borderRadius: AppRadii.cardRadius,
        ),
      ],
    );
  }
}

/// Figma Settings skeleton pulse layout.
class SettingsFullSkeleton extends StatelessWidget {
  const SettingsFullSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg20,
        vertical: AppSpacing.md16,
      ),
      children: const [
        Row(
          children: [
            ShimmerBox(
              width: 78,
              height: 78,
              borderRadius: BorderRadius.all(Radius.circular(39)),
            ),
            SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 130, height: 26),
                SizedBox(height: 6),
                ShimmerBox(width: 80, height: 14),
              ],
            ),
          ],
        ),
        SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: ShimmerBox(
                width: double.infinity,
                height: 100,
                borderRadius: AppRadii.cardRadius,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: ShimmerBox(
                width: double.infinity,
                height: 100,
                borderRadius: AppRadii.cardRadius,
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        ShimmerBox(
          width: double.infinity,
          height: 160,
          borderRadius: AppRadii.cardRadius,
        ),
      ],
    );
  }
}
