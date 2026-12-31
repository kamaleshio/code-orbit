import 'dart:io';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/export_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/utils/canonical_problem_identity.dart';
import 'package:codeorbit/core/utils/date_formatter.dart';
import 'package:codeorbit/core/widgets/app_logo.dart';
import 'package:codeorbit/features/dashboard/domain/streak_calculator.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

/// Filter and content options for generating an offline CodeOrbit PDF report.
class PdfReportOptions {
  const PdfReportOptions({
    this.platformFilter,
    this.dateStart,
    this.dateEnd,
    this.includeNotes = true,
    this.includeSourceCode = false,
  });

  final String? platformFilter;
  final DateTime? dateStart;
  final DateTime? dateEnd;
  final bool includeNotes;
  final bool includeSourceCode;
}

class PdfReportResult {
  const PdfReportResult({
    required this.bytes,
    required this.file,
    required this.includedCount,
    required this.fileName,
  });

  final Uint8List bytes;
  final File file;
  final int includedCount;
  final String fileName;
}

/// Generates a branded, 100% offline CodeOrbit practice report PDF containing
/// overview KPIs, platform summaries, topic analytics, history table, and
/// optional notes/source code—never exposing tokens, cookies, or local paths.
class PdfReportService {
  const PdfReportService._();

  static final RegExp _controlChars = RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]');
  static final RegExp _nonAsciiFallback = RegExp(r'[^\x20-\x7E\n\r\t]');
  static final RegExp _secretPattern = RegExp(
    r'(ghp_[A-Za-z0-9]{10,}|gho_[A-Za-z0-9]{10,}|github_pat_[A-Za-z0-9_]{10,}|LEETCODE_SESSION\s*=|csrftoken\s*=|eyJ[A-Za-z0-9_\-]{12,}\.[A-Za-z0-9_\-]{12,})',
    caseSensitive: false,
  );

  static String _cleanText(
    String? raw, {
    required bool asciiOnlyFallback,
    int maxLength = 500,
  }) {
    if (raw == null || raw.isEmpty) return '';
    var text = raw
        .replaceAll(_secretPattern, '[REDACTED]')
        .replaceAll(_controlChars, ' ')
        .trim();
    if (asciiOnlyFallback) {
      text = text.replaceAll(_nonAsciiFallback, '?');
    }
    if (text.length > maxLength) {
      return '${text.substring(0, maxLength)}...';
    }
    return text;
  }

  /// Filters activities by platform and optional inclusive calendar date range.
  static List<ActivityEntry> filterActivities(
    List<ActivityEntry> activities,
    PdfReportOptions options,
  ) {
    final platformTarget = options.platformFilter?.trim().toLowerCase();
    return activities.where((a) {
      if (platformTarget != null &&
          platformTarget.isNotEmpty &&
          platformTarget != 'all') {
        if (a.platform.trim().toLowerCase() != platformTarget) return false;
      }
      final solvedDay = (StreakCalculator.effectiveSolveDate(
                solvedAt: a.solvedAt,
                completionDate: a.completionDate,
              ) ??
              a.completionDate)
          .toLocal();
      if (options.dateStart != null) {
        final startDay = DateTime(
          options.dateStart!.year,
          options.dateStart!.month,
          options.dateStart!.day,
        );
        if (solvedDay.isBefore(startDay)) return false;
      }
      if (options.dateEnd != null) {
        final endDay = DateTime(
          options.dateEnd!.year,
          options.dateEnd!.month,
          options.dateEnd!.day,
          23,
          59,
          59,
        );
        if (solvedDay.isAfter(endDay)) return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.completionDate.compareTo(a.completionDate));
  }

  static Future<pw.Font?> _tryLoadTtf(String assetPath) async {
    try {
      final data = await rootBundle.load(assetPath);
      return pw.Font.ttf(data);
    } catch (_) {
      return null;
    }
  }

  static Future<pw.MemoryImage?> _tryLoadBrandLogo() async {
    try {
      final data = await rootBundle.load(AppLogo.officialAssetPath);
      return pw.MemoryImage(data.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }

  /// Builds raw PDF bytes purely offline. Safe for unit tests and production UI.
  static Future<Uint8List> buildReportBytes({
    required List<ActivityEntry> allActivities,
    required List<ConnectedAccountEntry> accounts,
    required UserProfile profile,
    String? equippedTitleName,
    PdfReportOptions options = const PdfReportOptions(),
  }) async {
    final filtered = filterActivities(allActivities, options);
    final stats = computeStatsFromActivities(filtered);

    final baseFont = await _tryLoadTtf('assets/fonts/Inter-Regular.ttf');
    final boldFont = await _tryLoadTtf('assets/fonts/Inter-Bold.ttf');
    final monoFont = await _tryLoadTtf('assets/fonts/IBMPlexMono-Medium.ttf');
    final logoImage = await _tryLoadBrandLogo();

    final usingBuiltinPdfFont = baseFont == null;
    final theme = (baseFont != null && boldFont != null)
        ? pw.ThemeData.withFont(
            base: baseFont,
            bold: boldFont,
            fontFallback: [baseFont],
          )
        : pw.ThemeData.base();

    const goldColor = PdfColor.fromInt(0xFFFACC15);
    const inkColor = PdfColor.fromInt(0xFF0F172A);
    const mutedColor = PdfColor.fromInt(0xFF475569);
    const borderColor = PdfColor.fromInt(0xFFE2E8F0);
    const surfaceBg = PdfColor.fromInt(0xFFF8FAFC);

    final displayName = _cleanText(
      profile.displayName.isNotEmpty ? profile.displayName : 'CodeOrbit Coder',
      asciiOnlyFallback: usingBuiltinPdfFont,
      maxLength: 50,
    );
    final titleText = _cleanText(
      equippedTitleName,
      asciiOnlyFallback: usingBuiltinPdfFont,
      maxLength: 50,
    );
    final nowLocal = DateTime.now().toLocal();
    final filterDesc = _buildFilterDescription(options);

    final sortedTopics = stats.topicCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topTopics = sortedTopics.take(8).toList();

    final pdf = pw.Document(
      title: 'CodeOrbit Practice Report',
      author: displayName,
      creator: 'CodeOrbit Offline PDF Engine',
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(32, 32, 32, 36),
        theme: theme,
        header: (context) => context.pageNumber == 1
            ? pw.SizedBox.shrink()
            : pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 10),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'CodeOrbit Practice Report · $displayName',
                      style: const pw.TextStyle(
                        fontSize: 9,
                        color: mutedColor,
                      ),
                    ),
                    pw.Text(
                      DateFormatter.formatFull(nowLocal),
                      style: const pw.TextStyle(
                        fontSize: 9,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
        footer: (context) => pw.Container(
          margin: const pw.EdgeInsets.only(top: 10),
          padding: const pw.EdgeInsets.only(top: 8),
          decoration: const pw.BoxDecoration(
            border:
                pw.Border(top: pw.BorderSide(color: borderColor, width: 0.7)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Generated locally by CodeOrbit • Zero external servers • Zero credentials included',
                style: const pw.TextStyle(fontSize: 8.5, color: mutedColor),
              ),
              pw.Text(
                'Page ${context.pageNumber} of ${context.pagesCount}',
                style: const pw.TextStyle(fontSize: 8.5, color: mutedColor),
              ),
            ],
          ),
        ),
        build: (context) => [
          // Branded Header Banner
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: const PdfColor.fromInt(0xFF0F1218),
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                if (logoImage != null)
                  pw.Container(
                    width: 44,
                    height: 44,
                    decoration: pw.BoxDecoration(
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.ClipRRect(
                      horizontalRadius: 8,
                      verticalRadius: 8,
                      child: pw.Image(logoImage, fit: pw.BoxFit.cover),
                    ),
                  )
                else
                  pw.Container(
                    width: 44,
                    height: 44,
                    alignment: pw.Alignment.center,
                    decoration: pw.BoxDecoration(
                      color: const PdfColor.fromInt(0xFF1E222B),
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Text(
                      '<>',
                      style: pw.TextStyle(
                        color: goldColor,
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                pw.SizedBox(width: 14),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'CodeOrbit Practice Report',
                        style: pw.TextStyle(
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.white,
                        ),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        titleText.isNotEmpty
                            ? '$displayName · $titleText'
                            : displayName,
                        style: const pw.TextStyle(
                          fontSize: 11,
                          color: goldColor,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'Generated ${DateFormatter.formatFull(nowLocal)} at ${DateFormatter.formatTime(nowLocal)} · $filterDesc',
                        style: const pw.TextStyle(
                          fontSize: 9,
                          color: PdfColor.fromInt(0xFFCBD5E1),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),

          // KPI Overview Strip
          pw.Row(
            children: [
              _kpiBox('Unique Solved', '${stats.totalSolved}', surfaceBg,
                  borderColor, inkColor, mutedColor),
              pw.SizedBox(width: 8),
              _kpiBox('Current Streak', '${stats.currentStreak} d', surfaceBg,
                  borderColor, inkColor, mutedColor),
              pw.SizedBox(width: 8),
              _kpiBox('Best Streak', '${stats.bestStreak} d', surfaceBg,
                  borderColor, inkColor, mutedColor),
              pw.SizedBox(width: 8),
              _kpiBox('Active Days', '${stats.totalActiveDays}', surfaceBg,
                  borderColor, inkColor, mutedColor),
              pw.SizedBox(width: 8),
              _kpiBox(
                'Difficulty (E/M/H)',
                '${stats.easyCount}/${stats.mediumCount}/${stats.hardCount}',
                surfaceBg,
                borderColor,
                inkColor,
                mutedColor,
              ),
            ],
          ),
          pw.SizedBox(height: 16),

          // Connected Platforms Summary (Zero secrets!)
          pw.Text(
            'Platform Summary',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: inkColor,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            border: pw.TableBorder.all(color: borderColor, width: 0.6),
            headerDecoration: const pw.BoxDecoration(color: surfaceBg),
            headerStyle: pw.TextStyle(
              fontSize: 9.5,
              fontWeight: pw.FontWeight.bold,
              color: inkColor,
            ),
            cellStyle: const pw.TextStyle(fontSize: 9, color: inkColor),
            cellPadding:
                const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            headers: const ['Platform', 'Handle', 'Local Solves', 'Status'],
            data: _buildPlatformRows(
              stats,
              accounts,
              asciiOnlyFallback: usingBuiltinPdfFont,
            ),
          ),
          pw.SizedBox(height: 16),

          // Topic Analytics Breakdown
          if (topTopics.isNotEmpty) ...[
            pw.Text(
              'Top Practiced Topics',
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: inkColor,
              ),
            ),
            pw.SizedBox(height: 6),
            pw.Wrap(
              spacing: 8,
              runSpacing: 6,
              children: topTopics.map((entry) {
                final topicName = _cleanText(
                  entry.key,
                  asciiOnlyFallback: usingBuiltinPdfFont,
                  maxLength: 36,
                );
                return pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: pw.BoxDecoration(
                    color: surfaceBg,
                    border: pw.Border.all(color: borderColor, width: 0.6),
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Text(
                    '$topicName: ${entry.value}',
                    style: const pw.TextStyle(fontSize: 9, color: inkColor),
                  ),
                );
              }).toList(),
            ),
            pw.SizedBox(height: 16),
          ],

          // Full Practice History Table
          pw.Text(
            'Practice History (${filtered.length} entries)',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: inkColor,
            ),
          ),
          pw.SizedBox(height: 6),
          if (filtered.isEmpty)
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                color: surfaceBg,
                borderRadius: pw.BorderRadius.circular(8),
                border: pw.Border.all(color: borderColor),
              ),
              child: pw.Text(
                'No practice entries matched the selected filters.',
                style: const pw.TextStyle(fontSize: 10, color: mutedColor),
              ),
            )
          else
            pw.TableHelper.fromTextArray(
              border: pw.TableBorder.all(color: borderColor, width: 0.5),
              headerDecoration: const pw.BoxDecoration(color: surfaceBg),
              headerStyle: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: inkColor,
              ),
              cellStyle: const pw.TextStyle(fontSize: 8.5, color: inkColor),
              cellPadding:
                  const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              columnWidths: {
                0: const pw.FlexColumnWidth(2.6),
                1: const pw.FlexColumnWidth(1.2),
                2: const pw.FlexColumnWidth(0.9),
                3: const pw.FlexColumnWidth(1.4),
                4: const pw.FlexColumnWidth(1.0),
                5: const pw.FlexColumnWidth(1.1),
              },
              headers: const [
                'Problem',
                'Platform',
                'Diff',
                'Topic',
                'Lang',
                'Date',
              ],
              data: filtered.map((a) {
                final date = (StreakCalculator.effectiveSolveDate(
                          solvedAt: a.solvedAt,
                          completionDate: a.completionDate,
                        ) ??
                        a.completionDate)
                    .toLocal();
                return [
                  _cleanText(
                    a.title,
                    asciiOnlyFallback: usingBuiltinPdfFont,
                    maxLength: 60,
                  ),
                  CanonicalProblemIdentity.displayPlatformName(a.platform),
                  _cleanText(
                    a.difficulty,
                    asciiOnlyFallback: usingBuiltinPdfFont,
                    maxLength: 16,
                  ),
                  _cleanText(
                    a.topic,
                    asciiOnlyFallback: usingBuiltinPdfFont,
                    maxLength: 28,
                  ),
                  _cleanText(
                    (a.language != null && a.language!.trim().isNotEmpty)
                        ? a.language
                        : '--',
                    asciiOnlyFallback: usingBuiltinPdfFont,
                    maxLength: 18,
                  ),
                  DateFormatter.formatIso(date),
                ];
              }).toList(),
            ),

          // Optional Notes & Code Appendix
          if (options.includeNotes || options.includeSourceCode) ...[
            pw.SizedBox(height: 18),
            ..._buildAppendixEntries(
              filtered,
              includeNotes: options.includeNotes,
              includeCode: options.includeSourceCode,
              asciiOnlyFallback: usingBuiltinPdfFont,
              monoFont: monoFont,
              inkColor: inkColor,
              mutedColor: mutedColor,
              borderColor: borderColor,
              surfaceBg: surfaceBg,
            ),
          ],
        ],
      ),
    );

    return pdf.save();
  }

  static List<List<String>> _buildPlatformRows(
    StreakStats stats,
    List<ConnectedAccountEntry> accounts, {
    required bool asciiOnlyFallback,
  }) {
    const ordered = ['leetcode', 'codeforces', 'codechef', 'hackerrank'];
    final accountMap = {
      for (final a in accounts) a.platform.trim().toLowerCase(): a,
    };
    return ordered.map((p) {
      final display = CanonicalProblemIdentity.displayPlatformName(p);
      final acct = accountMap[p];
      final count = stats.platformCounts[display] ?? 0;
      final handle = acct != null
          ? '@${_cleanText(acct.username, asciiOnlyFallback: asciiOnlyFallback, maxLength: 36)}'
          : 'Not linked';
      final status = switch (acct?.status) {
        null => 'Not connected',
        'session_expired' || 'auth_failed' => 'Authentication expired',
        'partial_sync' => 'Partially synced',
        'network_error' => 'Network error',
        'sync_failed' || 'error' => 'Sync failed',
        'manual_only' => 'Manual tracking',
        'partially_supported' => 'Partially supported',
        'synced' => 'Synced',
        _ => acct!.lastErrorCode == 'SESSION_EXPIRED'
            ? 'Authentication expired'
            : (acct.mode == 'partial' ? 'Partially supported' : 'Connected'),
      };
      return [display, handle, '$count', status];
    }).toList();
  }

  static List<pw.Widget> _buildAppendixEntries(
    List<ActivityEntry> filtered, {
    required bool includeNotes,
    required bool includeCode,
    required bool asciiOnlyFallback,
    required pw.Font? monoFont,
    required PdfColor inkColor,
    required PdfColor mutedColor,
    required PdfColor borderColor,
    required PdfColor surfaceBg,
  }) {
    final entriesWithDetails = filtered.where((a) {
      final hasNotes = includeNotes && (a.notes?.trim().isNotEmpty ?? false);
      final hasCode = includeCode &&
          a.solutionCode != null &&
          a.solutionCode!.trim().isNotEmpty;
      return hasNotes || hasCode;
    }).toList();

    if (entriesWithDetails.isEmpty) return const [];

    final widgets = <pw.Widget>[
      pw.Text(
        'Notes & Solutions Appendix (${entriesWithDetails.length})',
        style: pw.TextStyle(
          fontSize: 13,
          fontWeight: pw.FontWeight.bold,
          color: inkColor,
        ),
      ),
      pw.SizedBox(height: 8),
    ];

    for (final item in entriesWithDetails.take(60)) {
      final hasNotes = includeNotes && (item.notes?.trim().isNotEmpty ?? false);
      final hasCode = includeCode &&
          item.solutionCode != null &&
          item.solutionCode!.trim().isNotEmpty;
      widgets.add(
        pw.Container(
          margin: const pw.EdgeInsets.only(bottom: 10),
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: surfaceBg,
            borderRadius: pw.BorderRadius.circular(6),
            border: pw.Border.all(color: borderColor, width: 0.6),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                '${_cleanText(item.title, asciiOnlyFallback: asciiOnlyFallback, maxLength: 80)} (${CanonicalProblemIdentity.displayPlatformName(item.platform)} · ${item.difficulty})',
                style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                  color: inkColor,
                ),
              ),
              if (hasNotes) ...[
                pw.SizedBox(height: 4),
                pw.Text(
                  'Notes: ${_cleanText(item.notes, asciiOnlyFallback: asciiOnlyFallback, maxLength: 700)}',
                  style: pw.TextStyle(fontSize: 8.5, color: mutedColor),
                ),
              ],
              if (hasCode) ...[
                pw.SizedBox(height: 6),
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    color: const PdfColor.fromInt(0xFF0F172A),
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: pw.Text(
                    _cleanText(
                      item.solutionCode,
                      asciiOnlyFallback: asciiOnlyFallback,
                      maxLength: 1400,
                    ),
                    style: pw.TextStyle(
                      font: monoFont,
                      fontSize: 7.5,
                      color: const PdfColor.fromInt(0xFFE2E8F0),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return widgets;
  }

  static pw.Widget _kpiBox(
    String label,
    String value,
    PdfColor bg,
    PdfColor border,
    PdfColor ink,
    PdfColor muted,
  ) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: pw.BoxDecoration(
          color: bg,
          borderRadius: pw.BorderRadius.circular(6),
          border: pw.Border.all(color: border, width: 0.6),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(label, style: pw.TextStyle(fontSize: 8, color: muted)),
            pw.SizedBox(height: 2),
            pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: ink,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _buildFilterDescription(PdfReportOptions options) {
    final filter = options.platformFilter;
    final plat = (filter == null || filter == 'all')
        ? 'All platforms'
        : CanonicalProblemIdentity.displayPlatformName(filter);
    if (options.dateStart == null && options.dateEnd == null) {
      return '$plat · All dates';
    }
    final startStr = options.dateStart != null
        ? DateFormatter.formatIso(options.dateStart!)
        : 'Start';
    final endStr = options.dateEnd != null
        ? DateFormatter.formatIso(options.dateEnd!)
        : 'Today';
    return '$plat · $startStr to $endStr';
  }

  /// Generates and writes the branded PDF into a path-validated temporary file.
  static Future<PdfReportResult> generateAndWritePdf({
    required List<ActivityEntry> allActivities,
    required List<ConnectedAccountEntry> accounts,
    required UserProfile profile,
    String? equippedTitleName,
    PdfReportOptions options = const PdfReportOptions(),
  }) async {
    final bytes = await buildReportBytes(
      allActivities: allActivities,
      accounts: accounts,
      profile: profile,
      equippedTitleName: equippedTitleName,
      options: options,
    );

    final filtered = filterActivities(allActivities, options);
    final dir = await getTemporaryDirectory();
    final dateStamp = DateFormatter.formatIso(DateTime.now().toLocal());
    final fileName = 'codeorbit_report_$dateStamp.pdf';
    final file = ExportService.resolveSafeTempExportFile(dir, fileName);
    await file.writeAsBytes(bytes, flush: true);

    return PdfReportResult(
      bytes: bytes,
      file: file,
      includedCount: filtered.length,
      fileName: fileName,
    );
  }

  /// Opens the platform Share / Save sheet for a generated PDF file.
  static Future<void> shareGeneratedPdf(PdfReportResult result) async {
    await Share.shareXFiles(
      [
        XFile(
          result.file.path,
          mimeType: 'application/pdf',
          name: result.fileName,
        ),
      ],
      subject: 'CodeOrbit Practice Report (${result.includedCount} solves)',
    );
  }
}
