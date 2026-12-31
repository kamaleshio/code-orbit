/// Strict HTTPS URI & slug validation helpers for external LeetCode problem links.
/// Never opens embedded WebViews, executes injected JS, or inspects cookies.
class LeetCodeUriValidator {
  const LeetCodeUriValidator._();

  /// Validates that [uri] uses HTTPS on default port 443 with no userinfo
  /// and matches exact `leetcode.com` or a valid `*.leetcode.com` subdomain.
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

  /// Resolves a safe external HTTPS URI for a LeetCode problem slug.
  static Uri resolveSafeProblemUri(String? rawUrl, String titleSlug) {
    final parsed = rawUrl != null ? Uri.tryParse(rawUrl.trim()) : null;
    if (isTrustedLeetCodeUri(parsed)) {
      return parsed!;
    }
    final safeSlug = Uri.encodeComponent(titleSlug.trim());
    return Uri.parse('https://leetcode.com/problems/$safeSlug/');
  }

  /// Extracts a canonical LeetCode `titleSlug` from a strict LeetCode URL or
  /// freeform slug/title text without making network requests.
  static String? extractSlugFromInput(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) return null;

    final uri = Uri.tryParse(trimmed);
    final looksLikeUrl = trimmed.contains('://') ||
        trimmed.contains('/') ||
        (uri?.hasScheme ?? false);
    if (looksLikeUrl) {
      if (uri == null || !uri.hasAuthority || uri.userInfo.isNotEmpty) {
        return null;
      }
      final scheme = uri.scheme.toLowerCase();
      if (scheme != 'https' && scheme != 'http') return null;
      if (uri.hasPort) {
        final expectedPort = scheme == 'https' ? 443 : 80;
        if (uri.port != expectedPort) return null;
      }
      final host = uri.host.toLowerCase();
      if (host != 'leetcode.com' && host != 'www.leetcode.com') {
        return null;
      }
      if (uri.pathSegments.length >= 2 && uri.pathSegments[0] == 'problems') {
        final seg = uri.pathSegments[1].trim().toLowerCase();
        return seg.isNotEmpty ? seg : null;
      }
      return null;
    }

    if (RegExp(r'^\d+$').hasMatch(trimmed)) {
      return null;
    }

    final slugCandidate = trimmed
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s-]'), '')
        .trim()
        .replaceAll(RegExp(r'\s+'), '-');
    return slugCandidate.isNotEmpty ? slugCandidate : null;
  }
}
