/// Typed, sealed hierarchy of all recoverable & non-recoverable network/storage
/// errors so UI callers never collapse unrelated errors into "Check your internet".
sealed class AppNetworkError implements Exception {
  const AppNetworkError(this.message);

  final String message;

  String get userMessage => message;
  String get actionLabel;
  String get errorClassName;

  @override
  String toString() => '$errorClassName: $message';
}

final class DeviceOffline extends AppNetworkError {
  const DeviceOffline([
    super.message = 'Device appears offline. Check your Wi-Fi or mobile data.',
  ]);

  @override
  String get actionLabel => 'Retry';

  @override
  String get errorClassName => 'DeviceOffline';
}

final class DnsFailure extends AppNetworkError {
  const DnsFailure(
    this.host, [
    String? message,
  ]) : super(
          message ??
              'Could not resolve host $host. Check DNS or internet connection.',
        );

  final String host;

  @override
  String get actionLabel => 'Retry';

  @override
  String get errorClassName => 'DnsFailure';
}

final class Timeout extends AppNetworkError {
  Timeout(
    this.duration, [
    String? message,
  ]) : super(
          message ??
              'Request timed out after ${duration.inSeconds} seconds. Please try again.',
        );

  final Duration duration;

  @override
  String get actionLabel => 'Retry';

  @override
  String get errorClassName => 'Timeout';
}

final class ServerUnavailable extends AppNetworkError {
  const ServerUnavailable(
    this.statusCode, [
    String? message,
  ]) : super(
          message ??
              'Service returned server error ($statusCode). Try again shortly.',
        );

  final int statusCode;

  @override
  String get actionLabel => 'Retry';

  @override
  String get errorClassName => 'ServerUnavailable';
}

final class AuthFailure extends AppNetworkError {
  const AuthFailure(
    this.statusCode, [
    String? message,
  ]) : super(
          message ??
              'Authentication failed or session expired ($statusCode). Sign in again.',
        );

  final int statusCode;

  @override
  String get actionLabel => 'Sign in';

  @override
  String get errorClassName => 'AuthFailure';
}

final class RateLimited extends AppNetworkError {
  RateLimited(
    this.retryAfter, [
    String? message,
  ]) : super(
          message ??
              (retryAfter != null
                  ? 'Rate limit reached. Retry after ${retryAfter.inSeconds}s.'
                  : 'Rate limit reached. Please wait before retrying.'),
        );

  final Duration? retryAfter;

  @override
  String get actionLabel => 'Wait & Retry';

  @override
  String get errorClassName => 'RateLimited';
}

final class InvalidResponse extends AppNetworkError {
  const InvalidResponse([
    super.message = 'Received unexpected or malformed data from server.',
  ]);

  @override
  String get actionLabel => 'Report';

  @override
  String get errorClassName => 'InvalidResponse';
}

final class PartialFailure extends AppNetworkError {
  const PartialFailure({
    required this.succeeded,
    required this.failed,
    String? message,
  }) : super(
          message ??
              'Completed with partial results: $succeeded succeeded, $failed failed.',
        );

  final int succeeded;
  final int failed;

  @override
  String get actionLabel => 'Retry failed';

  @override
  String get errorClassName => 'PartialFailure';
}

final class LocalDatabaseFailure extends AppNetworkError {
  const LocalDatabaseFailure([
    super.message = 'Local database write failed cleanly without corruption.',
  ]);

  @override
  String get actionLabel => 'Retry';

  @override
  String get errorClassName => 'LocalDatabaseFailure';
}
