import 'dart:collection';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks error frequencies over a rolling window to detect error spikes.
class ErrorSpikeTracker {
  ErrorSpikeTracker({
    this.windowDuration = const Duration(minutes: 10),
    this.spikeThreshold = 5,
  });

  final Duration windowDuration;
  final int spikeThreshold;
  final DoubleLinkedQueue<DateTime> _errorTimestamps =
      DoubleLinkedQueue<DateTime>();

  void _prune(DateTime now) {
    final cutoff = now.subtract(windowDuration);
    while (_errorTimestamps.isNotEmpty &&
        _errorTimestamps.first.isBefore(cutoff)) {
      _errorTimestamps.removeFirst();
    }
  }

  void recordError([DateTime? atTime]) {
    final now = atTime ?? DateTime.now();
    _prune(now);
    _errorTimestamps.addLast(now);
  }

  int errorCountInWindow([DateTime? atTime]) {
    final now = atTime ?? DateTime.now();
    _prune(now);
    return _errorTimestamps.length;
  }

  bool hasSpike([DateTime? atTime]) {
    return errorCountInWindow(atTime) >= spikeThreshold;
  }

  void clear() {
    _errorTimestamps.clear();
  }
}

/// Global ErrorSpikeTracker instance
final errorSpikeTracker = ErrorSpikeTracker();

/// StateNotifier for reactive UI binding to error spikes
class ErrorSpikeNotifier extends StateNotifier<bool> {
  ErrorSpikeNotifier(this._tracker) : super(_tracker.hasSpike());

  final ErrorSpikeTracker _tracker;

  void reportError([Object? error]) {
    _tracker.recordError();
    state = _tracker.hasSpike();
  }

  void checkStatus() {
    state = _tracker.hasSpike();
  }

  void reset() {
    _tracker.clear();
    state = false;
  }
}

final errorSpikeProvider =
    StateNotifierProvider<ErrorSpikeNotifier, bool>((ref) {
  return ErrorSpikeNotifier(errorSpikeTracker);
});
