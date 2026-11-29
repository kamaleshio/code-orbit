import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/orbit_logo.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/features/stones/presentation/widgets/exo_hand_showcase.dart';
import 'package:codeorbit/features/stones/services/stone_reconciliation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Pure shareable Exo-Hand card widget containing ONLY public visual state:
/// filled Exo-Hand sockets, stone/badge title, unlock date, Code Orbit branding,
/// and optional display name. Never renders private solve history or tokens.
class StoneShareCard extends StatelessWidget {
  const StoneShareCard({
    required this.snapshot,
    required this.achievementTitle,
    this.achievedAt,
    this.displayName,
    this.accentColor = AppColors.primary,
    super.key,
  });

  final ReconciledStonesSnapshot snapshot;
  final String achievementTitle;
  final DateTime? achievedAt;
  final String? displayName;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final states = StoneCatalog.all
        .map((def) => snapshot.stones[def.stoneId]!)
        .toList();
    final trimmedName = (displayName ?? '').trim();
    final dateText = achievedAt != null
        ? DateFormat.yMMMd().format(achievedAt!.toLocal())
        : null;

    return Container(
      width: 360,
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
        mainAxisSize: MainAxisSize.min,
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
          const SizedBox(height: AppSpacing.md12),
          SizedBox(
            width: 300,
            height: 230,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final handCenter = Offset(
                  constraints.maxWidth / 2,
                  constraints.maxHeight * 0.56,
                );
                const hexRadius = 64.0;
                final socketCenters = List<Offset>.generate(6, (i) {
                  final angle = -math.pi / 2 + i * (math.pi / 3);
                  return Offset(
                    handCenter.dx + hexRadius * math.cos(angle),
                    handCenter.dy + hexRadius * math.sin(angle),
                  );
                });
                return CustomPaint(
                  size: Size(constraints.maxWidth, constraints.maxHeight),
                  painter: ExoHandPainter(
                    handCenter: handCenter,
                    hexRadius: hexRadius,
                    socketCenters: socketCenters,
                    stoneStates: states,
                    pulseFactor: 0.75,
                    starPhase: 0.5,
                    coreFusionProgress:
                        snapshot.deployCompletedAt != null ? 0.85 : 0.0,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm8),
          Text(
            achievementTitle,
            textAlign: TextAlign.center,
            style: AppTypography.headingMedium.copyWith(
              color: AppColors.darkTextPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs4),
          Text(
            dateText != null
                ? '${snapshot.unlockedCount} / 6 Stones · $dateText'
                : '${snapshot.unlockedCount} / 6 Stones slotted',
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12,
              color: accentColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Captures a [RepaintBoundary] keyed widget to PNG bytes for sharing.
class StoneShareExporter {
  const StoneShareExporter._();

  static Future<Uint8List?> capturePngBytes(
    GlobalKey boundaryKey, {
    double pixelRatio = 2.5,
  }) async {
    final renderObj = boundaryKey.currentContext?.findRenderObject();
    if (renderObj is! RenderRepaintBoundary) return null;
    final image = await renderObj.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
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
      final bytes = await StoneShareExporter.capturePngBytes(_boundaryKey);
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
            TextButton(
              onPressed: _isSharing ? null : () => Navigator.of(context).pop(),
              child: Text(
                'Close',
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.darkTextSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
