class ActivityStatsSummary {
  const ActivityStatsSummary({
    required this.totalCount,
    required this.totalMinutes,
    required this.easyCount,
    required this.mediumCount,
    required this.hardCount,
  });

  final int totalCount;
  final int totalMinutes;
  final int easyCount;
  final int mediumCount;
  final int hardCount;

  static const empty = ActivityStatsSummary(
    totalCount: 0,
    totalMinutes: 0,
    easyCount: 0,
    mediumCount: 0,
    hardCount: 0,
  );
}
