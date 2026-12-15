import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:codeorbit/core/theme/app_radii.dart';
import 'package:codeorbit/core/theme/app_spacing.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/core/widgets/app_snackbar.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/domain/webview_security_policy.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/integrations/presentation/leetcode_manual_cookie_dialog.dart';
import 'package:flutter/material.dart';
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

  Future<void> _checkCookies() async {
    if (_hasCaptured || _isVerifying) return;

    try {
      final cookieManager = CookieManager.instance();
      final cookies = await cookieManager.getCookies(
        url: WebUri('https://leetcode.com'),
      );

      String? session;
      String? csrf;

      for (final cookie in cookies) {
        if (cookie.name == 'LEETCODE_SESSION') {
          session = cookie.value.toString();
        } else if (cookie.name == 'csrftoken') {
          csrf = cookie.value.toString();
        }
      }

      if (session != null && session.isNotEmpty) {
        _hasCaptured = true;
        setState(() {
          _isVerifying = true;
          _statusMessage = 'Session detected! Verifying credentials...';
        });

        final authClient = ref.read(leetCodeAuthClientProvider);
        final isValid = await authClient.checkSession(
          sessionCookie: session,
          csrfToken: csrf,
        );

        if (!isValid) {
          if (!mounted) return;
          setState(() {
            _hasCaptured = false;
            _isVerifying = false;
            _statusMessage =
                'Session verification failed. Please try logging in again.';
          });
          return;
        }

        final username = await authClient.getAuthenticatedUsername(
          sessionCookie: session,
          csrfToken: csrf,
        );

        if (username == null || username.isEmpty) {
          if (!mounted) return;
          setState(() {
            _hasCaptured = false;
            _isVerifying = false;
            _statusMessage = 'Could not retrieve username.';
          });
          return;
        }

        setState(() {
          _statusMessage = 'Verified @$username! Importing full history...';
        });

        // Store credentials in hardware-backed secure storage
        final secureStore = SecureStore();
        await secureStore.saveLeetCodeSession(
          session: session,
          csrf: csrf ?? '',
        );

        final engine = ref.read(syncEngineProvider);
        final result = await engine.connectAndInitialImport(
          platform: 'leetcode',
          username: username,
          mode: 'authenticated',
        );

        if (!mounted) return;

        if (result.success) {
          ref.invalidate(connectedAccountsStreamProvider);
          Navigator.of(context).pop(true);
          AppSnackbar.showSuccess(
            context,
            'LeetCode Authenticated! Imported ${result.importedCount} solves with code.',
          );
        } else {
          setState(() {
            _hasCaptured = false;
            _isVerifying = false;
            _statusMessage = 'Import failed: ${result.error}';
          });
        }
      }
    } catch (e) {
      AppLogger.instance.debug(
        'leetcode_webview_cookie_check_error',
        feature: 'integrations',
        message: 'Background cookie check failed (${e.runtimeType}).',
      );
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
          TextButton.icon(
            icon: const Icon(Icons.key, color: AppColors.accent, size: 18),
            label: Text(
              'Paste Cookie',
              style:
                  AppTypography.labelMedium.copyWith(color: AppColors.accent),
            ),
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
              // Notice banner explaining SSO limitations honestly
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
                        'Google/GitHub SSO may be blocked by Cloudflare inside embedded views. If so, use Email login or "Paste Cookie".',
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
                  initialUrlRequest: URLRequest(
                    url: WebUri('https://leetcode.com/accounts/login/'),
                  ),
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
                      const OrbitLoader(size: 56),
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
