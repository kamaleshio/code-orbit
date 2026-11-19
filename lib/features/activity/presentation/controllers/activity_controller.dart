import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/storage_guard.dart';
import 'package:codeorbit/core/utils/retry.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ActivityFilterState {
  const ActivityFilterState({
    this.search = '',
    this.platform,
    this.topic,
    this.difficulty,
    this.startDate,
    this.endDate,
  });

  final String search;
  final String? platform;
  final String? topic;
  final String? difficulty;
  final DateTime? startDate;
  final DateTime? endDate;

  bool get hasActiveFilters =>
      search.trim().isNotEmpty ||
      (platform != null && platform != 'All') ||
      (topic != null && topic != 'All') ||
      (difficulty != null && difficulty != 'All') ||
      startDate != null ||
      endDate != null;

  ActivityFilterState copyWith({
    String? search,
    String? platform,
    String? topic,
    String? difficulty,
    DateTime? startDate,
    DateTime? endDate,
    bool clearPlatform = false,
    bool clearTopic = false,
    bool clearDifficulty = false,
    bool clearDates = false,
  }) {
    return ActivityFilterState(
      search: search ?? this.search,
      platform: clearPlatform ? null : (platform ?? this.platform),
      topic: clearTopic ? null : (topic ?? this.topic),
      difficulty: clearDifficulty ? null : (difficulty ?? this.difficulty),
      startDate: clearDates ? null : (startDate ?? this.startDate),
      endDate: clearDates ? null : (endDate ?? this.endDate),
    );
  }
}

class ActivityFilterNotifier extends StateNotifier<ActivityFilterState> {
  ActivityFilterNotifier() : super(const ActivityFilterState());

  Timer? _debounceTimer;
  int _searchSequence = 0;

  /// Debounces search updates by 300ms, cancelling any stale query
  /// and rejecting out-of-order completions.
  void setSearch(String query, {bool immediate = false}) {
    _debounceTimer?.cancel();
    if (immediate) {
      _searchSequence++;
      state = state.copyWith(search: query);
      return;
    }

    final sequence = ++_searchSequence;
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (sequence == _searchSequence) {
        state = state.copyWith(search: query);
      }
    });
  }

  void setPlatform(String? platform) {
    if (platform == null || platform == 'All') {
      state = state.copyWith(clearPlatform: true);
    } else {
      state = state.copyWith(platform: platform);
    }
  }

  void setTopic(String? topic) {
    if (topic == null || topic == 'All') {
      state = state.copyWith(clearTopic: true);
    } else {
      state = state.copyWith(topic: topic);
    }
  }

  void setDifficulty(String? difficulty) {
    if (difficulty == null || difficulty == 'All') {
      state = state.copyWith(clearDifficulty: true);
    } else {
      state = state.copyWith(difficulty: difficulty);
    }
  }

  void setDateRange(DateTime? start, DateTime? end) {
    if (start == null && end == null) {
      state = state.copyWith(clearDates: true);
    } else {
      state = state.copyWith(startDate: start, endDate: end);
    }
  }

  void resetFilters() {
    _debounceTimer?.cancel();
    _searchSequence++;
    state = const ActivityFilterState();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}

final activityFilterProvider =
    StateNotifierProvider<ActivityFilterNotifier, ActivityFilterState>((ref) {
  return ActivityFilterNotifier();
});

final filteredActivitiesStreamProvider =
    StreamProvider.autoDispose<List<ActivityEntry>>((ref) {
  final db = ref.watch(databaseProvider);
  final filter = ref.watch(activityFilterProvider);

  return db.activityDao.watchFilteredActivities(
    search: filter.search,
    platform: filter.platform,
    topic: filter.topic,
    difficulty: filter.difficulty,
    startDate: filter.startDate,
    endDate: filter.endDate,
  );
});

final allActivitiesStreamProvider = StreamProvider<List<ActivityEntry>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.activityDao.watchAllActivities();
});

final activityByIdProvider =
    FutureProvider.family<ActivityEntry?, String>((ref, id) {
  final db = ref.watch(databaseProvider);
  return db.activityDao.getActivityById(id);
});

/// Keyset-paginated activity list state.
class PagedActivitiesState {
  const PagedActivitiesState({
    this.items = const [],
    this.hasMore = true,
    this.isLoading = false,
  });

  final List<ActivityEntry> items;
  final bool hasMore;
  final bool isLoading;

  PagedActivitiesState copyWith({
    List<ActivityEntry>? items,
    bool? hasMore,
    bool? isLoading,
  }) {
    return PagedActivitiesState(
      items: items ?? this.items,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class PagedActivitiesNotifier extends StateNotifier<PagedActivitiesState> {
  PagedActivitiesNotifier(this._db, this._filter)
      : super(const PagedActivitiesState()) {
    loadFirstPage();
  }

  final AppDatabase _db;
  final ActivityFilterState _filter;
  static const int pageSize = 30;

  Future<void> loadFirstPage() async {
    state = state.copyWith(isLoading: true);
    final results = await _db.activityDao.getPagedActivities(
      limit: pageSize,
      search: _filter.search,
      platform: _filter.platform,
      topic: _filter.topic,
      difficulty: _filter.difficulty,
      startDate: _filter.startDate,
      endDate: _filter.endDate,
    );
    state = PagedActivitiesState(
      items: results,
      hasMore: results.length >= pageSize,
      isLoading: false,
    );
  }

  Future<void> loadNextPage() async {
    if (state.isLoading || !state.hasMore || state.items.isEmpty) return;

    state = state.copyWith(isLoading: true);
    final last = state.items.last;
    final results = await _db.activityDao.getPagedActivities(
      limit: pageSize,
      lastDate: last.completionDate,
      lastId: last.id,
      search: _filter.search,
      platform: _filter.platform,
      topic: _filter.topic,
      difficulty: _filter.difficulty,
      startDate: _filter.startDate,
      endDate: _filter.endDate,
    );

    state = state.copyWith(
      items: [...state.items, ...results],
      hasMore: results.length >= pageSize,
      isLoading: false,
    );
  }
}

final pagedActivitiesProvider = StateNotifierProvider.autoDispose<
    PagedActivitiesNotifier, PagedActivitiesState>((ref) {
  final db = ref.watch(databaseProvider);
  final filter = ref.watch(activityFilterProvider);
  return PagedActivitiesNotifier(db, filter);
});

/// Repository serializing writes through a sequential queue and guarding against disk full.
class ActivityRepository {
  ActivityRepository(this._db);

  final AppDatabase _db;
  Future<void>? _pendingWrite;

  Future<T> _enqueueWrite<T>(Future<T> Function() writeOp) async {
    final previous = _pendingWrite;
    final completer = Completer<void>();
    _pendingWrite = completer.future;

    if (previous != null) {
      try {
        await previous;
      } catch (_) {
        // Errors from prior operations do not block the queue
      }
    }

    try {
      return await StorageGuard.guardWrite(
        () => RetryHelper.retry(action: writeOp),
      );
    } finally {
      completer.complete();
    }
  }

  Future<int> insertActivity(ActivitiesCompanion companion) {
    return _enqueueWrite(() => _db.activityDao.insertActivity(companion));
  }

  Future<bool> updateActivity(ActivitiesCompanion companion) {
    return _enqueueWrite(() => _db.activityDao.updateActivity(companion));
  }

  Future<int> deleteActivity(String id) {
    return _enqueueWrite(() => _db.activityDao.deleteActivity(id));
  }

  Future<int> restoreActivity(ActivityEntry entry) {
    return _enqueueWrite(
      () => _db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: entry.id,
          title: entry.title,
          platform: entry.platform,
          topic: entry.topic,
          difficulty: entry.difficulty,
          completionDate: entry.completionDate,
          problemUrl: Value(entry.problemUrl),
          notes: Value(entry.notes),
          timeSpentMinutes: Value(entry.timeSpentMinutes),
          createdAt: Value(entry.createdAt),
        ),
      ),
    );
  }

  Future<int> deleteAllActivities() {
    return _enqueueWrite(() => _db.activityDao.deleteAllActivities());
  }
}

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return ActivityRepository(db);
});
