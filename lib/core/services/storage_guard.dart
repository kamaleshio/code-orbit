import 'dart:async';
import 'dart:io';

/// Custom exception thrown when disk space is critically low or full.
class StorageFullException implements Exception {
  const StorageFullException([
    this.message = 'Device storage is full. Please free up space to continue.',
  ]);

  final String message;

  @override
  String toString() => 'StorageFullException: $message';
}

/// Utility for validating disk space and guarding against write failures.
class StorageGuard {
  const StorageGuard._();

  /// Minimum required free space in bytes before permitting writes (default: 5 MB).
  static const int minBufferBytes = 5 * 1024 * 1024;

  /// Checks if the target directory has sufficient free storage.
  /// On platforms where free disk space is unavailable or unsupported, defaults to true.
  static Future<bool> hasSufficientSpace(
    Directory dir, {
    int requiredBytes = minBufferBytes,
  }) async {
    try {
      if (!dir.existsSync()) {
        dir.createSync(recursive: true);
      }
      // Attempt a non-destructive probe write to verify disk writable
      final probeFile = File('${dir.path}/.orbit_storage_probe.tmp');
      probeFile.writeAsStringSync('ok', flush: true);
      probeFile.deleteSync();
      return true;
    } on FileSystemException catch (_) {
      return false;
    } catch (_) {
      return true;
    }
  }

  /// Queries actual available disk space in megabytes for [dir]'s filesystem
  /// when supported by the host OS (`df -Pk` on POSIX/Android).
  /// Returns `null` when disk headroom cannot be determined cleanly instead of
  /// inventing a placeholder number.
  static Future<int?> getAvailableDiskSpaceMb([Directory? dir]) async {
    try {
      final target = dir ?? Directory.systemTemp;
      if (Platform.isLinux || Platform.isAndroid || Platform.isMacOS) {
        final res = await Process.run('df', ['-Pk', target.path])
            .timeout(const Duration(seconds: 2));
        if (res.exitCode == 0) {
          final lines = res.stdout
              .toString()
              .split('\n')
              .map((l) => l.trim())
              .where((l) => l.isNotEmpty)
              .toList();
          if (lines.length >= 2) {
            final cols = lines.last.split(RegExp(r'\s+'));
            if (cols.length >= 4) {
              final availKb = int.tryParse(cols[3]);
              if (availKb != null && availKb >= 0) {
                return availKb ~/ 1024;
              }
            }
          }
        }
      }
      final writable = await hasSufficientSpace(target);
      return writable ? null : 0;
    } catch (_) {
      return null;
    }
  }

  /// Executes [writeOperation] while catching disk-full and IO errors,
  /// translating them into [StorageFullException].
  static Future<T> guardWrite<T>(Future<T> Function() writeOperation) async {
    try {
      return await writeOperation();
    } on FileSystemException catch (e) {
      if (_isDiskFull(e.message) || e.osError?.errorCode == 28) {
        throw const StorageFullException();
      }
      rethrow;
    } catch (e) {
      if (_isDiskFull(e.toString())) {
        throw const StorageFullException();
      }
      rethrow;
    }
  }

  static bool _isDiskFull(String message) {
    final lower = message.toLowerCase();
    return lower.contains('sqlite_full') ||
        lower.contains('no space left on device') ||
        lower.contains('disk full') ||
        lower.contains('storage full');
  }
}
