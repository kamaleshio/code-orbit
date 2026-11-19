import 'package:codeorbit/core/utils/async_timeout.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UrlValidator {
  const UrlValidator._();

  static bool isValidWebUrl(String? url) {
    if (url == null || url.trim().isEmpty) return false;
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return false;
    return (uri.scheme == 'http' || uri.scheme == 'https') && uri.hasAuthority;
  }

  static bool isValidProblemUrl(String? url) => isValidWebUrl(url);

  static Future<bool> launchWebUrl(BuildContext context, String url) async {
    final trimmed = url.trim();
    if (!isValidWebUrl(trimmed)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid link address.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return false;
    }

    final uri = Uri.parse(trimmed);
    try {
      final canLaunch = await AsyncTimeout.run(
        action: () => canLaunchUrl(uri),
        timeout: AsyncTimeout.urlTimeout,
        operationName: 'canLaunchUrl',
        onTimeout: () => false,
      );

      if (!canLaunch) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open link in browser.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return false;
      }

      return await AsyncTimeout.run(
        action: () => launchUrl(uri, mode: LaunchMode.externalApplication),
        timeout: AsyncTimeout.urlTimeout,
        operationName: 'launchUrl',
        onTimeout: () => false,
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to launch link.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return false;
    }
  }
}
