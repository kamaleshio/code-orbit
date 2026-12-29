import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:codeorbit/features/stones/presentation/widgets/singularity_avatar_frame.dart';

/// Top header bar featuring the Code Orbit brand wordmark and coding streak indicator.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    required this.currentStreak,
    this.onTapStreak,
    this.singularityActive = false,
    this.reduceMotion = false,
  });

  final int currentStreak;
  final VoidCallback? onTapStreak;
  final bool singularityActive;
  final bool reduceMotion;

  static const Color _orbitSymbolBg = Color(0xFF2B2818);
  static const Color _streakPillBg = Color(0xFF252318);
  static const Color _streakPillBorder = Color(0xFF423A1E);
  static const Color _wordmarkColor = Color(0xFFF6F6F3);
  static const Color _streakTextColor = Color(0xFFFFD75F);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brandText = l10n?.appTitle ?? 'Code Orbit';
    final dayLabel = currentStreak == 1 ? 'Day' : 'Days';
    final streakText = '$currentStreak $dayLabel';
    final streakSemantic = l10n?.streakIndicatorLabel(currentStreak) ??
        '$currentStreak Day Coding Streak. Open Insights';

    return SafeArea(
      bottom: false,
      child: Padding(
        // Figma 46:142: pt-[10px] pb-[13px] px-[20px]
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 13),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Figma 46:143: Code Orbit wordmark (gap-[9px])
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Figma 46:144: Orbit symbol (bg-[#2b2818], p-[5px], rounded-[9px])
                  SingularityAvatarFrame(
                    active: singularityActive,
                    reduceMotion: reduceMotion,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: _orbitSymbolBg,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      // Figma 46:145: Code and orbit (size-[23px])
                      child: SvgPicture.asset(
                        'assets/icons/code_and_orbit.svg',
                        width: 23,
                        height: 23,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  // Figma 46:147: Code Orbit (Inter Bold 19px, leading 23px, #F6F6F3)
                  Flexible(
                    child: Text(
                      brandText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        fontVariations: [FontVariation('wght', 700)],
                        height: 23 / 19,
                        color: _wordmarkColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Coding streak pill indicator
            Semantics(
              button: onTapStreak != null,
              label: streakSemantic,
              child: GestureDetector(
                onTap: onTapStreak,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _streakPillBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _streakPillBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 15,
                        color: _streakTextColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        streakText,
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          fontVariations: [FontVariation('wght', 600)],
                          height: 16 / 12,
                          color: _streakTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
