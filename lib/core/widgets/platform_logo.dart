import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Renders official brand logos for CodeOrbit's supported coding & developer platforms.
class PlatformLogo extends StatelessWidget {
  const PlatformLogo({
    super.key,
    required this.platform,
    this.size = 22,
    this.boxSize = 38,
    this.showContainer = true,
  });

  final String platform;
  final double size;
  final double boxSize;
  final bool showContainer;

  /// Official raster assets provided by the product owner for the 4 coding platforms.
  static String? rasterAssetPathFor(String platform) {
    return switch (platform.trim().toLowerCase()) {
      'leetcode' => 'assets/icons/platforms/leetcode.png',
      'codechef' => 'assets/icons/platforms/codechef.jpg',
      'hackerrank' => 'assets/icons/platforms/hackerrank.png',
      'codeforces' => 'assets/icons/platforms/codeforces.png',
      _ => null,
    };
  }

  /// Vector fallback asset paths (including GitHub / LinkedIn).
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
    final normalized = platform.trim().toLowerCase();
    final rasterPath = rasterAssetPathFor(normalized);
    final svgPath = assetPathFor(normalized);
    final accent = accentColorFor(normalized);

    Widget buildLogoContent() {
      if (rasterPath != null) {
        final needsLightPlate = normalized == 'codechef' ||
            normalized == 'hackerrank' ||
            normalized == 'codeforces';
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: needsLightPlate ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(size * 0.24),
          ),
          clipBehavior: Clip.antiAlias,
          padding: EdgeInsets.all(needsLightPlate ? size * 0.1 : 0),
          child: Image.asset(
            rasterPath,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: (_, __, ___) => svgPath != null
                ? SvgPicture.asset(
                    svgPath,
                    width: size,
                    height: size,
                    excludeFromSemantics: true,
                  )
                : Icon(Icons.code_rounded, size: size, color: accent),
          ),
        );
      }

      if (svgPath != null) {
        return SvgPicture.asset(
          svgPath,
          width: size,
          height: size,
          excludeFromSemantics: true,
        );
      }

      return Icon(
        Icons.code_rounded,
        size: size,
        color: accent,
      );
    }

    if (!showContainer) {
      return SizedBox(
        width: size,
        height: size,
        child: Center(child: buildLogoContent()),
      );
    }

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
      child: buildLogoContent(),
    );
  }
}
