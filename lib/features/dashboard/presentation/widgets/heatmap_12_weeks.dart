import 'package:flutter/material.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/date_formatter.dart';
import 'package:codeorbit/features/dashboard/domain/streak_calculator.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class Heatmap12Weeks extends StatelessWidget {
  const Heatmap12Weeks({
    super.key,
    required this.datesWithSolves,
  });

  final Set<String> datesWithSolves;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Generate dates for the last 12 weeks ending on the current week's Sunday
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Find upcoming or current Sunday:
    final currentSunday = today.add(Duration(days: 7 - today.weekday));
    // Start Monday 12 weeks ago (84 days)
    final startMonday = currentSunday.subtract(const Duration(days: 83));

    // Build 12 columns x 7 days
    final weeks = List.generate(12, (colIndex) {
      return List.generate(7, (rowIndex) {
        final day = startMonday.add(Duration(days: colIndex * 7 + rowIndex));
        final iso = StreakCalculator.toIsoDate(day);
        final isFuture = day.isAfter(today);
        final hasSolve = datesWithSolves.contains(iso);
        return _HeatmapCellData(
          date: day,
          isFuture: isFuture,
          hasSolve: hasSolve,
        );
      });
    });

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                l10n?.heatmapTitle ?? '12-week orbit heatmap',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: ['NotoSansTamil'],
                  color: AppColors.darkTextPrimary,
                  fontSize: 16,
                  height: 22 / 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.heatmapEmpty,
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(
                        color: const Color(0xFF928049),
                        width: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n?.todayLabel ?? 'Today',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: ['NotoSansTamil'],
                      color: AppColors.darkTextTertiary,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n?.lessLabel ?? 'Less',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: ['NotoSansTamil'],
                      color: AppColors.darkTextTertiary,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(width: 4),
                  _buildLegendCell(AppColors.heatmapEmpty),
                  const SizedBox(width: 2),
                  _buildLegendCell(AppColors.heatmapMid),
                  const SizedBox(width: 2),
                  _buildLegendCell(AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    l10n?.moreLabel ?? 'More',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontFamilyFallback: ['NotoSansTamil'],
                      color: AppColors.darkTextTertiary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md16),

          // Grid display with Day Labels on Left
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Day labels: Mon, Wed, Fri
              Column(
                children: [
                  _buildDayLabel('M'),
                  const SizedBox(height: 6),
                  _buildDayLabel(''),
                  const SizedBox(height: 6),
                  _buildDayLabel('W'),
                  const SizedBox(height: 6),
                  _buildDayLabel(''),
                  const SizedBox(height: 6),
                  _buildDayLabel('F'),
                  const SizedBox(height: 6),
                  _buildDayLabel(''),
                  const SizedBox(height: 6),
                  _buildDayLabel(''),
                ],
              ),
              const SizedBox(width: 6),

              // 12 Columns
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  reverse: true, // Scroll to newest weeks by default
                  child: Row(
                    children: weeks.map((week) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Column(
                          children: week.map((cell) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: _buildCell(context, cell),
                            );
                          }).toList(),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDayLabel(String text) {
    return SizedBox(
      height: 14,
      child: Text(
        text,
        style: AppTypography.codeSmall.copyWith(
          color: AppColors.darkTextTertiary,
          fontWeight: FontWeight.w600,
          height: 1.0,
        ),
      ),
    );
  }

  Widget _buildLegendCell(Color color) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildCell(BuildContext context, _HeatmapCellData cell) {
    Color color;
    if (cell.isFuture) {
      color = Colors.transparent;
    } else if (cell.hasSolve) {
      color = AppColors.primary;
    } else {
      color = AppColors.heatmapEmpty;
    }

    final isToday = DateFormatter.isToday(cell.date);

    return Tooltip(
      message:
          '${DateFormatter.formatShort(cell.date)}: ${cell.hasSolve ? 'Solved' : 'No solves'}',
      child: Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
          border: isToday
              ? Border.all(color: const Color(0xFF928049), width: 1.5)
              : null,
        ),
      ),
    );
  }
}

class _HeatmapCellData {
  _HeatmapCellData({
    required this.date,
    required this.isFuture,
    required this.hasSolve,
  });

  final DateTime date;
  final bool isFuture;
  final bool hasSolve;
}
