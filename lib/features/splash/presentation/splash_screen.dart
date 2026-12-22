import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:codeorbit/core/constants/figma_assets.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/features/legal/services/consent_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// Figma-exact Terminal Boot -> Binary Drift -> Tile Emergence -> Title Reveal intro.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _navTimer;
  bool _navigated = false;

  static const Duration _totalDuration = Duration(milliseconds: 2200);

  @override
  void initState() {
    super.initState();
    _warmUpFonts();
    _controller = AnimationController(
      vsync: this,
      duration: _totalDuration,
    )..forward();

    _navTimer = Timer(_totalDuration, _checkDestination);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 0.85;
      _navTimer?.cancel();
      _navTimer = Timer(const Duration(milliseconds: 300), _checkDestination);
    }
  }

  void _warmUpFonts() {
    for (final style in [
      AppTypography.displayLarge,
      AppTypography.headingMedium,
      AppTypography.bodyMedium,
      const TextStyle(fontFamily: 'IBMPlexMono', fontSize: 11),
    ]) {
      final painter = TextPainter(
        text: TextSpan(text: 'Code Orbit 0x43 0x4F', style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.dispose();
    }
  }

  Future<void> _checkDestination() async {
    if (_navigated || !mounted) return;
    _navigated = true;

    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;
    var hasAcceptedLegal = false;
    try {
      hasAcceptedLegal = await ref
          .read(consentServiceProvider)
          .hasAcceptedCurrentMandatoryPolicies();
    } catch (_) {
      hasAcceptedLegal = false;
    }
    if (!mounted) return;
    if (!hasSeenOnboarding) {
      context.go('/onboarding');
    } else if (!hasAcceptedLegal) {
      context.go('/legal/accept');
    } else {
      context.go('/dashboard');
    }
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  double _intervalValue(double start, double end,
      [Curve curve = Curves.linear]) {
    final t = ((_controller.value - start) / (end - start)).clamp(0.0, 1.0);
    return curve.transform(t);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = reduceMotion ? 0.85 : _controller.value;

            // Phases:
            // 0.00 - 0.08: Cold start / cursor ignition
            // 0.08 - 0.42: Terminal build logs & binary drift
            // 0.42 - 0.70: Terminal lift/dissolve + CO/DE OR/BIT tile emergence
            // 0.70 - 0.88: Title reveal hold
            // 0.88 - 1.00: Exit dissolve
            final exitOpacity = reduceMotion
                ? 1.0
                : 1.0 - _intervalValue(0.88, 1.00, Curves.easeInOut);

            final glowOpacity =
                reduceMotion ? 1.0 : _intervalValue(0.02, 0.36, Curves.easeOut);

            final terminalOpacity = reduceMotion
                ? 0.0
                : (t < 0.42
                    ? _intervalValue(0.03, 0.14, Curves.easeOut)
                    : 1.0 - _intervalValue(0.42, 0.62, Curves.easeOut));

            final terminalLift = reduceMotion
                ? -24.0
                : _intervalValue(0.42, 0.66, Curves.easeOut) * -28.0;

            final binaryOpacity = reduceMotion
                ? 0.18
                : _intervalValue(0.08, 0.24, Curves.easeOut) *
                    (t > 0.88
                        ? 1.0 - _intervalValue(0.88, 1.0, Curves.easeOut)
                        : 1.0);

            final brandOpacity =
                reduceMotion ? 1.0 : _intervalValue(0.46, 0.72, Curves.easeOut);
            final brandScale = reduceMotion
                ? 1.0
                : 0.78 + (0.22 * _intervalValue(0.46, 0.74, Curves.easeOut));
            final secondRowOffset = reduceMotion
                ? 0.0
                : (1.0 - _intervalValue(0.50, 0.76, Curves.easeOut)) * 12.0;

            final taglineOpacity = reduceMotion
                ? 1.0
                : _intervalValue(0.68, 0.82, Curves.easeInOut);

            final progressFraction =
                reduceMotion ? 1.0 : _intervalValue(0.06, 0.84, Curves.easeOut);

            final isReady = t >= 0.34;
            final cursorVisible = reduceMotion || (t * 16).floor().isEven;
            final driftOffset = reduceMotion ? 0.0 : -t * 140.0;

            return Opacity(
              opacity: exitOpacity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Ambient radial gold light behind terminal & title
                  Positioned.fill(
                    child: Opacity(
                      opacity: glowOpacity,
                      child: Center(
                        child: SvgPicture.asset(
                          FigmaAssets.introGlowStart,
                          width: 368,
                          height: 406,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),

                  // Drifting mono binary matrix background
                  if (binaryOpacity > 0.01)
                    Positioned.fill(
                      child: Opacity(
                        opacity: binaryOpacity,
                        child: IgnorePointer(
                          child:
                              _BinarySignalBackdrop(driftOffset: driftOffset),
                        ),
                      ),
                    ),

                  // Top & bottom INPUT / OUTPUT stream tickers
                  if (t >= 0.08)
                    Positioned(
                      top: 26,
                      left: 19,
                      right: 19,
                      child: Opacity(
                        opacity:
                            _intervalValue(0.08, 0.20, Curves.easeOut) * 0.9,
                        child: _StreamTickerBar(
                          badgeText: 'INPUT / STDIN',
                          streamText:
                              'workspace · [bin] 01000011 01001111 · >_ orbit boot --local',
                          driftOffset: driftOffset * 0.55,
                        ),
                      ),
                    ),
                  if (t >= 0.14)
                    Positioned(
                      bottom: 26,
                      left: 19,
                      right: 19,
                      child: Opacity(
                        opacity:
                            _intervalValue(0.14, 0.28, Curves.easeOut) * 0.9,
                        child: _StreamTickerBar(
                          badgeText: 'OUTPUT / STDOUT',
                          streamText: isReady
                              ? 'session ready · 0x43 0x4F 0x44 0x45 · stdout -> orbit'
                              : '0x43 0x4F 0x44 0x45 · stdout -> orbit · loading',
                          driftOffset: driftOffset * 0.65,
                        ),
                      ),
                    ),

                  // Centered terminal console (builds -> lifts -> dissolves)
                  if (terminalOpacity > 0.01)
                    Center(
                      child: Transform.translate(
                        offset: Offset(0, terminalLift),
                        child: Opacity(
                          opacity: terminalOpacity,
                          child: _TerminalBootWindow(
                            progressT: t,
                            isReady: isReady,
                            cursorVisible: cursorVisible,
                          ),
                        ),
                      ),
                    ),

                  // Centered Keycap Tile Emblem (0x43 CO DE / 0x4F OR BIT) + Tagline + Progress Rail
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (brandOpacity > 0.01)
                            Opacity(
                              opacity: brandOpacity,
                              child: Transform.scale(
                                scale: brandScale,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Row 1: 0x43 CO + DE
                                    Transform.translate(
                                      offset: const Offset(-28, 0),
                                      child: const _HexWordRow(
                                        hexLabel: '0x43',
                                        tileLetters: 'CO',
                                        suffixLetters: 'DE',
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    // Row 2: 0x4F OR + BIT
                                    Transform.translate(
                                      offset: Offset(28, secondRowOffset),
                                      child: const _HexWordRow(
                                        hexLabel: '0x4F',
                                        tileLetters: 'OR',
                                        suffixLetters: 'BIT',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            const SizedBox(height: 122),
                          const SizedBox(height: 22),
                          Opacity(
                            opacity: taglineOpacity,
                            child: Text(
                              l10n != null && l10n.localeName == 'ta'
                                  ? 'உங்கள் குறியீட்டுப் பயிற்சியை சுற்றுப்பாதையில் வையுங்கள்'
                                  : 'Keep your coding practice in orbit',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'IBMPlexMono',
                                fontFamilyFallback: const ['NotoSansTamil'],
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFFB5BDC9),
                              ),
                            ),
                          ),
                          const SizedBox(height: 26),
                          // Bottom 300px build progress rail
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 300),
                            child: Container(
                              height: 2,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: const Color(0xFF232730),
                                borderRadius: BorderRadius.circular(1),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: progressFraction.clamp(0.02, 1.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(1),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HexWordRow extends StatelessWidget {
  const _HexWordRow({
    required this.hexLabel,
    required this.tileLetters,
    required this.suffixLetters,
  });

  final String hexLabel;
  final String tileLetters;
  final String suffixLetters;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 60,
          height: 54,
          padding: const EdgeInsets.fromLTRB(7, 5, 7, 5),
          decoration: BoxDecoration(
            color: const Color(0xFF1D1A12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF8F7737),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.14),
                blurRadius: 18,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                hexLabel,
                style: const TextStyle(
                  fontFamily: 'IBMPlexMono',
                  fontSize: 8.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary,
                  height: 1.1,
                ),
              ),
              Center(
                child: Text(
                  tileLetters,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkTextPrimary,
                    height: 1.05,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 9),
        Text(
          suffixLetters,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 38,
            fontWeight: FontWeight.w700,
            color: AppColors.darkTextPrimary,
            height: 1.0,
            letterSpacing: -1.1,
          ),
        ),
      ],
    );
  }
}

class _TerminalBootWindow extends StatelessWidget {
  const _TerminalBootWindow({
    required this.progressT,
    required this.isReady,
    required this.cursorVisible,
  });

  final double progressT;
  final bool isReady;
  final bool cursorVisible;

  @override
  Widget build(BuildContext context) {
    const logs = [
      ('00.012', 'SYS', 'workspace mounted', 0.08),
      ('00.084', 'BIN', '01000011 01001111', 0.13),
      ('00.126', 'MOD', 'indexing practice modules', 0.18),
      ('00.240', 'GIT', 'loading local activity', 0.24),
      ('00.318', 'CHK', 'checksums verified', 0.30),
      ('00.496', 'UI', 'loading orbit session', 0.36),
    ];

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 300),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFF171A20).withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF282C35)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Title bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  SvgPicture.asset(FigmaAssets.introWindowDot0,
                      width: 6, height: 6),
                  const SizedBox(width: 4),
                  SvgPicture.asset(FigmaAssets.introWindowDot1,
                      width: 6, height: 6),
                  const SizedBox(width: 4),
                  SvgPicture.asset(FigmaAssets.introWindowDot1,
                      width: 6, height: 6),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'orb@local:~',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'IBMPlexMono',
                        fontSize: 10,
                        color: Color(0xFF9EA6B4),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'LOCAL  /  01',
                    style: TextStyle(
                      fontFamily: 'IBMPlexMono',
                      fontSize: 9,
                      color: Color(0xFF6F7785),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFF232730)),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Command input well
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                    decoration: BoxDecoration(
                      color: const Color(0xFF121419),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Text(
                          '> ',
                          style: TextStyle(
                            fontFamily: 'IBMPlexMono',
                            fontSize: 11,
                            color: AppColors.primary,
                          ),
                        ),
                        const Expanded(
                          child: Text(
                            'orbit boot --local',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'IBMPlexMono',
                              fontSize: 11,
                              color: AppColors.darkTextPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Opacity(
                          opacity: cursorVisible ? 1.0 : 0.18,
                          child: Container(
                            width: 6,
                            height: 12,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Log lines
                  for (final entry in logs)
                    Opacity(
                      opacity: progressT >= entry.$4 ? 1.0 : 0.0,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 44,
                              child: Text(
                                entry.$1,
                                style: const TextStyle(
                                  fontFamily: 'IBMPlexMono',
                                  fontSize: 9.5,
                                  color: Color(0xFF6F7785),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 30,
                              child: Text(
                                entry.$2,
                                style: const TextStyle(
                                  fontFamily: 'IBMPlexMono',
                                  fontSize: 9.5,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                entry.$3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'IBMPlexMono',
                                  fontSize: 10,
                                  color: Color(0xFFB3BAC6),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFF232730)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'BUILD TARGET  /  MOBILE',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'IBMPlexMono',
                        fontSize: 9,
                        color: Color(0xFF6F7785),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isReady ? 'READY' : 'BUILDING',
                    style: TextStyle(
                      fontFamily: 'IBMPlexMono',
                      fontSize: 9.5,
                      fontWeight: FontWeight.w500,
                      color:
                          isReady ? AppColors.primary : const Color(0xFF9EA6B4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StreamTickerBar extends StatelessWidget {
  const _StreamTickerBar({
    required this.badgeText,
    required this.streamText,
    required this.driftOffset,
  });

  final String badgeText;
  final String streamText;
  final double driftOffset;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      decoration: BoxDecoration(
        color: const Color(0xFF14161B).withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(6),
        border:
            Border.all(color: const Color(0xFF21252D).withValues(alpha: 0.8)),
      ),
      clipBehavior: Clip.hardEdge,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            color: const Color(0xFF14161B),
            child: Text(
              badgeText,
              style: const TextStyle(
                fontFamily: 'IBMPlexMono',
                fontSize: 8.5,
                color: Color(0xFF6E7785),
              ),
            ),
          ),
          Expanded(
            child: ClipRect(
              child: Transform.translate(
                offset: Offset(driftOffset % 160, 0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const NeverScrollableScrollPhysics(),
                  child: Text(
                    '$streamText   ·   $streamText',
                    maxLines: 1,
                    style: const TextStyle(
                      fontFamily: 'IBMPlexMono',
                      fontSize: 9,
                      color: AppColors.primary,
                    ).copyWith(color: AppColors.primary.withValues(alpha: 0.7)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BinarySignalBackdrop extends StatelessWidget {
  const _BinarySignalBackdrop({required this.driftOffset});

  final double driftOffset;

  static const List<String> _rows = [
    '1111  0100  1000  1110  0111  0100  1101  1111  1100  1011  0101  1000',
    '0010  1001  0100  0110  1110  0011  1100  0111  1011  0100  1110  1101',
    '0010  0000  0101  1010  0001  1010  0100  1111  0101  0001  1111  1011',
    '1101  1111  1000  1100  1001  1101  1110  0111  0110  1111  0000  0110',
    '1100  1011  1100  0100  0000  1000  0110  0011  1011  1000  0001  0010',
    '0010  0100  0101  1010  1111  0101  1111  1011  1000  0101  1000  0100',
    '0011  1101  1000  0110  0110  0010  0101  0001  1111  0010  1111  1001',
    '1110  1000  1001  1110  1010  0011  1101  1001  0001  0010  0111  1101',
    '0100  0111  0101  0000  0011  1100  0101  1001  0010  1101  0000  1000',
    '0001  1110  0000  0100  1100  1001  1010  0001  0101  1000  1001  0010',
    '1010  1010  1001  1100  0100  1110  0010  1001  1100  0110  1000  0111',
    '1110  0101  1110  0010  0001  0010  0010  0001  1011  0011  0111  0011',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 72),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < _rows.length; i++)
            Transform.translate(
              offset: Offset((driftOffset * (i.isEven ? 0.35 : -0.25)) % 90, 0),
              child: Text(
                '${_rows[i]}  ${_rows[i]}',
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.visible,
                style: TextStyle(
                  fontFamily: 'IBMPlexMono',
                  fontSize: 9,
                  color:
                      (i % 3 == 1 ? AppColors.primary : const Color(0xFF97A4B5))
                          .withValues(alpha: i % 3 == 1 ? 0.22 : 0.14),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
