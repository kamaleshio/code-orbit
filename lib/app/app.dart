import 'dart:async';

import 'package:codeorbit/app/router.dart';
import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/reminders/data/reminder_scheduler.dart';
import 'package:codeorbit/main.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CodeOrbitApp extends ConsumerStatefulWidget {
  const CodeOrbitApp({super.key});

  @override
  ConsumerState<CodeOrbitApp> createState() => _CodeOrbitAppState();
}

class _CodeOrbitAppState extends ConsumerState<CodeOrbitApp> {
  bool _launchSyncTriggered = false;
  StreamSubscription<String>? _notifTapSub;

  @override
  void initState() {
    super.initState();
    final notifService = ref.read(notificationServiceProvider);
    _notifTapSub =
        notifService.notificationTapPayloads.listen(_routeFromPayload);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_runStartupSync());
      final initialPayload = notifService.takePendingInitialPayload();
      if (initialPayload != null) {
        _routeFromPayload(initialPayload);
      }
    });
  }

  void _routeFromPayload(String payload) {
    if (payload == ReminderScheduler.dailyFocusPayload) {
      appRouter.go('/dashboard?focus=daily');
    } else if (payload == ReminderScheduler.motivationPayload) {
      appRouter.go('/dashboard');
    }
  }

  @override
  void dispose() {
    _notifTapSub?.cancel();
    super.dispose();
  }

  Future<void> _runStartupSync() async {
    if (_launchSyncTriggered || !mounted) return;
    _launchSyncTriggered = true;

    try {
      final db = ref.read(databaseProvider);
      final accounts = await db.connectedAccountDao.getAllAccounts();
      final engine = ref.read(syncEngineProvider);
      for (final account in accounts) {
        if (account.username.trim().isNotEmpty) {
          await engine.syncAccount(platform: account.platform);
        }
      }

      // Validate any stored GitHub token via GET /user on app start.
      // Revoked/invalid tokens (401) are scrubbed and flagged for Reconnect.
      var hasValidGitHubSession = false;
      try {
        final ghUser = await ref.read(gitHubUserFutureProvider.future);
        hasValidGitHubSession = ghUser != null;
      } catch (_) {}

      // Retry any pending GitHub pushes only if GitHub session & repo are valid.
      if (hasValidGitHubSession) {
        final pipeline = ref.read(githubSyncPipelineProvider);
        await pipeline.pushAllPending();
      }
    } catch (_) {
      // Non-blocking startup sync; errors are recorded on account rows cleanly.
    }
  }

  @override
  Widget build(BuildContext context) {
    final motionPolicy = ref.watch(motionPolicyProvider);

    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      locale: const Locale('en'),
      supportedLocales: const [Locale('en')],
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.darkTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      routerConfig: appRouter,
      builder: (context, child) {
        final effective = MotionPolicy(
          reduced: motionPolicy.reduced ||
              (MediaQuery.maybeDisableAnimationsOf(context) ?? false),
        );
        return MotionPolicyScope(
          policy: effective,
          child: child ?? const SizedBox.shrink(),
        );
      },
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
          PointerDeviceKind.stylus,
        },
      ),
    );
  }
}
