import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/pdf_report_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/date_formatter.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_loaders.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/orbit_logo.dart';
import 'package:codeorbit/core/widgets/platform_logo.dart';
import 'package:codeorbit/core/widgets/thinking_orb.dart';
import 'package:codeorbit/features/rewards/domain/rewards_catalog.dart';
import 'package:codeorbit/features/rewards/services/rewards_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Interactive offline PDF Report Export builder, preview & share bottom sheet.
class PdfReportExportSheet extends ConsumerStatefulWidget {
  const PdfReportExportSheet({
    super.key,
    required this.allActivities,
    required this.accounts,
  });

  final List<ActivityEntry> allActivities;
  final List<ConnectedAccountEntry> accounts;

  static Future<void> show(
    BuildContext context, {
    required List<ActivityEntry> allActivities,
    required List<ConnectedAccountEntry> accounts,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: AppColors.darkBorder),
      ),
      builder: (_) => PdfReportExportSheet(
        allActivities: allActivities,
        accounts: accounts,
      ),
    );
  }

  @override
  ConsumerState<PdfReportExportSheet> createState() =>
      _PdfReportExportSheetState();
}

class _PdfReportExportSheetState extends ConsumerState<PdfReportExportSheet> {
  String _platformFilter = 'all';
  int? _daysWindow; // null = All time, 7, 30, 90
  bool _includeNotes = true;
  bool _includeCode = false;
  bool _generating = false;
  String? _error;
  PdfReportResult? _generated;

  PdfReportOptions get _currentOptions {
    final now = DateTime.now();
    final start = _daysWindow != null
        ? now.subtract(Duration(days: _daysWindow! - 1))
        : null;
    return PdfReportOptions(
      platformFilter: _platformFilter == 'all' ? null : _platformFilter,
      dateStart: start,
      dateEnd: start != null ? now : null,
      includeNotes: _includeNotes,
      includeSourceCode: _includeCode,
    );
  }

  Future<void> _generatePdf() async {
    if (_generating) return;
    setState(() {
      _generating = true;
      _error = null;
    });

    try {
      final profile = ref.read(userProfileProvider);
      final equipped =
          RewardsCatalog.titleById(ref.read(rewardsProvider).equippedTitleId)
              ?.title;
      final res = await PdfReportService.generateAndWritePdf(
        allActivities: widget.allActivities,
        accounts: widget.accounts,
        profile: profile,
        equippedTitleName: equipped,
        options: _currentOptions,
      );
      if (!mounted) return;
      setState(() {
        _generating = false;
        _generated = res;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _generating = false;
        _error = 'Could not generate PDF report. Please check storage space.';
      });
    }
  }

  Future<void> _sharePdf() async {
    final generated = _generated;
    if (generated == null) return;
    try {
      await PdfReportService.shareGeneratedPdf(generated);
      if (mounted) {
        AppSnackbar.showSuccess(
          context,
          'PDF report (${generated.includedCount} solves) ready to share or save.',
        );
      }
    } catch (_) {
      if (mounted) {
        AppSnackbar.showError(
          context,
          'Could not open share sheet right now.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final matched = PdfReportService.filterActivities(
      widget.allActivities,
      _currentOptions,
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CodeOrbitBrandLogo(size: 34),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Export Practice Report (PDF)',
                          style: AppTypography.headingMedium.copyWith(
                            color: AppColors.darkTextPrimary,
                          ),
                        ),
                        Text(
                          '100% offline • Zero credentials or tokens exported',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkTextSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.darkTextSecondary,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_generating) ...[
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: ThinkingOrbLoader(
                      state: ThinkingOrbState.composing,
                      size: 72,
                      message: 'Composing branded PDF report locally...',
                    ),
                  ),
                ),
              ] else if (_generated != null) ...[
                // In-app PDF Report Preview Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.darkBackground,
                    borderRadius: AppRadii.cardRadius,
                    border: Border.all(color: AppColors.goldBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.picture_as_pdf_rounded,
                            color: AppColors.primary,
                            size: 24,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _generated!.fileName,
                                  style: AppTypography.labelLarge.copyWith(
                                    color: AppColors.darkTextPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${_generated!.includedCount} solves · ${(_generated!.bytes.length / 1024).toStringAsFixed(1)} KB PDF ready',
                                  style: AppTypography.codeSmall.copyWith(
                                    color: AppColors.darkTextSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (matched.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        const Divider(
                          height: 1,
                          color: AppColors.darkBorderSubtle,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Included Preview:',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkTextTertiary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        for (final item in matched.take(4))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '• ${item.title}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      color: AppColors.darkTextPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  DateFormatter.formatIso(
                                      item.completionDate.toLocal()),
                                  style: AppTypography.codeSmall.copyWith(
                                    fontSize: 10.5,
                                    color: AppColors.darkTextTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                AppButton(
                  text: 'Share / Save PDF',
                  icon: Icons.share_rounded,
                  onPressed: _sharePdf,
                ),
                const SizedBox(height: 8),
                AppButton(
                  text: 'Adjust Filters',
                  variant: AppButtonVariant.outlined,
                  onPressed: () => setState(() => _generated = null),
                ),
              ] else ...[
                // Platform Filter Chips
                const Text(
                  'Platform Filter',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkTextSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final p in const [
                      ('all', 'All'),
                      ('leetcode', 'LeetCode'),
                      ('codeforces', 'Codeforces'),
                      ('codechef', 'CodeChef'),
                      ('hackerrank', 'HackerRank'),
                    ])
                      ChoiceChip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (p.$1 != 'all') ...[
                              PlatformLogo(
                                platform: p.$1,
                                size: 14,
                                showContainer: false,
                              ),
                              const SizedBox(width: 6),
                            ],
                            Text(p.$2),
                          ],
                        ),
                        selected: _platformFilter == p.$1,
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.darkSurfaceHigh,
                        labelStyle: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _platformFilter == p.$1
                              ? Colors.black
                              : AppColors.darkTextPrimary,
                        ),
                        onSelected: (_) =>
                            setState(() => _platformFilter = p.$1),
                      ),
                  ],
                ),
                const SizedBox(height: 14),

                // Date Range Chips
                const Text(
                  'Date Range',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkTextSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final d in const [
                      (null, 'All time'),
                      (7, 'Last 7 days'),
                      (30, 'Last 30 days'),
                      (90, 'Last 90 days'),
                    ])
                      ChoiceChip(
                        label: Text(d.$2),
                        selected: _daysWindow == d.$1,
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.darkSurfaceHigh,
                        labelStyle: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _daysWindow == d.$1
                              ? Colors.black
                              : AppColors.darkTextPrimary,
                        ),
                        onSelected: (_) => setState(() => _daysWindow = d.$1),
                      ),
                  ],
                ),
                const SizedBox(height: 10),

                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _includeNotes,
                  activeColor: AppColors.primary,
                  title: const Text(
                    'Include Problem Notes',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                  onChanged: (v) => setState(() => _includeNotes = v ?? true),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _includeCode,
                  activeColor: AppColors.primary,
                  title: const Text(
                    'Include Saved Source Code',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                  onChanged: (v) => setState(() => _includeCode = v ?? false),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _error!,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                AppButton(
                  text: 'Generate PDF (${matched.length} solves)',
                  icon: Icons.picture_as_pdf_rounded,
                  onPressed: matched.isEmpty ? null : _generatePdf,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
