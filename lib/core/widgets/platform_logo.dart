import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Renders authentic vector brand marks for supported coding & developer platforms.
class PlatformLogo extends StatelessWidget {
  const PlatformLogo({
    super.key,
    required this.platform,
    this.size = 20,
    this.boxSize = 38,
  });

  final String platform;
  final double size;
  final double boxSize;

  static String? assetPathFor(String platform) {
    return switch (platform.trim().toLowerCase()) {
      'leetcode' => 'assets/icons/platforms/leetcode.svg',
      'codechef' => 'assets/icons/platforms/codechef.svg',
      'hackerrank' => 'assets/icons/platforms/hackerrank.svg',
      'codeforces' => 'assets/icons/platforms/codeforces.svg',
      'github' => 'assets/icons/platforms/github.svg',
      'linkedin' => 'assets/icons/platforms/linkedin.svg',
      _ => null,
    };
  }

  static Color accentColorFor(String platform) {
    return switch (platform.trim().toLowerCase()) {
      'leetcode' => AppColors.leetCode,
      'codechef' => AppColors.codeChef,
      'hackerrank' => AppColors.hackerRank,
      'codeforces' => AppColors.codeforces,
      'github' => AppColors.darkTextPrimary,
      'linkedin' => const Color(0xFF0A66C2),
      _ => AppColors.primary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final assetPath = assetPathFor(platform);
    final accent = accentColorFor(platform);

    return Container(
      width: boxSize,
      height: boxSize,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: accent.withValues(alpha: 0.28),
        ),
      ),
      alignment: Alignment.center,
      child: assetPath != null
          ? SvgPicture.asset(
              assetPath,
              width: size,
              height: size,
              excludeFromSemantics: true,
            )
          : Icon(
              Icons.code_rounded,
              size: size,
              color: accent,
            ),
    );
  }
}
