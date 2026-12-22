import 'dart:async';

import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum AppButtonVariant {
  primary,
  outlined,
  text,
  secondary,
  outline,
  ghost,
  danger,
}

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.onPressedAsync,
    this.icon,
    this.customIcon,
    this.isLoading = false,
    this.isSuccess = false,
    this.variant = AppButtonVariant.primary,
    this.isFullWidth = true,
    this.minWidth,
    this.height = 48.0,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.padding,
    this.textStyle,
    this.debounceDuration = const Duration(milliseconds: 350),
    this.showSuccessBrieflyOnAsync = true,
    this.loadingSpinnerColor,
  });

  final String text;
  final VoidCallback? onPressed;
  final Future<void> Function()? onPressedAsync;
  final IconData? icon;
  final Widget? customIcon;
  final bool isLoading;
  final bool isSuccess;
  final AppButtonVariant variant;
  final bool isFullWidth;
  final double? minWidth;
  final double height;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;
  final TextStyle? textStyle;
  final Duration debounceDuration;
  final bool showSuccessBrieflyOnAsync;
  final Color? loadingSpinnerColor;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleController;
  late final Animation<double> _scaleAnimation;

  bool _isAsyncRunning = false;
  bool _showingSuccess = false;
  DateTime _lastTapAt = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _successTimer;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _successTimer?.cancel();
    _scaleController.dispose();
    super.dispose();
  }

  bool get _effectiveLoading => widget.isLoading || _isAsyncRunning;
  bool get _effectiveSuccess => widget.isSuccess || _showingSuccess;
  bool get _hasAction =>
      widget.onPressed != null || widget.onPressedAsync != null;
  bool get _isInteractive => _hasAction && !_effectiveLoading;

  void _onTapDown(TapDownDetails _) {
    if (_isInteractive && !MotionPolicy.resolve(context).reduced) {
      _scaleController.forward();
    }
  }

  void _onTapUp(TapUpDetails _) {
    _scaleController.reverse();
  }

  void _onTapCancel() {
    _scaleController.reverse();
  }

  Future<void> _handleTap() async {
    if (!_isInteractive) return;
    final now = DateTime.now();
    if (now.difference(_lastTapAt) < widget.debounceDuration) {
      return;
    }
    _lastTapAt = now;

    if (widget.onPressedAsync != null) {
      if (!mounted) return;
      _successTimer?.cancel();
      setState(() {
        _isAsyncRunning = true;
        _showingSuccess = false;
      });
      try {
        await widget.onPressedAsync!();
        if (!mounted) return;
        unawaited(HapticFeedback.selectionClick());
        setState(() {
          _isAsyncRunning = false;
          _showingSuccess = widget.showSuccessBrieflyOnAsync;
        });
        if (widget.showSuccessBrieflyOnAsync) {
          _successTimer = Timer(const Duration(milliseconds: 750), () {
            if (mounted) {
              setState(() => _showingSuccess = false);
            }
          });
        }
      } catch (_) {
        if (mounted) {
          setState(() {
            _isAsyncRunning = false;
            _showingSuccess = false;
          });
        }
        rethrow;
      }
    } else {
      widget.onPressed?.call();
    }
  }

  Widget _buildRow({
    required Color fgColor,
    required bool showSpinner,
    required bool showCheck,
  }) {
    final effectiveTextStyle =
        (widget.textStyle ?? AppTypography.labelLarge).copyWith(
      color: fgColor,
    );

    Widget? leading;
    double leadingGap = 6.0;
    var balanceHorizontalPadding = false;

    if (showSpinner) {
      leading = SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            widget.loadingSpinnerColor ?? fgColor,
          ),
        ),
      );
      leadingGap = 8.0; // 16 + 8 = 24px
    } else if (showCheck) {
      leading = SizedBox(
        width: 18,
        height: 18,
        child: Icon(Icons.check_rounded, size: 18, color: fgColor),
      );
      leadingGap = 6.0; // 18 + 6 = 24px
    } else if (widget.customIcon != null) {
      leading = widget.customIcon;
      leadingGap = 6.0;
    } else if (widget.icon != null) {
      leading = SizedBox(
        width: 18,
        height: 18,
        child: Icon(widget.icon, size: 18, color: fgColor),
      );
      leadingGap = 6.0; // 18 + 6 = 24px
    } else if (!widget.isFullWidth) {
      // Reserve 24px symmetrically (12 left + 12 right) so transitioning
      // idle -> loading -> success never changes intrinsic button width
      // and never duplicates Text/Spinner widgets in the widget tree.
      balanceHorizontalPadding = true;
    }

    return Row(
      mainAxisSize: widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leading != null) ...[
          leading,
          SizedBox(width: leadingGap),
        ] else if (balanceHorizontalPadding) ...[
          const SizedBox(width: 12),
        ],
        Flexible(
          child: Text(
            widget.text,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: effectiveTextStyle,
          ),
        ),
        if (balanceHorizontalPadding) const SizedBox(width: 12),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = _hasAction;
    final effectiveHeight = widget.height < 48.0 ? 48.0 : widget.height;
    final radius = widget.borderRadius ?? AppRadii.inputBorder;

    Color backgroundColor;
    Color foregroundColor;
    BorderSide borderSide = BorderSide.none;

    switch (widget.variant) {
      case AppButtonVariant.primary:
        backgroundColor = widget.backgroundColor ??
            (isEnabled ? AppColors.primary : AppColors.darkSurfaceHigh);
        foregroundColor = widget.foregroundColor ??
            (isEnabled ? AppColors.black : AppColors.darkTextTertiary);
      case AppButtonVariant.secondary:
        backgroundColor = widget.backgroundColor ?? AppColors.darkSurfaceHigh;
        foregroundColor = widget.foregroundColor ??
            (isEnabled ? AppColors.white : AppColors.darkTextTertiary);
      case AppButtonVariant.outlined:
      case AppButtonVariant.outline:
        backgroundColor = widget.backgroundColor ?? Colors.transparent;
        foregroundColor = widget.foregroundColor ??
            (isEnabled ? AppColors.white : AppColors.darkTextTertiary);
        final resolvedBorderColor = widget.borderColor ??
            (isEnabled
                ? AppColors.darkBorder
                : AppColors.darkBorder.withValues(alpha: 0.5));
        borderSide = BorderSide(color: resolvedBorderColor);
      case AppButtonVariant.text:
      case AppButtonVariant.ghost:
        backgroundColor = widget.backgroundColor ?? Colors.transparent;
        foregroundColor = widget.foregroundColor ??
            (isEnabled ? AppColors.primary : AppColors.darkTextTertiary);
      case AppButtonVariant.danger:
        backgroundColor = widget.backgroundColor ??
            (isEnabled ? AppColors.error : AppColors.darkSurfaceHigh);
        foregroundColor = widget.foregroundColor ?? AppColors.white;
    }

    final Widget buttonContent = _buildRow(
      fgColor: foregroundColor,
      showSpinner: _effectiveLoading,
      showCheck: !_effectiveLoading && _effectiveSuccess,
    );

    return AnimatedOpacity(
      opacity: (!isEnabled && !_effectiveLoading) ? 0.48 : 1.0,
      duration: const Duration(milliseconds: 140),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: widget.minWidth ??
                (widget.isFullWidth ? double.infinity : 48.0),
            minHeight: effectiveHeight,
          ),
          child: SizedBox(
            width: widget.isFullWidth ? double.infinity : null,
            height: effectiveHeight,
            child: Material(
              color: backgroundColor,
              shape: RoundedRectangleBorder(
                borderRadius: radius,
                side: borderSide,
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                borderRadius: radius,
                splashColor: foregroundColor.withValues(alpha: 0.16),
                highlightColor: foregroundColor.withValues(alpha: 0.08),
                onTapDown: _isInteractive ? _onTapDown : null,
                onTapUp: _isInteractive ? _onTapUp : null,
                onTapCancel: _onTapCancel,
                onTap: _isInteractive ? _handleTap : null,
                child: Padding(
                  padding: widget.padding ??
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md12),
                  child: Center(
                    widthFactor: widget.isFullWidth ? null : 1.0,
                    child: buttonContent,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Reusable responsive touch wrapper for cards and custom action surfaces.
/// Provides scale-0.97 press animation, InkWell ripple, >= 48dp touch target,
/// light haptics, and rapid-tap debouncing without changing surface design.
class AppTapSurface extends StatefulWidget {
  const AppTapSurface({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius,
    this.minHeight = 48.0,
    this.minWidth = 48.0,
    this.debounceDuration = const Duration(milliseconds: 300),
    this.isDisabled = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final double minHeight;
  final double minWidth;
  final Duration debounceDuration;
  final bool isDisabled;

  @override
  State<AppTapSurface> createState() => _AppTapSurfaceState();
}

class _AppTapSurfaceState extends State<AppTapSurface>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleController;
  late final Animation<double> _scaleAnimation;
  DateTime _lastTapAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.isDisabled || widget.onTap == null) return;
    final now = DateTime.now();
    if (now.difference(_lastTapAt) < widget.debounceDuration) return;
    _lastTapAt = now;
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !widget.isDisabled && widget.onTap != null;
    final radius = widget.borderRadius ?? BorderRadius.circular(14);

    return AnimatedOpacity(
      opacity: widget.isDisabled ? 0.5 : 1.0,
      duration: const Duration(milliseconds: 140),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: widget.minWidth,
            minHeight: widget.minHeight,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              borderRadius: radius,
              splashColor: AppColors.primary.withValues(alpha: 0.14),
              highlightColor: AppColors.primary.withValues(alpha: 0.06),
              onTapDown: enabled && !MotionPolicy.resolve(context).reduced
                  ? (_) => _scaleController.forward()
                  : null,
              onTapUp: enabled ? (_) => _scaleController.reverse() : null,
              onTapCancel: () => _scaleController.reverse(),
              onTap: enabled ? _handleTap : null,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
