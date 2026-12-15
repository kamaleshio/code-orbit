import 'dart:convert';

import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:dio/dio.dart';

/// Dio interceptor that logs GitHub HTTP method, URL, status, and body
/// through [AppLogger] with strict secret redaction for Authorization,
/// access_token, device_code, and Cookie headers/fields.
class GitHubRedactingLogInterceptor extends Interceptor {
  const GitHubRedactingLogInterceptor();

  static final RegExp _bodySecretRegex = RegExp(
    r'("(?:access_token|device_code|refresh_token|client_secret)"\s*:\s*")[^"]*(")|((?:access_token|device_code)=)[^&\s]+',
    caseSensitive: false,
  );

  static String redactText(Object? payload) {
    if (payload == null) return '';
    String raw;
    if (payload is String) {
      raw = payload;
    } else if (payload is Map || payload is List) {
      try {
        raw = jsonEncode(payload);
      } catch (_) {
        raw = payload.toString();
      }
    } else {
      raw = payload.toString();
    }

    var cleaned = raw.replaceAllMapped(_bodySecretRegex, (m) {
      if (m.group(1) != null) return '${m.group(1)}[REDACTED]${m.group(2)}';
      if (m.group(3) != null) return '${m.group(3)}[REDACTED]';
      return '[REDACTED]';
    });
    return LogRecord.sanitize(cleaned);
  }

  /// Strips query parameters, fragments, and userinfo from URIs before logging.
  static String redactUri(Uri uri) {
    return Uri(
      scheme: uri.scheme,
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
      path: uri.path,
    ).toString();
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    AppLogger.instance.info(
      'github_http_response',
      feature: 'github_http',
      message:
          '${response.requestOptions.method} ${redactUri(response.requestOptions.uri)} -> ${response.statusCode} ${redactText(response.data)}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final status = err.response?.statusCode;
    final body = redactText(err.response?.data);
    AppLogger.instance.warn(
      'github_http_error',
      feature: 'github_http',
      error: err.type.name,
      message:
          '${err.requestOptions.method} ${redactUri(err.requestOptions.uri)} -> ${status ?? err.type.name} $body',
    );
    handler.next(err);
  }
}
