import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/main.dart';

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

  void setSearch(String query) {
    state = state.copyWith(search: query);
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
    state = const ActivityFilterState();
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

final allActivitiesStreamProvider =
    StreamProvider<List<ActivityEntry>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.activityDao.watchAllActivities();
});

final activityByIdProvider =
    FutureProvider.family<ActivityEntry?, String>((ref, id) {
  final db = ref.watch(databaseProvider);
  return db.activityDao.getActivityById(id);
});

class ActivityRepository {
  ActivityRepository(this._db);

  final AppDatabase _db;

  Future<int> insertActivity(ActivitiesCompanion companion) {
    return _db.activityDao.insertActivity(companion);
  }

  Future<bool> updateActivity(ActivitiesCompanion companion) {
    return _db.activityDao.updateActivity(companion);
  }

  Future<int> deleteActivity(String id) {
    return _db.activityDao.deleteActivity(id);
  }

  Future<int> restoreActivity(ActivityEntry entry) {
    return _db.activityDao.insertActivity(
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
    );
  }
}

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return ActivityRepository(db);
});
