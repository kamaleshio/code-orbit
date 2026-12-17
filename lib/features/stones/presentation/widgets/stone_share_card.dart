import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/orbit_logo.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/widgets/exo_hand_widget.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Pure shareable Exo-Hand card widget containing ONLY public visual state:
/// canonical [ExoHandWidget] with equipped sockets, stone/badge title,
/// unlock date, Code Orbit branding, and optional display name.
///
/// Uses fixed logical dimensions `360 x 450` (captures cleanly to `1080 x 1350`
/// at `pixelRatio: 3.0`) with an opaque dark canvas and zero corner clipping.
class StoneShareCard extends StatelessWidget {
  const StoneShareCard({
    required this.snapshot,
    required this.achievementTitle,
    this.achievedAt,
    this.displayName,
    this.accentColor = AppColors.primary,
    this.animationPhase = 0.25,
    super.key,
  });

  static const Size logicalCanvasSize = Size(360, 450);

  final ReconciledStonesSnapshot snapshot;
  final String achievementTitle;
  final DateTime? achievedAt;
  final String? displayName;
  final Color accentColor;
  final double animationPhase;

  @override
  Widget build(BuildContext context) {
    final equippedIds = <StoneId>{
      for (final entry in snapshot.stones.entries)
        if (entry.value.isEquipped) entry.key,
    };
    final trimmedName = (displayName ?? '').trim();
    final dateText = achievedAt != null
        ? DateFormat.yMMMd().format(achievedAt!.toLocal())
        : null;

    return Container(
      width: logicalCanvasSize.width,
      height: logicalCanvasSize.height,
      color: const Color(0xFF070A12),
      padding: const EdgeInsets.all(10),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg20),
        decoration: BoxDecoration(
          color: const Color(0xFF070A12),
          borderRadius: AppRadii.cardRadius,
          border: Border.all(
            color: accentColor.withValues(alpha: 0.6),
            width: 1.5,
          ),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0B1120),
              Color(0xFF070A12),
              Color(0xFF101325),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const OrbitLogo(size: 28),
                const SizedBox(width: AppSpacing.sm8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CODE ORBIT',
                        style: AppTypography.labelSmall.copyWith(
                          fontSize: 12,
                          color: AppColors.primary,
                          letterSpacing: 1.3,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Exo-Hand Telemetry',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 12,
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (trimmedName.isNotEmpty)
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.darkSurface,
                        borderRadius: AppRadii.fullBorder,
                        border: Border.all(color: AppColors.darkBorderSubtle),
                      ),
                      child: Text(
                        trimmedName,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSmall.copyWith(
                          fontSize: 12,
                          color: AppColors.darkTextPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(
              width: 300,
              height: 230,
              child: ExoHandWidget(
                equippedStones: equippedIds,
                stoneStates: snapshot.stones,
                motionPolicy: const MotionPolicy(reduced: true),
                animationPhase: animationPhase,
                coreFusionProgress:
                    snapshot.deployCompletedAt != null ? 0.85 : 0.0,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  achievementTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTypography.headingMedium.copyWith(
                    color: AppColors.darkTextPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs4),
                Text(
                  dateText != null
                      ? '${equippedIds.length} / 6 Stones · $dateText'
                      : '${equippedIds.length} / 6 Stones slotted',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12,
                    color: accentColor,
                    fontWeight: FontWeight.w600,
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

/// Captures a [RepaintBoundary] keyed widget or an offscreen [StoneShareCard]
/// widget tree to deterministic high-resolution PNG bytes (`1080x1350` at
/// `pixelRatio: 3.0`) after preloading bundled app fonts.
class StoneShareExporter {
  const StoneShareExporter._();

  static bool _fontsPreloaded = false;

  static Future<void> preloadBundledFonts() async {
    if (_fontsPreloaded) return;
    const fontFamilies = <String, List<String>>{
      'Inter': [
        'assets/fonts/Inter-Regular.ttf',
        'assets/fonts/Inter-Medium.ttf',
        'assets/fonts/Inter-SemiBold.ttf',
        'assets/fonts/Inter-Bold.ttf',
      ],
      'SpaceGrotesk': ['assets/fonts/SpaceGrotesk.ttf'],
      'IBMPlexMono': ['assets/fonts/IBMPlexMono-Medium.ttf'],
      'JetBrainsMono': ['assets/fonts/JetBrainsMono.ttf'],
      'NotoSansTamil': ['assets/fonts/NotoSansTamil.ttf'],
    };

    for (final entry in fontFamilies.entries) {
      final loader = FontLoader(entry.key);
      var loadedAny = false;
      for (final assetPath in entry.value) {
        try {
          final data = await rootBundle.load(assetPath);
          loader.addFont(Future<ByteData>.value(data));
          loadedAny = true;
        } catch (_) {
          // Ignore optional font missing in partial test bundles.
        }
      }
      if (loadedAny) {
        try {
          await loader.load();
        } catch (_) {
          // Ignore duplicate registration across hot restarts.
        }
      }
    }
    _fontsPreloaded = true;
    await Future<void>.delayed(Duration.zero);
  }

  static Future<Uint8List?> capturePngBytes(
    GlobalKey boundaryKey, {
    double pixelRatio = 3.0,
  }) async {
    await preloadBundledFonts();
    final renderObj = boundaryKey.currentContext?.findRenderObject();
    if (renderObj is! RenderRepaintBoundary) return null;
    final image = await renderObj.toImage(pixelRatio: pixelRatio);
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  /// Renders [card] offscreen at fixed [StoneShareCard.logicalCanvasSize]
  /// (`360x450`) and encodes at [pixelRatio] (`3.0` -> `1080x1350`).
  static Future<Uint8List?> renderOffscreenPng({
    required StoneShareCard card,
    double pixelRatio = 3.0,
  }) async {
    await preloadBundledFonts();

    const logicalSize = StoneShareCard.logicalCanvasSize;
    final focusManager = FocusManager();
    final repaintBoundary = RenderRepaintBoundary();
    final rootView = RenderView(
      view: WidgetsBinding.instance.platformDispatcher.views.first,
      configuration: ViewConfiguration(
        logicalConstraints: BoxConstraints.tight(logicalSize),
        physicalConstraints: BoxConstraints.tight(logicalSize * pixelRatio),
        devicePixelRatio: pixelRatio,
      ),
      child: RenderPositionedBox(
        alignment: Alignment.topLeft,
        child: repaintBoundary,
      ),
    );
    final pipelineOwner = PipelineOwner()..rootNode = rootView;
    rootView.prepareInitialFrame();

    final buildOwner = BuildOwner(focusManager: focusManager);
    final adapter = RenderObjectToWidgetAdapter<RenderBox>(
      container: repaintBoundary,
      child: MediaQuery(
        data: MediaQueryData(
          size: logicalSize,
          devicePixelRatio: pixelRatio,
          disableAnimations: true,
        ),
        child: Directionality(
          textDirection: ui.TextDirection.ltr,
          child: Theme(
            data: AppTheme.darkTheme,
            child: card,
          ),
        ),
      ),
    );
    final rootElement = adapter.attachToRenderTree(buildOwner);

    try {
      buildOwner.buildScope(rootElement);
      pipelineOwner.flushLayout();
      pipelineOwner.flushCompositingBits();
      pipelineOwner.flushPaint();
      buildOwner.finalizeTree();

      final image = await repaintBoundary.toImage(pixelRatio: pixelRatio);
      try {
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        return byteData?.buffer.asUint8List();
      } finally {
        image.dispose();
      }
    } finally {
      buildOwner.buildScope(
        rootElement,
        () => rootElement.update(
          RenderObjectToWidgetAdapter<RenderBox>(container: repaintBoundary),
        ),
      );
      buildOwner.finalizeTree();
      pipelineOwner.rootNode = null;
      pipelineOwner.dispose();
      focusManager.dispose();
    }
  }
}

/// Modal preview dialog that captures [StoneShareCard] to a temporary PNG and
/// invokes the OS share sheet.
class StoneShareSheet extends StatefulWidget {
  const StoneShareSheet({
    required this.snapshot,
    required this.achievementTitle,
    this.achievedAt,
    this.displayName,
    this.accentColor = AppColors.primary,
    this.onShareBytesOverride,
    super.key,
  });

  final ReconciledStonesSnapshot snapshot;
  final String achievementTitle;
  final DateTime? achievedAt;
  final String? displayName;
  final Color accentColor;
  final Future<void> Function(Uint8List pngBytes)? onShareBytesOverride;

  static Future<void> show(
    BuildContext context, {
    required ReconciledStonesSnapshot snapshot,
    required String achievementTitle,
    DateTime? achievedAt,
    String? displayName,
    Color accentColor = AppColors.primary,
    Future<void> Function(Uint8List pngBytes)? onShareBytesOverride,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (_) => StoneShareSheet(
        snapshot: snapshot,
        achievementTitle: achievementTitle,
        achievedAt: achievedAt,
        displayName: displayName,
        accentColor: accentColor,
        onShareBytesOverride: onShareBytesOverride,
      ),
    );
  }

  @override
  State<StoneShareSheet> createState() => _StoneShareSheetState();
}

class _StoneShareSheetState extends State<StoneShareSheet> {
  final _boundaryKey = GlobalKey();
  bool _isSharing = false;
  String? _error;

  Future<void> _shareCard() async {
    if (_isSharing) return;
    setState(() {
      _isSharing = true;
      _error = null;
    });
    try {
      await WidgetsBinding.instance.endOfFrame;
      final bytes = await StoneShareExporter.capturePngBytes(
        _boundaryKey,
        pixelRatio: 3.0,
      );
      if (bytes == null || bytes.isEmpty) {
        if (mounted) {
          setState(() {
            _isSharing = false;
            _error = 'Could not render share card.';
          });
        }
        return;
      }
      if (widget.onShareBytesOverride != null) {
        await widget.onShareBytesOverride!(bytes);
      } else {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/code_orbit_exo_share.png');
        await file.writeAsBytes(bytes, flush: true);
        await Share.shareXFiles(
          [XFile(file.path)],
          text: '${widget.achievementTitle} · Code Orbit Exo-Hand',
        );
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSharing = false;
          _error = 'Unable to open share sheet.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.darkSurface,
      shape: RoundedRectangleBorder(borderRadius: AppRadii.cardRadius),
      insetPadding: const EdgeInsets.all(AppSpacing.md16),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: RepaintBoundary(
                key: _boundaryKey,
                child: StoneShareCard(
                  snapshot: widget.snapshot,
                  achievementTitle: widget.achievementTitle,
                  achievedAt: widget.achievedAt,
                  displayName: widget.displayName,
                  accentColor: widget.accentColor,
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm8),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12,
                  color: AppColors.error,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md16),
            AppButton(
              text: _isSharing ? 'Preparing image...' : 'Share PNG Card',
              icon: Icons.share_rounded,
              onPressed: _isSharing ? null : _shareCard,
            ),
            const SizedBox(height: AppSpacing.xs4 + 2),
            AppButton(
              text: 'Close',
              variant: AppButtonVariant.text,
              foregroundColor: AppColors.darkTextSecondary,
              onPressed: _isSharing ? null : () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
