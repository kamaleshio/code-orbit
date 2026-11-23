import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/count_up_text.dart';

class WeeklyOrbitRing extends StatelessWidget {
  const WeeklyOrbitRing({
    super.key,
    required this.currentStreak,
    required this.solvedThisWeek,
    required this.weeklyGoal,
    required this.weekDaySolves, // 7 booleans (Mon to Sun)
    this.gradientColors,
    this.size = 200,
  });

  final int currentStreak;
  final int solvedThisWeek;
  final int weeklyGoal;
  final List<bool> weekDaySolves; // Length 7 (Mon=0 .. Sun=6)
  final List<Color>? gradientColors;
  final double size;

  @override
  Widget build(BuildContext context) {
    final progress =
        weeklyGoal > 0 ? (solvedThisWeek / weeklyGoal).clamp(0.0, 1.0) : 0.0;

    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Custom Painter for ring and day satellites
            CustomPaint(
              size: Size(size, size),
              painter: _WeeklyOrbitPainter(
                progress: progress,
                weekDaySolves: weekDaySolves,
                gradientColors: gradientColors,
              ),
            ),
            // Central Content
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CountUpText(
                  target: currentStreak,
                  style: AppTypography.displayLarge.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 48,
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  currentStreak == 1 ? 'day in orbit' : 'days in orbit',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.darkTextSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.darkSurfaceHigh,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$solvedThisWeek / $weeklyGoal this week',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.darkTextTertiary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyOrbitPainter extends CustomPainter {
  _WeeklyOrbitPainter({
    required this.progress,
    required this.weekDaySolves,
    this.gradientColors,
  });

  final double progress;
  final List<bool> weekDaySolves;
  final List<Color>? gradientColors;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 16;
    final colors = (gradientColors != null && gradientColors!.length >= 2)
        ? gradientColors!
        : const [AppColors.primary, Color(0xFFFBBF24)];

    // 1. Background Track
    final trackPaint = Paint()
      ..color = AppColors.darkBorderSubtle
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0;
    canvas.drawCircle(center, radius, trackPaint);

    // 2. Active Progress Arc
    if (progress > 0) {
      final sweepAngle = 2 * math.pi * progress;
      final progressRect = Rect.fromCircle(center: center, radius: radius);
      final progressPaint = Paint()
        ..shader = SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: -math.pi / 2 + sweepAngle,
          colors: colors,
        ).createShader(progressRect)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 6.0;

      const startAngle = -math.pi / 2;
      canvas.drawArc(
        progressRect,
        startAngle,
        sweepAngle,
        false,
        progressPaint,
      );
    }

    // 3. 7 Day Satellite Dots around perimeter (Mon to Sun)
    const dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final todayWeekday = DateTime.now().weekday - 1; // 0=Mon .. 6=Sun

    for (int i = 0; i < 7; i++) {
      // Angle: start at top (-pi/2) and space evenly
      final angle = -math.pi / 2 + (i * (2 * math.pi / 7));
      final dotX = center.dx + radius * math.cos(angle);
      final dotY = center.dy + radius * math.sin(angle);
      final dotPos = Offset(dotX, dotY);

      final isSolved = i < weekDaySolves.length && weekDaySolves[i];
      final isToday = i == todayWeekday;

      // Glow if solved or today
      if (isSolved || isToday) {
        final glowColor = isSolved ? AppColors.primary : AppColors.white;
        final glowPaint = Paint()
          ..color = glowColor.withValues(alpha: 0.4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
        canvas.drawCircle(dotPos, 9, glowPaint);
      }

      // Dot background
      final dotBg = Paint()
        ..color = isSolved
            ? AppColors.primary
            : (isToday ? AppColors.white : AppColors.darkSurface)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(dotPos, 7, dotBg);

      // Dot border
      final dotBorder = Paint()
        ..color = isSolved
            ? AppColors.primary
            : (isToday ? AppColors.white : AppColors.darkBorder)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawCircle(dotPos, 7, dotBorder);

      // Inner letter label
      final textPainter = TextPainter(
        text: TextSpan(
          text: dayLabels[i],
          style: TextStyle(
            fontSize: 7.5,
            fontWeight: FontWeight.w700,
            color: isSolved ? AppColors.black : AppColors.darkTextSecondary,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(
          dotPos.dx - textPainter.width / 2,
          dotPos.dy - textPainter.height / 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WeeklyOrbitPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.weekDaySolves != weekDaySolves ||
        oldDelegate.gradientColors != gradientColors;
  }
}
