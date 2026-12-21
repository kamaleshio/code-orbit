import 'dart:async';

import 'package:codeorbit/app/router.dart';
import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_runStartupSync());
    });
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
    final languageCode =
        ref.watch(userProfileProvider.select((p) => p.languageCode));
    final motionPolicy = ref.watch(motionPolicyProvider);

    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      locale: Locale(languageCode),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.lightThemeFor(languageCode),
      darkTheme: AppTheme.darkThemeFor(languageCode),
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
