import 'dart:collection';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/network/api_client.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

enum SmsDeliveryStatus {
  sent,
  unconfigured,
  consentRequired,
  invalidPhoneNumber,
  duplicateSuppressed,
  failed,
}

class SmsDeliveryResult {
  const SmsDeliveryResult({
    required this.status,
    required this.message,
  });

  final SmsDeliveryStatus status;
  final String message;

  bool get isDelivered => status == SmsDeliveryStatus.sent;
}

/// Compliant, opt-in-only SMS reminder client.
///
/// Android restricted permission policy notes:
/// - Does NOT request `SEND_SMS` or send silent device SMS messages.
/// - Requires explicit user consent and an externally configured provider
///   endpoint via `CODEORBIT_SMS_WEBHOOK_URL` (no hardcoded API keys).
/// - When unconfigured, transparently reports unavailability without faking sends.
class SmsDeliveryService {
  SmsDeliveryService({
    AppDatabase? db,
    Dio? dio,
    String? webhookUrlOverride,
  })  : _db = db,
        _dio = dio,
        _webhookUrl = webhookUrlOverride ?? _envWebhookUrl;

  static const String _envWebhookUrl =
      String.fromEnvironment('CODEORBIT_SMS_WEBHOOK_URL');
  static const _uuid = Uuid();
  static final RegExp _e164Re = RegExp(r'^\+[1-9]\d{6,14}$');

  final AppDatabase? _db;
  final Dio? _dio;
  final String _webhookUrl;
  final Set<String> _recentDedupeKeys = HashSet<String>();

  bool get isProviderConfigured {
    final uri = Uri.tryParse(_webhookUrl.trim());
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
  }

  static bool isValidE164Phone(String? raw) {
    if (raw == null) return false;
    return _e164Re.hasMatch(raw.trim());
  }

  static String maskPhone(String? raw) {
    final cleaned = (raw ?? '').trim();
    if (cleaned.length <= 4) return '****';
    return '${cleaned.substring(0, 2)}****${cleaned.substring(cleaned.length - 4)}';
  }

  Future<SmsDeliveryResult> sendReminderSms({
    required bool smsEnabled,
    required bool consentGranted,
    required String? phoneNumber,
    required String body,
    required String deduplicationKey,
  }) async {
    if (!smsEnabled || !consentGranted) {
      return const SmsDeliveryResult(
        status: SmsDeliveryStatus.consentRequired,
        message: 'SMS delivery requires explicit consent and opt-in.',
      );
    }

    if (!isValidE164Phone(phoneNumber)) {
      return const SmsDeliveryResult(
        status: SmsDeliveryStatus.invalidPhoneNumber,
        message: 'Enter a valid E.164 phone number (e.g. +15551234567).',
      );
    }

    if (!isProviderConfigured) {
      return const SmsDeliveryResult(
        status: SmsDeliveryStatus.unconfigured,
        message:
            'SMS delivery is unavailable until an authorized SMS provider is configured.',
      );
    }

    if (_recentDedupeKeys.contains(deduplicationKey)) {
      return const SmsDeliveryResult(
        status: SmsDeliveryStatus.duplicateSuppressed,
        message: 'Duplicate SMS reminder suppressed.',
      );
    }

    final dio = _dio ??
        Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 12),
            receiveTimeout: const Duration(seconds: 12),
            sendTimeout: const Duration(seconds: 12),
          ),
        );

    try {
      final response = await dio.post<Map<String, dynamic>>(
        _webhookUrl.trim(),
        data: <String, dynamic>{
          'to': phoneNumber!.trim(),
          'body': body,
          'dedupKey': deduplicationKey,
        },
      );
      final code = response.statusCode ?? 0;
      if (code >= 200 && code < 300) {
        _recentDedupeKeys.add(deduplicationKey);
        await _recordAudit('sent', 'SMS reminder accepted by provider.');
        return const SmsDeliveryResult(
          status: SmsDeliveryStatus.sent,
          message: 'SMS reminder delivered via configured provider.',
        );
      }
      await _recordAudit('failed', 'Provider returned HTTP $code.');
      return SmsDeliveryResult(
        status: SmsDeliveryStatus.failed,
        message: 'SMS provider returned HTTP $code.',
      );
    } catch (e) {
      final classified = ApiClient.classifyError(e);
      AppLogger.instance.warning(
        'sms_delivery_failed',
        feature: 'reminders',
        message: classified.userMessage,
      );
      await _recordAudit('failed', classified.userMessage);
      return SmsDeliveryResult(
        status: SmsDeliveryStatus.failed,
        message: classified.userMessage,
      );
    }
  }

  Future<void> _recordAudit(String status, String summary) async {
    final db = _db;
    if (db == null) return;
    try {
      await db.foundationDao.insertSecurityAuditEvent(
        id: _uuid.v4(),
        eventType: 'sms_reminder_dispatch',
        feature: 'reminders',
        status: status,
        metadata: {'summary': summary},
      );
    } catch (_) {}
  }
}
