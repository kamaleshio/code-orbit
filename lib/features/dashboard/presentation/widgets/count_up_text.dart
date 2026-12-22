import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:flutter/material.dart';

class CountUpText extends StatelessWidget {
  const CountUpText({
    super.key,
    required this.target,
    required this.style,
    this.duration = const Duration(milliseconds: 900),
    this.suffix = '',
  });

  final int target;
  final TextStyle style;
  final Duration duration;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    if (MotionPolicy.resolve(context).reduced ||
        MediaQuery.disableAnimationsOf(context)) {
      return Text('$target$suffix', style: style);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: target.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Text(
          '${value.round()}$suffix',
          style: style,
        );
      },
    );
  }
}
