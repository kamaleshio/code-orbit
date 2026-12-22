import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_motion.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:flutter/material.dart';

class AppCard extends StatefulWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = AppSpacing.cardPadding,
    this.margin,
    this.color,
    this.borderColor,
    this.onTap,
    this.hasGlow = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;
  final bool hasGlow;

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;
  late final Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: AppMotion.fast,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.985).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _setPressed(bool pressed) {
    if (widget.onTap == null) return;
    if (_isPressed != pressed) {
      setState(() => _isPressed = pressed);
    }
    final reduced = MotionPolicy.resolve(context).reduced;
    if (pressed && !reduced) {
      _pressController.forward();
    } else {
      _pressController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveColor = widget.color ?? AppColors.darkSurface;
    final baseBorder = widget.borderColor ?? AppColors.darkBorder;
    final effectiveBorder = _isPressed && widget.onTap != null
        ? Color.lerp(baseBorder, AppColors.primary, 0.35)!
        : baseBorder;

    final card = AnimatedContainer(
      duration: AppMotion.fast,
      curve: Curves.easeOutCubic,
      margin: widget.margin,
      decoration: BoxDecoration(
        color: effectiveColor,
        borderRadius: AppRadii.cardBorder,
        border: Border.all(color: effectiveBorder),
        boxShadow: widget.hasGlow
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: AppRadii.cardBorder,
          splashColor: AppColors.primary.withValues(alpha: 0.08),
          highlightColor: AppColors.primary.withValues(alpha: 0.04),
          onTapDown: widget.onTap != null ? (_) => _setPressed(true) : null,
          onTapUp: widget.onTap != null ? (_) => _setPressed(false) : null,
          onTapCancel: widget.onTap != null ? () => _setPressed(false) : null,
          onTap: widget.onTap,
          child: Padding(
            padding: widget.padding,
            child: widget.child,
          ),
        ),
      ),
    );

    if (widget.onTap == null) {
      return card;
    }

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) => Transform.scale(
        scale: _scaleAnimation.value,
        child: child,
      ),
      child: card,
    );
  }
}
