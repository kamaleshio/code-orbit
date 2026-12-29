import 'dart:async';
import 'dart:convert';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_error_mapper.dart';
import 'package:codeorbit/features/integrations/domain/leetcode_submission_detector.dart';
import 'package:codeorbit/features/integrations/domain/platform_provider.dart';
import 'package:codeorbit/features/integrations/domain/webview_security_policy.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/rewards/presentation/success_moment_sheet.dart';
import 'package:codeorbit/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Opens a LeetCode problem inside an in-app WebView, observes Accepted
/// submissions (primary network/DOM observer + fallback GraphQL poller),
/// persists once, and auto-pushes to the connected GitHub repository.
class SolveOnLeetCodeScreen extends ConsumerStatefulWidget {
  const SolveOnLeetCodeScreen({super.key});

  @override
  ConsumerState<SolveOnLeetCodeScreen> createState() =>
      _SolveOnLeetCodeScreenState();
}

class _SolveOnLeetCodeScreenState extends ConsumerState<SolveOnLeetCodeScreen> {
  final _queryController = TextEditingController();

  bool _isResolving = false;
  String? _resolveError;
  PlatformProblemDetail? _problem;

  bool _autoPushConsent = true;
  bool _isHandlingAccepted = false;
  bool _acceptedRecorded = false;
  int _attemptCount = 0;
  String? _submissionBanner;
  bool _bannerIsError = false;
  double _loadProgress = 0;

  InAppWebViewController? _webViewController;
  Timer? _fallbackPollTimer;
  String? _baselineLatestSubmissionId;
  late final String _bridgeNonce = WebViewSecurityPolicy.generateBridgeNonce();

  String _buildObserverScript() {
    final encodedNonce = jsonEncode(_bridgeNonce);
    return '''
(function() {
  if (window.__codeOrbitObserverInstalled) return;
  window.__codeOrbitObserverInstalled = true;
  var bridgeNonce = $encodedNonce;

  function readEditorCodeAndLang() {
    try {
      var code = '';
      if (window.monaco && window.monaco.editor) {
        var models = window.monaco.editor.getModels();
        if (models && models.length > 0) {
          code = models[0].getValue() || '';
        }
      }
      if (!code) {
        var lines = document.querySelectorAll('.view-lines .view-line');
        if (lines && lines.length > 0) {
          code = Array.from(lines).map(function(el) { return el.innerText; }).join('\\n');
        }
      }
      var langBtn = document.querySelector('button[id*="lang"], button[data-cy="lang-select"]');
      var lang = langBtn ? (langBtn.innerText || '').trim() : '';
      return { code: code, lang: lang };
    } catch (e) {
      return { code: '', lang: '' };
    }
  }

  function handlePayload(url, data) {
    if (!url || !data || typeof data !== 'object') return;
    if (window.location && window.location.protocol !== 'https:') return;
    if (url.indexOf('/submissions/detail/') !== -1 && url.indexOf('/check/') !== -1) {
      if (data.state === 'SUCCESS' || data.status_code) {
        var editor = readEditorCodeAndLang();
        var payload = Object.assign({}, data, {
          code: data.code || editor.code || '',
          lang: data.lang || data.pretty_lang || editor.lang || '',
          __coBridgeNonce: bridgeNonce
        });
        if (window.flutter_inappwebview && window.flutter_inappwebview.callHandler) {
          window.flutter_inappwebview.callHandler('onLeetCodeCheck', payload);
        }
      }
    }
  }

  var origFetch = window.fetch;
  if (origFetch) {
    window.fetch = function() {
      var args = arguments;
      return origFetch.apply(this, args).then(function(resp) {
        try {
          var url = (typeof args[0] === 'string') ? args[0] : (args[0] && args[0].url) || '';
          if (url.indexOf('/submissions/detail/') !== -1 && url.indexOf('/check/') !== -1) {
            resp.clone().json().then(function(json) {
              handlePayload(url, json);
            }).catch(function() {});
          }
        } catch (e) {}
        return resp;
      });
    };
  }

  var origOpen = XMLHttpRequest.prototype.open;
  XMLHttpRequest.prototype.open = function(method, url) {
    this.__coUrl = url;
    return origOpen.apply(this, arguments);
  };
  var origSend = XMLHttpRequest.prototype.send;
  XMLHttpRequest.prototype.send = function() {
    this.addEventListener('load', function() {
      try {
        if (this.__coUrl && this.__coUrl.indexOf('/submissions/detail/') !== -1 && this.__coUrl.indexOf('/check/') !== -1) {
          var json = JSON.parse(this.responseText);
          handlePayload(this.__coUrl, json);
        }
      } catch (e) {}
    });
    return origSend.apply(this, arguments);
  };
})();
''';
  }

  @override
  void dispose() {
    _fallbackPollTimer?.cancel();
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _openProblem() async {
    final query = _queryController.text.trim();
    if (query.isEmpty) {
      setState(() {
        _resolveError =
            'Enter a LeetCode URL, slug (e.g. two-sum), number, or title.';
      });
      return;
    }

    setState(() {
      _isResolving = true;
      _resolveError = null;
    });

    try {
      final client = ref.read(leetCodePublicClientProvider);
      final detail = await client.resolveProblem(query);
      if (!mounted) return;
      if (detail == null) {
        setState(() {
          _isResolving = false;
          _resolveError =
              'Problem not found on LeetCode. Try a slug like "two-sum" or problem URL.';
        });
        return;
      }

      // Snapshot baseline most-recent submission so fallback polling ignores prior solves.
      await _captureBaselineSubmission(detail.titleSlug);

      if (!mounted) return;
      setState(() {
        _isResolving = false;
        _problem = detail;
        _acceptedRecorded = false;
        _attemptCount = 0;
        _submissionBanner =
            'Submit your solution in LeetCode below. Only Accepted submissions push.';
        _bannerIsError = false;
      });
      _startFallbackPolling();
    } catch (e) {
      if (mounted) {
        setState(() {
          _isResolving = false;
          _resolveError = LeetCodeErrorMapper.toFriendlyMessage(e);
        });
      }
    }
  }

  Future<void> _captureBaselineSubmission(String slug) async {
    try {
      final db = ref.read(databaseProvider);
      final account =
          await db.connectedAccountDao.getAccountByPlatform('leetcode');
      if (account == null) return;
      final client = ref.read(leetCodePublicClientProvider);
      final recent = await client
          .fetchRecentAcceptedSubmissions(account.username, limit: 5);
      final matching = recent.where((s) => s.problemSlug == slug).toList();
      if (matching.isNotEmpty) {
        _baselineLatestSubmissionId = matching.first.id;
      }
    } catch (_) {}
  }

  void _startFallbackPolling() {
    _fallbackPollTimer?.cancel();
    _fallbackPollTimer = Timer.periodic(
      const Duration(seconds: 6),
      (_) => _pollRecentAcceptedFallback(),
    );
  }

  Future<void> _pollRecentAcceptedFallback({bool manual = false}) async {
    final problem = _problem;
    if (problem == null || _acceptedRecorded || _isHandlingAccepted) return;

    try {
      String? username;
      final db = ref.read(databaseProvider);
      final account =
          await db.connectedAccountDao.getAccountByPlatform('leetcode');
      username = account?.username;

      // Also check WebView logged-in user if no synced username is stored.
      if ((username == null || username.isEmpty) &&
          _webViewController != null) {
        final currentUri = (await _webViewController!.getUrl())?.uriValue;
        if (!WebViewSecurityPolicy.isTrustedLeetCodeUri(currentUri)) {
          return;
        }
        final res = await _webViewController!.evaluateJavascript(
          source: '''
            (async function() {
              try {
                var r = await fetch('/graphql', {
                  method: 'POST',
                  headers: {'Content-Type': 'application/json'},
                  body: JSON.stringify({query: 'query { userStatus { isSignedIn username } }'})
                });
                var j = await r.json();
                return j && j.data && j.data.userStatus && j.data.userStatus.isSignedIn
                  ? j.data.userStatus.username : '';
              } catch(e) { return ''; }
            })();
          ''',
        );
        if (res is String && res.trim().isNotEmpty) {
          username = res.trim();
        }
      }

      if (username == null || username.isEmpty) {
        if (manual && mounted) {
          AppSnackbar.showInfo(
            context,
            'Sign in inside LeetCode above and submit your solution.',
          );
        }
        return;
      }

      final client = ref.read(leetCodePublicClientProvider);
      final recent =
          await client.fetchRecentAcceptedSubmissions(username, limit: 5);
      final latestMatch = recent
          .where((s) =>
              s.problemSlug.toLowerCase() == problem.titleSlug.toLowerCase())
          .firstOrNull;

      if (latestMatch != null &&
          latestMatch.id != _baselineLatestSubmissionId) {
        final editorInfo = await _readCodeFromWebView();
        await _handleSubmissionCheck(
          LeetCodeSubmissionCheckEvent(
            state: 'SUCCESS',
            statusMsg: 'Accepted',
            statusCode: 10,
            submissionId: latestMatch.id,
            language: editorInfo.lang ?? latestMatch.language,
            code: editorInfo.code,
            timestampSeconds:
                latestMatch.solvedAt.millisecondsSinceEpoch ~/ 1000,
          ),
        );
      } else if (manual && mounted) {
        AppSnackbar.showInfo(
          context,
          'No new Accepted submission detected yet for ${problem.title}.',
        );
      }
    } catch (_) {}
  }

  Future<({String? code, String? lang})> _readCodeFromWebView() async {
    if (_webViewController == null) return (code: null, lang: null);
    try {
      final currentUri = (await _webViewController!.getUrl())?.uriValue;
      if (!WebViewSecurityPolicy.isTrustedLeetCodeUri(currentUri)) {
        return (code: null, lang: null);
      }
      final raw = await _webViewController!.evaluateJavascript(
        source: '''
          (function() {
            var code = '';
            if (window.monaco && window.monaco.editor) {
              var models = window.monaco.editor.getModels();
              if (models && models.length > 0) code = models[0].getValue() || '';
            }
            var btn = document.querySelector('button[id*="lang"], button[data-cy="lang-select"]');
            var lang = btn ? (btn.innerText || '').trim() : '';
            return JSON.stringify({ code: code, lang: lang });
          })();
        ''',
      );
      if (raw is String && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        final code = (decoded['code'] as String?)?.trim();
        final lang = (decoded['lang'] as String?)?.trim();
        return (
          code: code != null && code.isNotEmpty ? code : null,
          lang: lang != null && lang.isNotEmpty ? lang : null,
        );
      }
    } catch (_) {}
    return (code: null, lang: null);
  }

  Future<void> _handleSubmissionCheck(
      LeetCodeSubmissionCheckEvent event) async {
    if (!event.isCompleted || !mounted || _problem == null) return;

    if (!event.isAccepted) {
      setState(() {
        _attemptCount++;
        _submissionBanner =
            'Attempt #$_attemptCount (${event.statusMsg.isNotEmpty ? event.statusMsg : 'Not Accepted'}) — only Accepted submissions push.';
        _bannerIsError = true;
      });
      return;
    }

    if (_isHandlingAccepted || _acceptedRecorded) return;
    _isHandlingAccepted = true;
    _acceptedRecorded = true;
    _fallbackPollTimer?.cancel();

    final attemptNumber = _attemptCount + 1;
    var shouldPushNow = _autoPushConsent;
    final repoSettings = ref.read(repoSettingsStreamProvider).valueOrNull;
    final hasRepo = repoSettings != null &&
        repoSettings.repoOwner.isNotEmpty &&
        repoSettings.repoName.isNotEmpty;

    if (shouldPushNow && hasRepo && mounted) {
      final prefs = await SharedPreferences.getInstance();
      final consented = prefs.getBool('github_push_consent_granted') ?? false;
      if (!consented && mounted) {
        final decision = await showDialog<String>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppColors.darkSurface,
            title: Text(
              'Push to your GitHub repo?',
              style: AppTypography.headingMedium
                  .copyWith(color: AppColors.darkTextPrimary),
            ),
            content: Text(
              'Accepted code and README for "${_problem!.title}" will be uploaded ONLY to your own GitHub repository ${repoSettings.repoOwner}/${repoSettings.repoName}.',
              style: AppTypography.bodyMedium
                  .copyWith(color: AppColors.darkTextSecondary),
            ),
            actions: [
              AppButton(
                text: 'Save Locally',
                variant: AppButtonVariant.text,
                isFullWidth: false,
                foregroundColor: AppColors.darkTextSecondary,
                onPressed: () => Navigator.of(ctx).pop('local'),
              ),
              AppButton(
                text: 'Push Once',
                variant: AppButtonVariant.text,
                isFullWidth: false,
                onPressed: () => Navigator.of(ctx).pop('once'),
              ),
              AppButton(
                text: 'Always Allow',
                isFullWidth: false,
                onPressed: () => Navigator.of(ctx).pop('always'),
              ),
            ],
          ),
        );
        if (decision == 'always') {
          await prefs.setBool('github_push_consent_granted', true);
        } else if (decision != 'once') {
          shouldPushNow = false;
        }
      }
    }

    if (mounted) {
      setState(() {
        _submissionBanner = shouldPushNow
            ? 'Accepted! Saving solve and pushing to GitHub...'
            : 'Accepted! Saving solve locally...';
        _bannerIsError = false;
      });
    }

    final db = ref.read(databaseProvider);
    final pipeline = ref.read(githubSyncPipelineProvider);
    final recorder = LeetCodeSolveRecorder(
      db: db,
      githubPipeline: pipeline,
    );

    final outcome = await recorder.recordAcceptedAndPush(
      problem: _problem!,
      submission: event,
      attemptNumber: attemptNumber,
      autoPushToGitHub: shouldPushNow,
    );

    ref.invalidate(allActivitiesStreamProvider);

    if (!mounted) return;
    setState(() {
      _isHandlingAccepted = false;
      if (outcome.pushed) {
        _submissionBanner =
            'Accepted and pushed to ${outcome.repoFullName ?? 'GitHub'}!';
        _bannerIsError = false;
      } else if (outcome.pendingPush) {
        _submissionBanner =
            'Accepted! Saved locally and queued for GitHub retry.';
        _bannerIsError = false;
      } else {
        _submissionBanner = 'Accepted and saved locally!';
        _bannerIsError = false;
      }
    });

    final stats = ref.read(dashboardStatsProvider);
    await SuccessMomentSheet.show(
      context,
      problemTitle: _problem!.title,
      difficulty: _problem!.difficulty,
      topic: _problem!.tags.isNotEmpty ? _problem!.tags.first : 'General',
      pushedToRepo: outcome.pushed ? outcome.repoFullName : null,
      commitUrl: outcome.pushed ? outcome.commitUrl : null,
      pendingPush: outcome.pendingPush,
      streakDays: stats.currentStreak,
    );
  }

  @override
  Widget build(BuildContext context) {
    final repoSettings = ref.watch(repoSettingsStreamProvider).valueOrNull;
    final hasRepoConfigured = repoSettings != null &&
        repoSettings.repoOwner.isNotEmpty &&
        repoSettings.repoName.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        title: Text(
          _problem?.title ?? 'Solve on LeetCode',
          style: AppTypography.headingMedium.copyWith(
            color: AppColors.darkTextPrimary,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (_problem != null)
            AppButton(
              text: 'Check',
              variant: AppButtonVariant.text,
              isFullWidth: false,
              icon: Icons.refresh_rounded,
              onPressed: () => _pollRecentAcceptedFallback(manual: true),
            ),
        ],
      ),
      body: _problem == null
          ? _buildProblemPicker(repoSettings, hasRepoConfigured)
          : _buildWebViewStage(),
    );
  }

  Widget _buildProblemPicker(
    RepoSettingsEntry? repoSettings,
    bool hasRepoConfigured,
  ) {
    return SafeArea(
      child: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Open a LeetCode Problem',
                  style: AppTypography.headingSmall.copyWith(
                    color: AppColors.darkTextPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs4),
                Text(
                  'Paste a LeetCode link, slug (e.g. two-sum), problem number (e.g. 1), or title.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.darkTextSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md16),
                TextField(
                  controller: _queryController,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.darkTextPrimary,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Problem URL, slug, number, or title',
                    hintText: 'https://leetcode.com/problems/two-sum/ or 1',
                  ),
                  onSubmitted: (_) => _openProblem(),
                ),
                if (_resolveError != null) ...[
                  const SizedBox(height: AppSpacing.sm8),
                  Text(
                    _resolveError!,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(
                    'Auto-push Accepted code to GitHub',
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                  subtitle: Text(
                    hasRepoConfigured && repoSettings != null
                        ? 'Will ask and push your accepted solution & README to ${repoSettings.repoOwner}/${repoSettings.repoName}.'
                        : 'No GitHub repo configured yet. Will save locally until you connect GitHub.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.darkTextSecondary,
                    ),
                  ),
                  value: _autoPushConsent,
                  activeColor: AppColors.primary,
                  onChanged: (v) => setState(() => _autoPushConsent = v),
                ),
                const SizedBox(height: AppSpacing.md16),
                AppButton(
                  text:
                      _isResolving ? 'Finding problem...' : 'Open on LeetCode',
                  isLoading: _isResolving,
                  icon: Icons.open_in_browser_rounded,
                  onPressed: _isResolving ? null : _openProblem,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWebViewStage() {
    final problem = _problem!;
    return Column(
      children: [
        if (_submissionBanner != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md16,
              vertical: AppSpacing.sm8,
            ),
            color: _bannerIsError
                ? AppColors.error.withValues(alpha: 0.14)
                : AppColors.darkSurface,
            child: Row(
              children: [
                Icon(
                  _acceptedRecorded
                      ? Icons.check_circle_rounded
                      : (_bannerIsError
                          ? Icons.error_outline_rounded
                          : Icons.info_outline_rounded),
                  size: 18,
                  color: _acceptedRecorded
                      ? AppColors.success
                      : (_bannerIsError ? AppColors.error : AppColors.primary),
                ),
                const SizedBox(width: AppSpacing.sm8),
                Expanded(
                  child: Text(
                    _submissionBanner!,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (_loadProgress < 1.0)
          LinearProgressIndicator(
            value: _loadProgress,
            minHeight: 2,
            backgroundColor: AppColors.darkSurface,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        Expanded(
          child: Stack(
            children: [
              InAppWebView(
                initialUrlRequest: URLRequest(
                  url: WebUri.uri(
                    WebViewSecurityPolicy.resolveSafeProblemInitialUri(
                      problem.problemUrl,
                      problem.titleSlug,
                    ),
                  ),
                ),
                initialSettings: InAppWebViewSettings(
                  useShouldOverrideUrlLoading: true,
                  javaScriptEnabled: true,
                  domStorageEnabled: true,
                  thirdPartyCookiesEnabled: false,
                  allowFileAccess: false,
                  allowContentAccess: false,
                  allowFileAccessFromFileURLs: false,
                  allowUniversalAccessFromFileURLs: false,
                  javaScriptCanOpenWindowsAutomatically: false,
                  supportMultipleWindows: false,
                  mixedContentMode: MixedContentMode.MIXED_CONTENT_NEVER_ALLOW,
                  safeBrowsingEnabled: true,
                  isInspectable: kDebugMode,
                ),
                shouldOverrideUrlLoading: (controller, navigationAction) async {
                  final uri = navigationAction.request.url?.uriValue;
                  final allowed =
                      WebViewSecurityPolicy.isAllowedSolveNavigationUri(
                    uri,
                    isMainFrame: navigationAction.isForMainFrame,
                  );
                  if (!allowed) {
                    AppLogger.instance.warning(
                      'solve_webview_blocked_navigation',
                      feature: 'integrations',
                      message:
                          'Blocked non-allowlisted navigation scheme=${uri?.scheme ?? 'unknown'} host=${uri?.host ?? 'unknown'}',
                    );
                    return NavigationActionPolicy.CANCEL;
                  }
                  return NavigationActionPolicy.ALLOW;
                },
                onReceivedServerTrustAuthRequest:
                    (controller, challenge) async {
                  AppLogger.instance.warning(
                    'solve_webview_tls_rejected',
                    feature: 'integrations',
                    message:
                        'Rejected untrusted TLS certificate for host=${challenge.protectionSpace.host}',
                  );
                  return ServerTrustAuthResponse(
                    action: ServerTrustAuthResponseAction.CANCEL,
                  );
                },
                onCreateWindow: (controller, createWindowAction) async => false,
                onGeolocationPermissionsShowPrompt:
                    (controller, origin) async =>
                        GeolocationPermissionShowPromptResponse(
                  origin: origin,
                  allow: false,
                  retain: false,
                ),
                onPermissionRequest: (controller, request) async =>
                    PermissionResponse(
                  resources: request.resources,
                  action: PermissionResponseAction.DENY,
                ),
                onWebViewCreated: (controller) {
                  _webViewController = controller;
                  controller.addJavaScriptHandler(
                    handlerName: 'onLeetCodeCheck',
                    callback: (args) async {
                      if (args.isEmpty) return null;
                      final currentUri = (await controller.getUrl())?.uriValue;
                      final validated =
                          WebViewSecurityPolicy.validateSubmissionBridgePayload(
                        currentPageUri: currentUri,
                        expectedNonce: _bridgeNonce,
                        rawArg: args.first,
                      );
                      if (validated == null) {
                        AppLogger.instance.warning(
                          'solve_webview_rejected_bridge_call',
                          feature: 'integrations',
                          message:
                              'Rejected untrusted or malformed onLeetCodeCheck call from host=${currentUri?.host ?? 'unknown'}',
                        );
                        return null;
                      }
                      unawaited(
                        _handleSubmissionCheck(
                          LeetCodeSubmissionCheckEvent.fromJson(validated),
                        ),
                      );
                      return null;
                    },
                  );
                },
                onProgressChanged: (_, progress) {
                  if (mounted) {
                    setState(() => _loadProgress = progress / 100.0);
                  }
                },
                onLoadStop: (controller, url) async {
                  final loadedUri = url?.uriValue;
                  if (!WebViewSecurityPolicy.isTrustedLeetCodeUri(loadedUri)) {
                    return;
                  }
                  await controller.evaluateJavascript(
                    source: _buildObserverScript(),
                  );
                },
              ),
              if (_isHandlingAccepted)
                ColoredBox(
                  color: Colors.black.withValues(alpha: 0.55),
                  child: const Center(child: OrbitLoader(size: 48)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
