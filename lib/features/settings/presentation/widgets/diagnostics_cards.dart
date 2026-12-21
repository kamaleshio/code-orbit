import 'package:codeorbit/core/services/health_service.dart';
import 'package:codeorbit/core/services/latency_tracker.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:flutter/material.dart';

Widget diagnosticsRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.bodySmall),
        Text(value, style: AppTypography.codeSmall),
      ],
    ),
  );
}

class HealthOverviewCard extends StatelessWidget {
  const HealthOverviewCard({super.key, this.health});

  final HealthCheckResult? health;

  @override
  Widget build(BuildContext context) {
    final isHealthy = health?.isHealthy ?? false;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('System Status', style: AppTypography.headingSmall),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (isHealthy ? AppColors.success : AppColors.error)
                      .withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isHealthy ? 'HEALTHY' : 'DEGRADED',
                  style: AppTypography.labelSmall.copyWith(
                    color: isHealthy ? AppColors.success : AppColors.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md12),
          diagnosticsRow(
            'SQLite PRAGMA quick_check',
            health?.dbIntegrity ?? 'Unknown',
          ),
          diagnosticsRow(
            'Drift Schema Version',
            'v${health?.schemaVersion ?? 0}',
          ),
          diagnosticsRow(
            'Notifications',
            health?.notificationStatus ?? 'Unknown',
          ),
          diagnosticsRow(
            'Disk Headroom',
            health?.availableDiskSpaceMb != null
                ? '${health!.availableDiskSpaceMb} MB'
                : 'Unknown',
          ),
          diagnosticsRow(
            'Total Sessions',
            '${health?.sessionStats.totalSessions ?? 0}',
          ),
          diagnosticsRow(
            'Crash-Free Rate',
            '${health?.sessionStats.crashFreeRate ?? 100}%',
          ),
        ],
      ),
    );
  }
}

class LatencySummaryCard extends StatelessWidget {
  const LatencySummaryCard({super.key, required this.summaries});

  final Map<String, LatencySummary> summaries;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Latency Profiler (p50 / p95)',
            style: AppTypography.headingSmall,
          ),
          const SizedBox(height: AppSpacing.sm8),
          if (summaries.isEmpty)
            Text(
              'No latency measurements recorded yet.',
              style: AppTypography.bodySmall,
            )
          else
            ...summaries.entries.map(
              (e) => diagnosticsRow(
                e.key,
                'p50: ${e.value.p50Ms}ms | p95: ${e.value.p95Ms}ms',
              ),
            ),
        ],
      ),
    );
  }
}

class RecentLogsViewerCard extends StatelessWidget {
  const RecentLogsViewerCard({super.key, required this.logs});

  final List<LogRecord> logs;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recent Structured Logs', style: AppTypography.headingSmall),
          const SizedBox(height: AppSpacing.sm8),
          if (logs.isEmpty)
            Text(
              'Log buffer is currently empty.',
              style: AppTypography.bodySmall,
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 180),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: logs.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final log = logs[index];
                  final msText =
                      log.durationMs != null ? ' (${log.durationMs}ms)' : '';
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      '[${log.level.name}] ${log.event}$msText',
                      style: AppTypography.codeSmall,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class IntegrationsDiagnosticsCard extends StatelessWidget {
  const IntegrationsDiagnosticsCard({
    super.key,
    this.leetCodeStatus = 'Disconnected',
    this.leetCodeBreaker = 'Closed (Healthy)',
    this.codeforcesStatus = 'Disconnected',
    this.codeforcesBreaker = 'Closed (Healthy)',
    this.gitHubStatus = 'Unconfigured',
    this.pendingPushQueueLength = 0,
    this.backgroundSyncStatus = 'Active (15m)',
  });

  final String leetCodeStatus;
  final String leetCodeBreaker;
  final String codeforcesStatus;
  final String codeforcesBreaker;
  final String gitHubStatus;
  final int pendingPushQueueLength;
  final String backgroundSyncStatus;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Integrations Health', style: AppTypography.headingSmall),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'REDACTED (0 SECRETS)',
                  style: AppTypography.codeSmall.copyWith(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md12),
          diagnosticsRow('LeetCode Provider', leetCodeStatus),
          diagnosticsRow('LeetCode Breaker', leetCodeBreaker),
          const Divider(),
          diagnosticsRow('Codeforces Provider', codeforcesStatus),
          diagnosticsRow('Codeforces Breaker', codeforcesBreaker),
          const Divider(),
          diagnosticsRow('GitHub Push Target', gitHubStatus),
          diagnosticsRow('Pending Push Queue', '$pendingPushQueueLength items'),
          diagnosticsRow('Background Sync', backgroundSyncStatus),
        ],
      ),
    );
  }
}
