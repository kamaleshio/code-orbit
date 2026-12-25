import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/services/error_spike_tracker.dart';
import 'package:codeorbit/core/services/health_service.dart';
import 'package:codeorbit/core/services/latency_tracker.dart';
import 'package:codeorbit/core/services/log_rotation_service.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/app_state_view.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/responsive_container.dart';
import 'package:codeorbit/core/widgets/skeleton_system.dart';
import 'package:codeorbit/features/settings/presentation/widgets/diagnostics_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

final logRotationServiceProvider = Provider<LogRotationService>((ref) {
  return LogRotationService();
});

class DiagnosticsScreen extends ConsumerStatefulWidget {
  const DiagnosticsScreen({super.key});

  @override
  ConsumerState<DiagnosticsScreen> createState() => _DiagnosticsScreenState();
}

class _DiagnosticsScreenState extends ConsumerState<DiagnosticsScreen> {
  HealthCheckResult? _healthResult;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _runCheck();
  }

  Future<void> _runCheck() async {
    setState(() => _isLoading = true);
    try {
      final service = ref.read(healthServiceProvider);
      final result = await service.performHealthCheck();
      if (mounted) {
        setState(() {
          _healthResult = result;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _exportDiagnostics() async {
    final health = _healthResult;
    final logService = ref.read(logRotationServiceProvider);
    final logs = await logService.getCombinedLogs();

    final report = StringBuffer()
      ..writeln('=== CODE ORBIT DIAGNOSTICS REPORT ===')
      ..writeln('Generated: ${DateTime.now().toUtc().toIso8601String()}')
      ..writeln('App: ${AppStrings.appName} v${AppStrings.appVersion}')
      ..writeln(
        'Health: ${(health?.isHealthy ?? false) ? 'HEALTHY' : 'DEGRADED'}',
      )
      ..writeln('SQLite PRAGMA quick_check: ${health?.dbIntegrity}')
      ..writeln('Drift Schema Version: ${health?.schemaVersion}')
      ..writeln('Notification Status: ${health?.notificationStatus}')
      ..writeln(
        'Disk Headroom: ${health?.availableDiskSpaceMb != null ? '${health!.availableDiskSpaceMb} MB' : 'Unknown'}',
      )
      ..writeln('Session Total: ${health?.sessionStats.totalSessions}')
      ..writeln('Crash-Free Rate: ${health?.sessionStats.crashFreeRate}%')
      ..writeln('Error Spike Active: ${health?.hasErrorSpike}')
      ..writeln('\n=== LATENCIES (P50 / P95) ===');

    for (final entry in LatencyTracker.instance.getAllSummaries().entries) {
      report.writeln(
        '${entry.key}: count=${entry.value.count}, p50=${entry.value.p50Ms}ms, p95=${entry.value.p95Ms}ms',
      );
    }

    report
      ..writeln('\n=== STRUCTURED LOGS ===')
      ..writeln(
        logs.isNotEmpty
            ? logs
            : AppLogger.instance.recentLogs
                .map((r) => r.toJsonString())
                .join('\n'),
      );

    try {
      await Share.share(
        report.toString(),
        subject: 'Code Orbit Diagnostic Export',
      );
    } catch (_) {
      if (mounted) {
        AppSnackbar.showError(
          context,
          'Could not export diagnostics right now. Please try again.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasSpike = ref.watch(errorSpikeProvider);
    final summaries = LatencyTracker.instance.getAllSummaries();
    final logs = AppLogger.instance.recentLogs.reversed.take(30).toList();

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: const Text('Diagnostics & Health'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Run diagnostics',
            onPressed: _isLoading ? null : _runCheck,
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: _isLoading && _healthResult == null
              ? const DiagnosticsSkeleton()
              : OrbitPullRefreshView(
                  onRefresh: _runCheck,
                  isRefreshing: _isLoading && _healthResult != null,
                  child: _healthResult == null
                      ? LayoutBuilder(
                          builder: (context, constraints) =>
                              SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight,
                              ),
                              child: AppStateView(
                                kind: AppStateKind.unexpected,
                                title: 'Diagnostics unavailable',
                                message:
                                    'Pull down to refresh or tap Retry to run system checks.',
                                onAction: _runCheck,
                              ),
                            ),
                          ),
                        )
                      : ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: AppSpacing.pagePadding,
                          children: [
                            if (hasSpike) ...[
                              _buildAlertBanner(),
                              const SizedBox(height: AppSpacing.md16),
                            ],
                            HealthOverviewCard(health: _healthResult),
                            const SizedBox(height: AppSpacing.md16),
                            IntegrationsDiagnosticsCard(
                              leetCodeStatus:
                                  _healthResult?.integrations?.leetCodeStatus ??
                                      'Disconnected',
                              codeforcesStatus: _healthResult
                                      ?.integrations?.codeforcesStatus ??
                                  'Disconnected',
                              gitHubStatus:
                                  _healthResult?.integrations?.gitHubStatus ??
                                      'Unconfigured',
                              pendingPushQueueLength: _healthResult
                                      ?.integrations?.pendingPushQueueLength ??
                                  0,
                            ),
                            const SizedBox(height: AppSpacing.md16),
                            LatencySummaryCard(summaries: summaries),
                            const SizedBox(height: AppSpacing.md16),
                            RecentLogsViewerCard(logs: logs),
                            const SizedBox(height: AppSpacing.xl24),
                            AppButton(
                              text: 'Export Diagnostics & Logs',
                              icon: Icons.share_rounded,
                              onPressed: _exportDiagnostics,
                            ),
                            const SizedBox(height: AppSpacing.xl28),
                          ],
                        ),
                ),
        ),
      ),
    );
  }

  Widget _buildAlertBanner() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.15),
        border: Border.all(color: AppColors.error),
        borderRadius: AppRadii.cardRadius,
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.error),
          const SizedBox(width: AppSpacing.sm8),
          Expanded(
            child: Text(
              'Elevated error rate (>5 errors in 10m). Anonymized diagnostics ready to export.',
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
