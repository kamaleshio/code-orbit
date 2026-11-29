import 'dart:math' as math;
import 'dart:ui';

import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:flutter_test/flutter_test.dart';

double _channelLuminance(double normalized) {
  if (normalized <= 0.03928) {
    return normalized / 12.92;
  }
  return math.pow((normalized + 0.055) / 1.055, 2.4).toDouble();
}

double _relativeLuminance(Color color) {
  final r = _channelLuminance(color.r);
  final g = _channelLuminance(color.g);
  final b = _channelLuminance(color.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double _contrastRatio(Color a, Color b) {
  final lumA = _relativeLuminance(a);
  final lumB = _relativeLuminance(b);
  final lighter = math.max(lumA, lumB);
  final darker = math.min(lumA, lumB);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('WCAG AA contrast and readable label sizing', () {
    test('dark theme text colors meet WCAG AA (>= 4.5:1) on all dark surfaces',
        () {
      const darkSurfaces = [
        AppColors.darkBackground,
        AppColors.darkSurface,
        AppColors.darkSurfaceMedium,
        AppColors.darkSurfaceHigh,
      ];
      const textColors = [
        AppColors.darkTextPrimary,
        AppColors.darkTextSecondary,
        AppColors.darkTextTertiary,
      ];

      for (final fg in textColors) {
        for (final bg in darkSurfaces) {
          expect(
            _contrastRatio(fg, bg),
            greaterThanOrEqualTo(4.5),
            reason:
                'Expected foreground $fg on background $bg to meet WCAG AA 4.5:1',
          );
        }
      }
    });

    test('small label and monospace typography styles are at least 12sp', () {
      expect(AppTypography.codeSmall.fontSize, greaterThanOrEqualTo(12));
      expect(AppTypography.labelSmall.fontSize, greaterThanOrEqualTo(12));
      expect(AppTypography.labelMedium.fontSize, greaterThanOrEqualTo(12));
      expect(AppTypography.bodySmall.fontSize, greaterThanOrEqualTo(12));
    });
  });
}
