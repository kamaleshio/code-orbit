import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

/// Wipes embedded WebView cookies, site storage, and Keystore/Keychain tokens.
class SessionWipeService {
  const SessionWipeService({
    SecureStore? secureStore,
    Future<void> Function()? clearWebViewOverride,
  })  : _secureStore = secureStore,
        _clearWebViewOverride = clearWebViewOverride;

  final SecureStore? _secureStore;
  final Future<void> Function()? _clearWebViewOverride;

  Future<void> clearWebViewData() async {
    if (_clearWebViewOverride != null) {
      await _clearWebViewOverride();
      return;
    }
    try {
      await CookieManager.instance().deleteAllCookies();
    } catch (_) {}
    if (!kIsWeb) {
      try {
        await WebStorageManager.instance().deleteAllData();
      } catch (_) {}
    }
  }

  Future<void> wipeAllSessionsAndCredentials() async {
    try {
      await (_secureStore ?? SecureStore()).deleteAllCredentials();
    } catch (_) {}
    await clearWebViewData();
  }
}
