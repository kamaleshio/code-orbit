import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';

/// Structured outcome of credential cleanup so UI and callers can detect
/// partial or complete cleanup failures without leaking secrets in error logs.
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

/// Wipes Keystore/Keychain tokens and any optional injected storage hooks.
/// Embedded WebViews have been completely removed from CodeOrbit.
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
          message: 'Local web storage cleanup failed (${e.runtimeType}).',
        );
        return const SessionWipeResult(
          secureStoreCleared: true,
          webViewCookiesCleared: false,
          webViewStorageCleared: false,
          failedSteps: ['webview_data'],
        );
      }
    }

    var cookiesCleared = true;
    var storageCleared = true;
    final failures = <String>[];

    if (_deleteCookiesOverride != null) {
      try {
        await _deleteCookiesOverride();
      } catch (e) {
        cookiesCleared = false;
        failures.add('webview_cookies');
        AppLogger.instance.error(
          'webview_cookie_wipe_failed',
          feature: 'security',
          message: 'Failed to clear override cookies (${e.runtimeType}).',
        );
      }
    }

    if (_deleteStorageOverride != null) {
      try {
        await _deleteStorageOverride();
      } catch (e) {
        storageCleared = false;
        failures.add('webview_storage');
        AppLogger.instance.error(
          'webview_storage_wipe_failed',
          feature: 'security',
          message: 'Failed to clear override storage (${e.runtimeType}).',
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

  /// Wipes all secure-storage secrets (including any legacy session keys).
  Future<SessionWipeResult> wipeAllSessionsAndCredentials() async {
    final store = _secureStore ?? SecureStore();
    var secureCleared = false;
    final failures = <String>[];

    try {
      await store.scrubLegacyLeetCodeSession();
      await store.deleteAllCredentials();
      secureCleared = true;
    } catch (e) {
      failures.add('secure_store');
      AppLogger.instance.error(
        'secure_store_wipe_failed',
        feature: 'security',
        message: 'Failed to wipe SecureStore (${e.runtimeType}).',
      );
    }

    final webResult = await clearWebViewData();
    failures.addAll(webResult.failedSteps);

    return SessionWipeResult(
      secureStoreCleared: secureCleared,
      webViewCookiesCleared: webResult.webViewCookiesCleared,
      webViewStorageCleared: webResult.webViewStorageCleared,
      failedSteps: failures,
    );
  }
}
