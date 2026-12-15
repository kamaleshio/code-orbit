import 'dart:convert';
import 'dart:math';

/// Origin, navigation, and JavaScript bridge validation policy for embedded
/// LeetCode WebViews.
class WebViewSecurityPolicy {
  WebViewSecurityPolicy._();

  static const Set<String> _loginExtraExactHosts = {
    'github.com',
    'accounts.google.com',
    'challenges.cloudflare.com',
    'hcaptcha.com',
    'recaptcha.net',
    'www.recaptcha.net',
    'www.gstatic.com',
  };

  static const Set<String> _solveAllowedExactHosts = {
    'challenges.cloudflare.com',
  };

  /// Validates that [uri] uses HTTPS on standard port 443 with no userinfo
  /// and matches exact `leetcode.com` or a `*.leetcode.com` subdomain.
  static bool isTrustedLeetCodeUri(Uri? uri) {
    if (uri == null) return false;
    if (uri.scheme.toLowerCase() != 'https') return false;
    if (uri.userInfo.isNotEmpty) return false;
    if (uri.hasPort && uri.port != 443) return false;
    final host = uri.host.toLowerCase();
    return host == 'leetcode.com' ||
        (host.endsWith('.leetcode.com') &&
            host.length > '.leetcode.com'.length &&
            !host.startsWith('.'));
  }

  /// Navigation policy for the LeetCode Login WebView (`shouldOverrideUrlLoading`).
  ///
  /// Permits HTTPS navigation on `leetcode.com`, `*.leetcode.com`, required
  /// OAuth identity providers (`github.com`, `accounts.google.com`), and
  /// captcha/challenge hosts (`challenges.cloudflare.com`, `*.hcaptcha.com`,
  /// `www.google.com/recaptcha`, `recaptcha.net`, `www.gstatic.com`).
  /// Blocks `http:`, `javascript:`, `file:`, `intent:`, `data:`, custom
  /// schemes, non-default ports, and arbitrary external domains.
  static bool isAllowedLoginNavigationUri(
    Uri? uri, {
    bool isMainFrame = true,
  }) {
    if (uri == null) return false;
    if (!isMainFrame && uri.toString() == 'about:blank') return true;
    if (isTrustedLeetCodeUri(uri)) return true;

    if (uri.scheme.toLowerCase() != 'https') return false;
    if (uri.userInfo.isNotEmpty) return false;
    if (uri.hasPort && uri.port != 443) return false;

    final host = uri.host.toLowerCase();
    if (_loginExtraExactHosts.contains(host)) return true;
    if (host.endsWith('.hcaptcha.com') &&
        host.length > '.hcaptcha.com'.length) {
      return true;
    }
    if (host == 'www.google.com' && uri.path.startsWith('/recaptcha')) {
      return true;
    }
    return false;
  }

  /// Navigation policy for the Solve-on-LeetCode WebView (`shouldOverrideUrlLoading`).
  ///
  /// Strictly limits top-level navigation to HTTPS on `leetcode.com`,
  /// `*.leetcode.com`, and `challenges.cloudflare.com`.
  static bool isAllowedSolveNavigationUri(
    Uri? uri, {
    bool isMainFrame = true,
  }) {
    if (uri == null) return false;
    if (!isMainFrame && uri.toString() == 'about:blank') return true;
    if (isTrustedLeetCodeUri(uri)) return true;

    if (uri.scheme.toLowerCase() != 'https') return false;
    if (uri.userInfo.isNotEmpty) return false;
    if (uri.hasPort && uri.port != 443) return false;

    return _solveAllowedExactHosts.contains(uri.host.toLowerCase());
  }

  /// Resolves a safe initial HTTPS URL for loading a LeetCode problem.
  /// Falls back to canonical `https://leetcode.com/problems/<slug>/` if
  /// [rawUrl] is invalid or non-LeetCode.
  static Uri resolveSafeProblemInitialUri(String? rawUrl, String titleSlug) {
    final parsed = rawUrl != null ? Uri.tryParse(rawUrl.trim()) : null;
    if (isTrustedLeetCodeUri(parsed)) {
      return parsed!;
    }
    final safeSlug = Uri.encodeComponent(titleSlug.trim());
    return Uri.parse('https://leetcode.com/problems/$safeSlug/');
  }

  /// Generates a cryptographic random per-WebView-session bridge nonce used to
  /// authenticate injected observer calls to `onLeetCodeCheck`.
  static String generateBridgeNonce() {
    final rng = Random.secure();
    final bytes = List<int>.generate(24, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  /// Constant-time string comparison for bridge nonces.
  static bool constantTimeEquals(String? a, String? b) {
    if (a == null || b == null || a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  /// Validates the origin, bridge nonce, and payload structure for an incoming
  /// `onLeetCodeCheck` JS handler call. Returns a sanitized map or `null` when
  /// rejected.
  static Map<String, dynamic>? validateSubmissionBridgePayload({
    required Uri? currentPageUri,
    required String expectedNonce,
    required dynamic rawArg,
  }) {
    if (!isTrustedLeetCodeUri(currentPageUri)) return null;
    if (rawArg is! Map) return null;

    final raw = Map<String, dynamic>.from(rawArg);
    final providedNonce = raw['__coBridgeNonce']?.toString();
    if (!constantTimeEquals(providedNonce, expectedNonce)) return null;

    final state = raw['state']?.toString() ?? '';
    final statusCodeRaw = raw['status_code'];
    final statusMsg = raw['status_msg']?.toString() ?? '';

    if (state.length > 64 || statusMsg.length > 160) return null;
    if (statusCodeRaw != null && statusCodeRaw is! num) return null;
    if (statusCodeRaw is num && (statusCodeRaw < 0 || statusCodeRaw > 999)) {
      return null;
    }
    if (state.isEmpty && statusCodeRaw == null && statusMsg.isEmpty) {
      return null;
    }

    final code = raw['code']?.toString();
    if (code != null && code.length > 250000) return null;

    final submissionId = raw['submission_id']?.toString();
    if (submissionId != null &&
        submissionId.isNotEmpty &&
        !RegExp(r'^[A-Za-z0-9_-]{1,64}$').hasMatch(submissionId)) {
      return null;
    }

    raw.remove('__coBridgeNonce');
    return raw;
  }
}
