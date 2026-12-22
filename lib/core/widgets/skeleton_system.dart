import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:flutter/material.dart';

/// Provides a single shared shimmer animation controller across a skeleton
/// subtree so complex loading screens do not allocate dozens of independent
/// animation tickers.
class SkeletonPulseScope extends StatefulWidget {
  const SkeletonPulseScope({
    super.key,
    required this.child,
  });

  final Widget child;

  static Animation<double>? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_InheritedSkeletonPulse>()
        ?.notifier;
  }

  @override
  State<SkeletonPulseScope> createState() => _SkeletonPulseScopeState();
}

class _SkeletonPulseScopeState extends State<SkeletonPulseScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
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

  @override
  Widget build(BuildContext context) {
    return _InheritedSkeletonPulse(
      notifier: _controller,
      child: Semantics(
        label: 'Loading content',
        excludeSemantics: true,
        child: widget.child,
      ),
    );
  }
}

class _InheritedSkeletonPulse extends InheritedNotifier<Animation<double>> {
  const _InheritedSkeletonPulse({
    required Animation<double> super.notifier,
    required super.child,
  });
}

/// Core shimmer block compatible with CodeOrbit's dark space surfaces and
/// reduced-motion settings. Reuses an ancestor [SkeletonPulseScope] if present.
class SkeletonContainer extends StatefulWidget {
  const SkeletonContainer({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = AppRadii.smBorder,
  });

  final double? width;
  final double height;
  final BorderRadius borderRadius;

  @override
  State<SkeletonContainer> createState() => _SkeletonContainerState();
}

class _SkeletonContainerState extends State<SkeletonContainer>
    with SingleTickerProviderStateMixin {
  AnimationController? _localController;

  Animation<double> _resolveAnimation(BuildContext context) {
    final scoped = SkeletonPulseScope.maybeOf(context);
    if (scoped != null) {
      return scoped;
    }
    _localController ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1060),
    )..repeat();
    return _localController!;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ctrl = _localController;
    if (ctrl == null) return;
    if (MotionPolicy.resolve(context).reduced) {
      ctrl.stop();
      ctrl.value = 0.0;
    } else if (!ctrl.isAnimating) {
      ctrl.repeat();
    }
  }

  @override
  void dispose() {
    _localController?.dispose();
    super.dispose();
  }

  static double _pulseFactor(double t) {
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
    final reduced = MotionPolicy.resolve(context).reduced;
    final baseColor = isDark ? AppColors.skeletonBase : const Color(0xFFE5E7EB);
    final pulseColor =
        isDark ? AppColors.skeletonPulse : const Color(0xFFF3F4F6);

    if (reduced) {
      return Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: widget.borderRadius,
          color: baseColor,
        ),
      );
    }

    final anim = _resolveAnimation(context);
    return AnimatedBuilder(
      animation: anim,
      builder: (context, _) {
        final factor = _pulseFactor(anim.value);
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

class SkeletonText extends StatelessWidget {
  const SkeletonText({
    super.key,
    this.width = 140,
    this.height = 14,
  });

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SkeletonContainer(
      width: width,
      height: height,
      borderRadius: const BorderRadius.all(Radius.circular(6)),
    );
  }
}

class SkeletonCircle extends StatelessWidget {
  const SkeletonCircle({
    super.key,
    this.size = 40,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return SkeletonContainer(
      width: size,
      height: size,
      borderRadius: BorderRadius.all(Radius.circular(size / 2)),
    );
  }
}

class SkeletonCard extends StatelessWidget {
  const SkeletonCard({
    super.key,
    this.height = 120,
    this.child,
    this.padding = AppSpacing.cardPadding,
  });

  final double? height;
  final Widget? child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final showThirdLine = height == null || height! >= 104;
    return Container(
      constraints: height != null && child == null
          ? BoxConstraints(minHeight: height!)
          : null,
      padding: padding,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(
          color: isDark ? AppColors.darkBorderSubtle : AppColors.lightBorder,
        ),
      ),
      child: child ??
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonText(width: 140, height: 16),
              const SizedBox(height: 8),
              const SkeletonText(width: 220, height: 12),
              if (showThirdLine) ...[
                const SizedBox(height: 8),
                const SkeletonText(width: 180, height: 12),
              ],
            ],
          ),
    );
  }
}

class SkeletonListItem extends StatelessWidget {
  const SkeletonListItem({
    super.key,
    this.showAvatar = true,
    this.showTrailing = true,
  });

  final bool showAvatar;
  final bool showTrailing;

  @override
  Widget build(BuildContext context) {
    return SkeletonCard(
      height: null,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md16,
        vertical: AppSpacing.md12,
      ),
      child: Row(
        children: [
          if (showAvatar) ...[
            const SkeletonCircle(size: 38),
            const SizedBox(width: AppSpacing.md12),
          ],
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonText(width: 165, height: 15),
                SizedBox(height: 6),
                SkeletonText(width: 110, height: 11),
              ],
            ),
          ),
          if (showTrailing) ...[
            const SizedBox(width: AppSpacing.sm8),
            const SkeletonContainer(
              width: 56,
              height: 24,
              borderRadius: AppRadii.pillRadius,
            ),
          ],
        ],
      ),
    );
  }
}

class SkeletonStatistics extends StatelessWidget {
  const SkeletonStatistics({super.key});

  @override
  Widget build(BuildContext context) {
    return const SkeletonCard(
      height: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonText(width: 90, height: 12),
                    SizedBox(height: 8),
                    SkeletonText(width: 72, height: 32),
                  ],
                ),
              ),
              SkeletonCircle(size: 82),
            ],
          ),
          SizedBox(height: AppSpacing.md16),
          Row(
            children: [
              Expanded(
                child: SkeletonContainer(
                  height: 36,
                  borderRadius: AppRadii.smBorder,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: SkeletonContainer(
                  height: 36,
                  borderRadius: AppRadii.smBorder,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: SkeletonContainer(
                  height: 36,
                  borderRadius: AppRadii.smBorder,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SkeletonChart extends StatelessWidget {
  const SkeletonChart({super.key, this.height = 180});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SkeletonCard(
      height: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonText(width: 135, height: 16),
              SkeletonText(width: 58, height: 14),
            ],
          ),
          const SizedBox(height: AppSpacing.md16),
          SizedBox(
            height: height - 56,
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: SkeletonContainer(height: 52)),
                SizedBox(width: 10),
                Expanded(child: SkeletonContainer(height: 88)),
                SizedBox(width: 10),
                Expanded(child: SkeletonContainer(height: 64)),
                SizedBox(width: 10),
                Expanded(child: SkeletonContainer(height: 112)),
                SizedBox(width: 10),
                Expanded(child: SkeletonContainer(height: 76)),
                SizedBox(width: 10),
                Expanded(child: SkeletonContainer(height: 104)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SkeletonProfile extends StatelessWidget {
  const SkeletonProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return const SkeletonCard(
      height: null,
      child: Row(
        children: [
          SkeletonCircle(size: 64),
          SizedBox(width: AppSpacing.md16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonText(width: 140, height: 20),
                SizedBox(height: 8),
                SkeletonText(width: 190, height: 13),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SkeletonDashboard extends StatelessWidget {
  const SkeletonDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonPulseScope(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg20,
          vertical: AppSpacing.md16,
        ),
        children: const [
          SkeletonText(width: 200, height: 30),
          SizedBox(height: 8),
          SkeletonText(width: 135, height: 16),
          SizedBox(height: AppSpacing.md16),
          SkeletonStatistics(),
          SizedBox(height: AppSpacing.md12),
          SkeletonChart(height: 160),
          SizedBox(height: AppSpacing.md12),
          SkeletonListItem(),
          SizedBox(height: AppSpacing.sm8),
          SkeletonListItem(),
        ],
      ),
    );
  }
}

class ConnectedAccountsSkeleton extends StatelessWidget {
  const ConnectedAccountsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonPulseScope(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: AppSpacing.pagePadding,
        children: const [
          SkeletonListItem(),
          SizedBox(height: AppSpacing.md16),
          SkeletonCard(height: 136),
          SizedBox(height: AppSpacing.md16),
          SkeletonCard(height: 120),
        ],
      ),
    );
  }
}

class RecentlyDeletedSkeleton extends StatelessWidget {
  const RecentlyDeletedSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonPulseScope(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: AppSpacing.pagePadding,
        children: const [
          SkeletonListItem(showAvatar: false),
          SizedBox(height: AppSpacing.md12),
          SkeletonListItem(showAvatar: false),
          SizedBox(height: AppSpacing.md12),
          SkeletonListItem(showAvatar: false),
        ],
      ),
    );
  }
}

class DiagnosticsSkeleton extends StatelessWidget {
  const DiagnosticsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonPulseScope(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: AppSpacing.pagePadding,
        children: const [
          SkeletonStatistics(),
          SizedBox(height: AppSpacing.md16),
          SkeletonCard(height: 150),
          SizedBox(height: AppSpacing.md16),
          SkeletonCard(height: 120),
        ],
      ),
    );
  }
}
