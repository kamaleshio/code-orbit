import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/widgets/orbit_logo.dart';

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
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return OrbitLogo(
                size: widget.size,
                progress: 1.0,
                dotAngle: _controller.value * 2 * math.pi,
              );
            },
          ),
          if (widget.message != null) ...[
            const SizedBox(height: 12),
            Text(
              widget.message!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.darkTextSecondary,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}
