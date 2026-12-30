import 'dart:async';

import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/core/utils/async_timeout.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/thinking_orb.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_error_mapper.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/github_auth_controller.dart';
import 'package:codeorbit/features/integrations/domain/webview_security_policy.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/leetcode_manual_cookie_dialog.dart';
import 'package:codeorbit/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// In-app WebView screen that allows the user to log into LeetCode directly.
/// Listens for cookie changes to capture LEETCODE_SESSION and csrftoken,
/// validates the session, securely stores it, and triggers account connection.
class LeetCodeLoginWebView extends ConsumerStatefulWidget {
  const LeetCodeLoginWebView({super.key});

  @override
  ConsumerState<LeetCodeLoginWebView> createState() =>
      _LeetCodeLoginWebViewState();
}

class _LeetCodeLoginWebViewState extends ConsumerState<LeetCodeLoginWebView> {
  double _progress = 0;
  bool _isVerifying = false;
  String? _statusMessage;
  bool _hasCaptured = false;
  bool _didPrepareWebView = false;
  InAppWebViewController? _webViewController;

  @override
  void initState() {
    super.initState();
    unawaited(_prepareFreshCookieJar());
  }

  Future<void> _prepareFreshCookieJar() async {
    try {
      final cookieManager = CookieManager.instance();
      await cookieManager.deleteCookies(url: WebUri('https://leetcode.com'));
      await cookieManager.deleteCookies(
        url: WebUri('https://www.leetcode.com'),
      );
    } catch (_) {
      // Best-effort clear; platform WebView continues cleanly either way.
    } finally {
      if (mounted) {
        setState(() => _didPrepareWebView = true);
        unawaited(
          _webViewController?.loadUrl(
            urlRequest: URLRequest(
              url: WebUri('https://leetcode.com/accounts/login/'),
            ),
          ),
        );
      }
    }
  }

  Future<void> _checkCookies() async {
    if (!_didPrepareWebView || _hasCaptured || _isVerifying) return;

    try {
      final currentUrl = await _webViewController?.getUrl();
      final currentPath = currentUrl?.path ?? '';
      final isStillOnLoginForm =
          currentPath == '/accounts/login' || currentPath == '/accounts/login/';

      final cookieManager = CookieManager.instance();
      final cookies = <Cookie>[
        ...await cookieManager.getCookies(url: WebUri('https://leetcode.com')),
        ...await cookieManager.getCookies(
            url: WebUri('https://www.leetcode.com')),
      ];

      String? session;
      String? csrf;

      for (final cookie in cookies) {
        if (cookie.name == 'LEETCODE_SESSION' &&
            cookie.value.toString().isNotEmpty) {
          session = cookie.value.toString();
        } else if (cookie.name == 'csrftoken' &&
            cookie.value.toString().isNotEmpty) {
          csrf = cookie.value.toString();
        }
      }

      if (session != null && session.isNotEmpty) {
        _hasCaptured = true;
        setState(() {
          _isVerifying = true;
          _statusMessage = 'Session detected — validating credentials...';
        });

        final authClient = ref.read(leetCodeAuthClientProvider);
        final validation = await authClient
            .validateSession(
              sessionCookie: session,
              csrfToken: csrf,
            )
            .timeout(AsyncTimeout.networkTimeout);

        if (!validation.isValid ||
            validation.username == null ||
            validation.username!.isEmpty) {
          if (!mounted) return;
          final isAuthReject = validation.errorCode == 'SESSION_EXPIRED';
          setState(() {
            _hasCaptured = false;
            _isVerifying = false;
            _statusMessage = isStillOnLoginForm && isAuthReject
                ? null
                : (validation.message ??
                    'Session verification failed. Please sign in again.');
          });
          return;
        }

        final username = validation.username!;
        setState(() {
          _statusMessage =
              'Connected as @$username! Securing session & starting sync...';
        });

        // Store credentials ONLY in hardware-backed secure storage; never log them.
        final secureStore = ref.read(secureStoreProvider);
        await secureStore.saveLeetCodeSession(
          session: session,
          csrf: csrf ?? '',
        );

        // Immediately persist verified Connected state and clear any prior
        // SESSION_EXPIRED error BEFORE popping so Dashboard updates at once.
        final db = ref.read(databaseProvider);
        await db.connectedAccountDao.markValidatedConnected(
          platform: 'leetcode',
          username: username,
          mode: 'authenticated',
          status: 'connected',
        );
        ref.invalidate(connectedAccountsStreamProvider);

        unawaited(
          ref
              .read(backgroundImportProvider.notifier)
              .startAuthenticatedLeetCodeImport(
                username: username,
                forceRestart: true,
              ),
        );

        if (!mounted) return;
        Navigator.of(context).pop(true);
        AppSnackbar.showSuccess(
          context,
          'Signed in as @$username! Syncing your LeetCode history...',
        );
      }
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _hasCaptured = false;
          _isVerifying = false;
          _statusMessage =
              'Request timed out after 15 seconds. Please try again.';
        });
      }
    } catch (e) {
      AppLogger.instance.debug(
        'leetcode_webview_cookie_check_error',
        feature: 'integrations',
        message: 'Background cookie check failed (${e.runtimeType}).',
      );
      if (mounted && _isVerifying) {
        setState(() {
          _hasCaptured = false;
          _isVerifying = false;
          _statusMessage = LeetCodeErrorMapper.toFriendlyMessage(e);
        });
      }
    }
  }

  void _openManualCookieDialog() {
    showDialog<bool>(
      context: context,
      builder: (context) => const LeetCodeManualCookieDialog(),
    ).then((connected) {
      if ((connected ?? false) && mounted) {
        Navigator.of(context).pop(true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.darkSurface,
        elevation: 0,
        title: Text(
          'LeetCode Sign-In',
          style: AppTypography.headingMedium.copyWith(
            color: AppColors.darkTextPrimary,
          ),
        ),
        actions: [
          AppButton(
            text: 'Paste Cookie',
            variant: AppButtonVariant.text,
            isFullWidth: false,
            icon: Icons.key,
            foregroundColor: AppColors.accent,
            onPressed: _openManualCookieDialog,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: _progress < 1.0
              ? LinearProgressIndicator(
                  value: _progress,
                  backgroundColor: AppColors.darkBorder,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  minHeight: 3,
                )
              : const SizedBox(height: 3),
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Clear explanation of what the LeetCode session cookie is used for
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md16,
                  vertical: AppSpacing.sm8,
                ),
                color: AppColors.primary.withValues(alpha: 0.1),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: AppColors.accent,
                      size: 16,
                    ),
                    const SizedBox(width: AppSpacing.sm8),
                    Expanded(
                      child: Text(
                        '${AppLocalizations.of(context)?.leetCodeSessionExplanation ?? 'Used only on-device to fetch your full LeetCode submission history and source code. Stored encrypted in secure device storage and never logged.'} If SSO fails inside WebView, use Email login or "Paste Cookie".',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.darkTextSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: InAppWebView(
                  onWebViewCreated: (controller) {
                    _webViewController = controller;
                    if (_didPrepareWebView) {
                      unawaited(
                        controller.loadUrl(
                          urlRequest: URLRequest(
                            url: WebUri('https://leetcode.com/accounts/login/'),
                          ),
                        ),
                      );
                    }
                  },
                  initialSettings: InAppWebViewSettings(
                    useShouldOverrideUrlLoading: true,
                    mediaPlaybackRequiresUserGesture: false,
                    javaScriptEnabled: true,
                    cacheEnabled: true,
                    thirdPartyCookiesEnabled: false,
                    allowFileAccess: false,
                    allowContentAccess: false,
                    allowFileAccessFromFileURLs: false,
                    allowUniversalAccessFromFileURLs: false,
                    javaScriptCanOpenWindowsAutomatically: false,
                    supportMultipleWindows: false,
                    mixedContentMode:
                        MixedContentMode.MIXED_CONTENT_NEVER_ALLOW,
                    safeBrowsingEnabled: true,
                    isInspectable: kDebugMode,
                    userAgent:
                        'Mozilla/5.0 (Linux; Android 13; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
                  ),
                  shouldOverrideUrlLoading:
                      (controller, navigationAction) async {
                    final uri = navigationAction.request.url?.uriValue;
                    final allowed =
                        WebViewSecurityPolicy.isAllowedLoginNavigationUri(
                      uri,
                      isMainFrame: navigationAction.isForMainFrame,
                    );
                    if (!allowed) {
                      AppLogger.instance.warning(
                        'leetcode_login_webview_blocked_navigation',
                        feature: 'integrations',
                        message:
                            'Blocked non-allowlisted WebView navigation scheme=${uri?.scheme ?? 'unknown'} host=${uri?.host ?? 'unknown'}',
                      );
                      return NavigationActionPolicy.CANCEL;
                    }
                    return NavigationActionPolicy.ALLOW;
                  },
                  onReceivedServerTrustAuthRequest:
                      (controller, challenge) async {
                    AppLogger.instance.warning(
                      'leetcode_login_webview_tls_rejected',
                      feature: 'integrations',
                      message:
                          'Rejected untrusted TLS certificate for host=${challenge.protectionSpace.host}',
                    );
                    return ServerTrustAuthResponse(
                      action: ServerTrustAuthResponseAction.CANCEL,
                    );
                  },
                  onCreateWindow: (controller, createWindowAction) async =>
                      false,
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
                  onProgressChanged: (controller, progress) {
                    setState(() {
                      _progress = progress / 100;
                    });
                    if (progress > 60) {
                      _checkCookies();
                    }
                  },
                  onLoadStop: (controller, url) async {
                    setState(() {
                      _progress = 1.0;
                    });
                    await _checkCookies();
                  },
                  onUpdateVisitedHistory: (controller, url, isReload) async {
                    await _checkCookies();
                  },
                ),
              ),
            ],
          ),
          if (_isVerifying)
            ColoredBox(
              color: Colors.black.withValues(alpha: 0.75),
              child: Center(
                child: Container(
                  margin: const EdgeInsets.all(AppSpacing.lg24),
                  padding: const EdgeInsets.all(AppSpacing.lg24),
                  decoration: BoxDecoration(
                    color: AppColors.darkSurface,
                    borderRadius: AppRadii.cardRadius,
                    border: Border.all(color: AppColors.darkBorder),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const ThinkingOrb(
                        state: ThinkingOrbState.connecting,
                        size: 56,
                      ),
                      const SizedBox(height: AppSpacing.md16),
                      Text(
                        _statusMessage ?? 'Authenticating...',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.darkTextPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
