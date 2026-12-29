import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Thrown when an encrypted credential record fails GCM tag verification,
/// uses an unrecognized envelope version, or is malformed/truncated.
///
/// Corrupted records are NEVER silently replaced with empty strings.
class SecureStorageCorruptionException implements Exception {
  const SecureStorageCorruptionException(this.message, {this.key});

  final String message;
  final String? key;

  @override
  String toString() => 'SecureStorageCorruptionException($key): $message';
}

/// Abstracts platform authenticated encryption so production code binds to
/// Android Keystore AES-256-GCM while tests can exercise real error & tamper paths.
abstract class SecureCipherBridge {
  Future<String> encrypt({required String key, required String plaintext});
  Future<String> decrypt({required String key, required String payload});
}

/// MethodChannel bridge to Kotlin `AesGcmCipherEngine` (`AndroidKeyStore` AES-256-GCM).
class MethodChannelSecureCipherBridge implements SecureCipherBridge {
  const MethodChannelSecureCipherBridge([
    MethodChannel channel = _defaultChannel,
  ]) : _channel = channel;

  static const MethodChannel _defaultChannel =
      MethodChannel('com.codeorbit.app/keystore_crypto');

  final MethodChannel _channel;

  @override
  Future<String> encrypt({
    required String key,
    required String plaintext,
  }) async {
    final res = await _channel.invokeMethod<String>('encrypt', <String, String>{
      'key': key,
      'plaintext': plaintext,
    });
    if (res == null || !SecureEnvelope.isCurrentVersioned(res)) {
      throw SecureStorageCorruptionException(
        'Platform keystore returned an invalid encrypted envelope.',
        key: key,
      );
    }
    return res;
  }

  @override
  Future<String> decrypt({
    required String key,
    required String payload,
  }) async {
    try {
      final res =
          await _channel.invokeMethod<String>('decrypt', <String, String>{
        'key': key,
        'payload': payload,
      });
      if (res == null) {
        throw SecureStorageCorruptionException(
          'Platform keystore returned null plaintext.',
          key: key,
        );
      }
      return res;
    } on PlatformException catch (e) {
      throw SecureStorageCorruptionException(
        e.message ?? 'Authenticated decryption failed (${e.code}).',
        key: key,
      );
    }
  }
}

/// Versioned encrypted payload classification and format helpers.
class SecureEnvelope {
  const SecureEnvelope._();

  static const String currentPrefix = 'co:gcm:v2:';
  static const String anyEnvelopePrefix = 'co:gcm:';

  /// Minimum encoded byte length for v2: 12-byte IV + 16-byte GCM auth tag.
  static const int minPayloadBytes = 28;

  static bool isCurrentVersioned(String value) =>
      value.startsWith(currentPrefix);

  static bool isEnvelopeHeader(String value) =>
      value.startsWith(anyEnvelopePrefix);

  /// Validates syntactic structure of a `co:gcm:v2:` payload before passing to
  /// native AES-GCM decryption.
  static void assertValidV2Structure(String payload, {String? key}) {
    if (!payload.startsWith(currentPrefix)) {
      throw SecureStorageCorruptionException(
        'Unsupported encrypted envelope version.',
        key: key,
      );
    }
    final encoded = payload.substring(currentPrefix.length);
    if (encoded.isEmpty) {
      throw SecureStorageCorruptionException(
        'Encrypted payload body is empty.',
        key: key,
      );
    }
    try {
      final normalized = base64Url.normalize(encoded);
      final bytes = base64Url.decode(normalized);
      if (bytes.length < minPayloadBytes) {
        throw SecureStorageCorruptionException(
          'Encrypted payload is truncated (${bytes.length} bytes).',
          key: key,
        );
      }
    } on FormatException {
      throw SecureStorageCorruptionException(
        'Encrypted payload contains malformed Base64URL data.',
        key: key,
      );
    }
  }

  /// Whether Android hardware Keystore AES-256-GCM wrapping should be enforced.
  static bool get isAndroidPlatform => !kIsWeb && Platform.isAndroid;
}
