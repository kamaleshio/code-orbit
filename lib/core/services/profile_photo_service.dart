import 'dart:io';

import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Result returned when selecting or capturing a local profile photo.
class ProfilePhotoPickResult {
  const ProfilePhotoPickResult({
    this.path,
    this.cancelled = false,
    this.errorMessage,
  });

  final String? path;
  final bool cancelled;
  final String? errorMessage;

  bool get isSuccess =>
      !cancelled && errorMessage == null && path != null && path!.isNotEmpty;
}

/// Manages local-only profile photo picking, camera capture (via Android system
/// photo picker / FileProvider capture), optimization, and safe file cleanup.
///
/// Photos stay strictly inside the app's private files directory and are never
/// uploaded to remote services.
class ProfilePhotoService {
  ProfilePhotoService({MethodChannel? channel})
      : _channel = channel ?? _defaultChannel;

  static const MethodChannel _defaultChannel =
      MethodChannel('com.codeorbit.app/profile_photo');

  final MethodChannel _channel;

  Future<bool> isCameraAvailable() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      final supported = await _channel.invokeMethod<bool>('isCameraAvailable');
      return supported ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<ProfilePhotoPickResult> pickFromGallery() async {
    if (kIsWeb || !Platform.isAndroid) {
      return const ProfilePhotoPickResult(
        errorMessage: 'Photo selection is available on Android devices.',
      );
    }
    return _invokePhotoAction('pickFromGallery');
  }

  Future<ProfilePhotoPickResult> takePhoto() async {
    if (kIsWeb || !Platform.isAndroid) {
      return const ProfilePhotoPickResult(
        errorMessage: 'Camera capture is available on Android devices.',
      );
    }
    return _invokePhotoAction('takePhoto');
  }

  Future<ProfilePhotoPickResult> _invokePhotoAction(String method) async {
    try {
      final savedPath = await _channel.invokeMethod<String>(method);
      if (savedPath == null || savedPath.trim().isEmpty) {
        return const ProfilePhotoPickResult(cancelled: true);
      }
      final file = File(savedPath);
      if (!file.existsSync() || file.lengthSync() <= 0) {
        return const ProfilePhotoPickResult(
          errorMessage: 'Could not save the selected photo. Please try again.',
        );
      }
      return ProfilePhotoPickResult(path: savedPath);
    } on PlatformException catch (e) {
      if (e.code == 'CANCELLED') {
        return const ProfilePhotoPickResult(cancelled: true);
      }
      AppLogger.instance.warning(
        'profile_photo_pick_failed',
        feature: 'profile',
        message: 'Photo action $method failed with code=${e.code}.',
      );
      final friendly = switch (e.code) {
        'NO_CAMERA' => 'No camera app is available on this device.',
        'INVALID_IMAGE' => 'Unsupported or corrupted image file.',
        'IN_PROGRESS' => 'Another photo request is already open.',
        _ => e.message ?? 'Could not load that photo. Try another image.',
      };
      return ProfilePhotoPickResult(errorMessage: friendly);
    } catch (e) {
      AppLogger.instance.warning(
        'profile_photo_unexpected_error',
        feature: 'profile',
        message: 'Photo action $method failed (${e.runtimeType}).',
      );
      return const ProfilePhotoPickResult(
        errorMessage: 'Could not load that photo. Please try again.',
      );
    }
  }

  /// Resolves [path] only when the file exists and is non-empty on disk.
  static File? resolveReadableFile(String? path) {
    final trimmed = path?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    try {
      final file = File(trimmed);
      if (file.existsSync() && file.lengthSync() > 0) {
        return file;
      }
    } catch (_) {}
    return null;
  }

  /// Deletes an obsolete app-managed profile photo file safely.
  Future<void> deleteLocalPhoto(String? path) async {
    final trimmed = path?.trim();
    if (trimmed == null || trimmed.isEmpty) return;
    try {
      final file = File(trimmed);
      if (file.existsSync()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort cleanup; never blocks profile updates.
    }
  }
}

final profilePhotoServiceProvider = Provider<ProfilePhotoService>((ref) {
  return ProfilePhotoService();
});
