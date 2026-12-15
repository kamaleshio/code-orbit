import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

/// Structured outcome of credential and WebView session cleanup so UI and
/// callers can detect partial or complete cleanup failures without leaking
/// secrets in error messages.
class SessionWipeResult {
  const SessionWipeResult({
    required this.secureStoreCleared,
    required this.webViewCookiesCleared,
    required this.webViewStorageCleared,
    this.failedSteps = const [],
  });

  final bool secureStoreCleared;
  final bool webViewCookiesCleared;
  final bool webViewStorageCleared;
  final List<String> failedSteps;

  bool get isCompleteSuccess =>
      secureStoreCleared &&
      webViewCookiesCleared &&
      webViewStorageCleared &&
      failedSteps.isEmpty;

  String get failureSummary => failedSteps.join(', ');
}

/// Wipes embedded WebView cookies, site storage, and Keystore/Keychain tokens.
class SessionWipeService {
  const SessionWipeService({
    SecureStore? secureStore,
    Future<void> Function()? clearWebViewOverride,
    Future<void> Function()? deleteCookiesOverride,
    Future<void> Function()? deleteStorageOverride,
  })  : _secureStore = secureStore,
        _clearWebViewOverride = clearWebViewOverride,
        _deleteCookiesOverride = deleteCookiesOverride,
        _deleteStorageOverride = deleteStorageOverride;

  final SecureStore? _secureStore;
  final Future<void> Function()? _clearWebViewOverride;
  final Future<void> Function()? _deleteCookiesOverride;
  final Future<void> Function()? _deleteStorageOverride;

  Future<SessionWipeResult> clearWebViewData() async {
    if (_clearWebViewOverride != null) {
      try {
        await _clearWebViewOverride();
        return const SessionWipeResult(
          secureStoreCleared: true,
          webViewCookiesCleared: true,
          webViewStorageCleared: true,
        );
      } catch (e) {
        AppLogger.instance.error(
          'webview_wipe_override_failed',
          feature: 'security',
          message: 'WebView data wipe failed (${e.runtimeType}).',
        );
        return const SessionWipeResult(
          secureStoreCleared: true,
          webViewCookiesCleared: false,
          webViewStorageCleared: false,
          failedSteps: ['webview_data'],
        );
      }
    }

    var cookiesCleared = false;
    var storageCleared = kIsWeb;
    final failures = <String>[];

    try {
      if (_deleteCookiesOverride != null) {
        await _deleteCookiesOverride();
      } else {
        await CookieManager.instance().deleteAllCookies();
      }
      cookiesCleared = true;
    } catch (e) {
      failures.add('webview_cookies');
      AppLogger.instance.error(
        'webview_cookie_wipe_failed',
        feature: 'security',
        message: 'Failed to clear WebView cookies (${e.runtimeType}).',
      );
    }

    if (!kIsWeb) {
      try {
        if (_deleteStorageOverride != null) {
          await _deleteStorageOverride();
        } else {
          await WebStorageManager.instance().deleteAllData();
        }
        storageCleared = true;
      } catch (e) {
        failures.add('webview_storage');
        AppLogger.instance.error(
          'webview_storage_wipe_failed',
          feature: 'security',
          message: 'Failed to clear WebView storage (${e.runtimeType}).',
        );
      }
    }

    return SessionWipeResult(
      secureStoreCleared: true,
      webViewCookiesCleared: cookiesCleared,
      webViewStorageCleared: storageCleared,
      failedSteps: failures,
    );
  }

  Future<SessionWipeResult> wipeAllSessionsAndCredentials() async {
    var secureStoreCleared = false;
    final failures = <String>[];

    try {
      await (_secureStore ?? SecureStore()).deleteAllCredentials();
      secureStoreCleared = true;
    } catch (e) {
      failures.add('secure_store');
      AppLogger.instance.error(
        'secure_store_wipe_failed',
        feature: 'security',
        message: 'Failed to delete secure credentials (${e.runtimeType}).',
      );
    }

    final webViewResult = await clearWebViewData();
    failures.addAll(webViewResult.failedSteps);

    return SessionWipeResult(
      secureStoreCleared: secureStoreCleared,
      webViewCookiesCleared: webViewResult.webViewCookiesCleared,
      webViewStorageCleared: webViewResult.webViewStorageCleared,
      failedSteps: failures,
    );
  }
}
