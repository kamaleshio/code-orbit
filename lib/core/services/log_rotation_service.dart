import 'dart:async';
import 'dart:io';

import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Rotates log files when size exceeds maxFileSize across up to maxFiles.
class LogRotationService {
  LogRotationService({
    Directory? directory,
    this.maxFileSize = 256 * 1024, // 256 KB
    this.maxFiles = 5,
  }) : _customDirectory = directory;

  final Directory? _customDirectory;
  final int maxFileSize;
  final int maxFiles;

  Completer<void>? _writeQueue;

  Future<Directory> _getLogDir() async {
    if (_customDirectory != null) {
      if (!_customDirectory.existsSync()) {
        await _customDirectory.create(recursive: true);
      }
      return _customDirectory;
    }
    final appDir = await getApplicationDocumentsDirectory();
    final logDir = Directory('${appDir.path}/logs');
    if (!logDir.existsSync()) {
      await logDir.create(recursive: true);
    }
    return logDir;
  }

  File _getLogFile(Directory dir, int index) {
    return File('${dir.path}/app_log_$index.json');
  }

  Future<void> writeRecord(LogRecord record) async {
    if (kReleaseMode && record.level == LogLevel.debug) {
      return;
    }
    final safeRecord = record.redactedCopy();
    final previous = _writeQueue?.future;
    final completer = Completer<void>();
    _writeQueue = completer;

    if (previous != null) {
      try {
        await previous;
      } catch (_) {
        // Queue sequencing continues despite prior errors
      }
    }

    try {
      final dir = await _getLogDir();
      final activeFile = _getLogFile(dir, 0);

      if (activeFile.existsSync() && activeFile.lengthSync() >= maxFileSize) {
        await _rotateFiles(dir);
      }

      final line = '${safeRecord.toJsonString()}\n';
      await activeFile.writeAsString(
        line,
        mode: FileMode.append,
        flush: true,
      );
    } finally {
      completer.complete();
    }
  }

  Future<void> _rotateFiles(Directory dir) async {
    // Delete oldest file if limit reached
    final oldest = _getLogFile(dir, maxFiles - 1);
    if (oldest.existsSync()) {
      await oldest.delete();
    }

    // Shift files up: i -> i+1
    for (var i = maxFiles - 2; i >= 0; i--) {
      final current = _getLogFile(dir, i);
      if (current.existsSync()) {
        final target = _getLogFile(dir, i + 1);
        await current.rename(target.path);
      }
    }
  }

  Future<List<File>> getExistingLogFiles() async {
    final dir = await _getLogDir();
    final files = <File>[];
    for (var i = 0; i < maxFiles; i++) {
      final f = _getLogFile(dir, i);
      if (f.existsSync()) {
        files.add(f);
      }
    }
    return files;
  }

  Future<String> getCombinedLogs() async {
    final dir = await _getLogDir();
    final buffer = StringBuffer();

    // Oldest files first (from maxFiles - 1 down to 0) for chronological flow
    for (var i = maxFiles - 1; i >= 0; i--) {
      final f = _getLogFile(dir, i);
      if (f.existsSync()) {
        final content = await f.readAsString();
        buffer.write(content);
      }
    }
    return buffer.toString();
  }

  Future<void> clearAllLogs() async {
    final dir = await _getLogDir();
    for (var i = 0; i < maxFiles; i++) {
      final f = _getLogFile(dir, i);
      if (f.existsSync()) {
        await f.delete();
      }
    }
  }
}
