// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ActivitiesTable extends Activities
    with TableInfo<$ActivitiesTable, ActivityEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 200),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _platformMeta =
      const VerificationMeta('platform');
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
      'platform', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _topicMeta = const VerificationMeta('topic');
  @override
  late final GeneratedColumn<String> topic = GeneratedColumn<String>(
      'topic', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _difficultyMeta =
      const VerificationMeta('difficulty');
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
      'difficulty', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _problemUrlMeta =
      const VerificationMeta('problemUrl');
  @override
  late final GeneratedColumn<String> problemUrl = GeneratedColumn<String>(
      'problem_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _completionDateMeta =
      const VerificationMeta('completionDate');
  @override
  late final GeneratedColumn<DateTime> completionDate =
      GeneratedColumn<DateTime>('completion_date', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _timeSpentMinutesMeta =
      const VerificationMeta('timeSpentMinutes');
  @override
  late final GeneratedColumn<int> timeSpentMinutes = GeneratedColumn<int>(
      'time_spent_minutes', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('manual'));
  static const VerificationMeta _externalIdMeta =
      const VerificationMeta('externalId');
  @override
  late final GeneratedColumn<String> externalId = GeneratedColumn<String>(
      'external_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _problemNumberMeta =
      const VerificationMeta('problemNumber');
  @override
  late final GeneratedColumn<String> problemNumber = GeneratedColumn<String>(
      'problem_number', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
      'slug', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _solvedAtMeta =
      const VerificationMeta('solvedAt');
  @override
  late final GeneratedColumn<DateTime> solvedAt = GeneratedColumn<DateTime>(
      'solved_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _firstAcceptedAtMeta =
      const VerificationMeta('firstAcceptedAt');
  @override
  late final GeneratedColumn<DateTime> firstAcceptedAt =
      GeneratedColumn<DateTime>('first_accepted_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _languageMeta =
      const VerificationMeta('language');
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
      'language', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _runtimeMsMeta =
      const VerificationMeta('runtimeMs');
  @override
  late final GeneratedColumn<int> runtimeMs = GeneratedColumn<int>(
      'runtime_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _runtimePercentileMeta =
      const VerificationMeta('runtimePercentile');
  @override
  late final GeneratedColumn<double> runtimePercentile =
      GeneratedColumn<double>('runtime_percentile', aliasedName, true,
          type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _memoryBytesMeta =
      const VerificationMeta('memoryBytes');
  @override
  late final GeneratedColumn<int> memoryBytes = GeneratedColumn<int>(
      'memory_bytes', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _memoryPercentileMeta =
      const VerificationMeta('memoryPercentile');
  @override
  late final GeneratedColumn<double> memoryPercentile = GeneratedColumn<double>(
      'memory_percentile', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
      'tags', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _solutionCodeMeta =
      const VerificationMeta('solutionCode');
  @override
  late final GeneratedColumn<String> solutionCode = GeneratedColumn<String>(
      'solution_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _githubSyncStateMeta =
      const VerificationMeta('githubSyncState');
  @override
  late final GeneratedColumn<String> githubSyncState = GeneratedColumn<String>(
      'github_sync_state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('none'));
  static const VerificationMeta _githubPathMeta =
      const VerificationMeta('githubPath');
  @override
  late final GeneratedColumn<String> githubPath = GeneratedColumn<String>(
      'github_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _githubCommitShaMeta =
      const VerificationMeta('githubCommitSha');
  @override
  late final GeneratedColumn<String> githubCommitSha = GeneratedColumn<String>(
      'github_commit_sha', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _githubCommitUrlMeta =
      const VerificationMeta('githubCommitUrl');
  @override
  late final GeneratedColumn<String> githubCommitUrl = GeneratedColumn<String>(
      'github_commit_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastPushedContentHashMeta =
      const VerificationMeta('lastPushedContentHash');
  @override
  late final GeneratedColumn<String> lastPushedContentHash =
      GeneratedColumn<String>('last_pushed_content_hash', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        title,
        platform,
        topic,
        difficulty,
        problemUrl,
        completionDate,
        notes,
        timeSpentMinutes,
        createdAt,
        source,
        externalId,
        problemNumber,
        slug,
        solvedAt,
        firstAcceptedAt,
        language,
        runtimeMs,
        runtimePercentile,
        memoryBytes,
        memoryPercentile,
        tags,
        solutionCode,
        githubSyncState,
        githubPath,
        githubCommitSha,
        githubCommitUrl,
        lastPushedContentHash
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activities';
  @override
  VerificationContext validateIntegrity(Insertable<ActivityEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('platform')) {
      context.handle(_platformMeta,
          platform.isAcceptableOrUnknown(data['platform']!, _platformMeta));
    } else if (isInserting) {
      context.missing(_platformMeta);
    }
    if (data.containsKey('topic')) {
      context.handle(
          _topicMeta, topic.isAcceptableOrUnknown(data['topic']!, _topicMeta));
    } else if (isInserting) {
      context.missing(_topicMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
          _difficultyMeta,
          difficulty.isAcceptableOrUnknown(
              data['difficulty']!, _difficultyMeta));
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('problem_url')) {
      context.handle(
          _problemUrlMeta,
          problemUrl.isAcceptableOrUnknown(
              data['problem_url']!, _problemUrlMeta));
    }
    if (data.containsKey('completion_date')) {
      context.handle(
          _completionDateMeta,
          completionDate.isAcceptableOrUnknown(
              data['completion_date']!, _completionDateMeta));
    } else if (isInserting) {
      context.missing(_completionDateMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('time_spent_minutes')) {
      context.handle(
          _timeSpentMinutesMeta,
          timeSpentMinutes.isAcceptableOrUnknown(
              data['time_spent_minutes']!, _timeSpentMinutesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    }
    if (data.containsKey('external_id')) {
      context.handle(
          _externalIdMeta,
          externalId.isAcceptableOrUnknown(
              data['external_id']!, _externalIdMeta));
    }
    if (data.containsKey('problem_number')) {
      context.handle(
          _problemNumberMeta,
          problemNumber.isAcceptableOrUnknown(
              data['problem_number']!, _problemNumberMeta));
    }
    if (data.containsKey('slug')) {
      context.handle(
          _slugMeta, slug.isAcceptableOrUnknown(data['slug']!, _slugMeta));
    }
    if (data.containsKey('solved_at')) {
      context.handle(_solvedAtMeta,
          solvedAt.isAcceptableOrUnknown(data['solved_at']!, _solvedAtMeta));
    }
    if (data.containsKey('first_accepted_at')) {
      context.handle(
          _firstAcceptedAtMeta,
          firstAcceptedAt.isAcceptableOrUnknown(
              data['first_accepted_at']!, _firstAcceptedAtMeta));
    }
    if (data.containsKey('language')) {
      context.handle(_languageMeta,
          language.isAcceptableOrUnknown(data['language']!, _languageMeta));
    }
    if (data.containsKey('runtime_ms')) {
      context.handle(_runtimeMsMeta,
          runtimeMs.isAcceptableOrUnknown(data['runtime_ms']!, _runtimeMsMeta));
    }
    if (data.containsKey('runtime_percentile')) {
      context.handle(
          _runtimePercentileMeta,
          runtimePercentile.isAcceptableOrUnknown(
              data['runtime_percentile']!, _runtimePercentileMeta));
    }
    if (data.containsKey('memory_bytes')) {
      context.handle(
          _memoryBytesMeta,
          memoryBytes.isAcceptableOrUnknown(
              data['memory_bytes']!, _memoryBytesMeta));
    }
    if (data.containsKey('memory_percentile')) {
      context.handle(
          _memoryPercentileMeta,
          memoryPercentile.isAcceptableOrUnknown(
              data['memory_percentile']!, _memoryPercentileMeta));
    }
    if (data.containsKey('tags')) {
      context.handle(
          _tagsMeta, tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta));
    }
    if (data.containsKey('solution_code')) {
      context.handle(
          _solutionCodeMeta,
          solutionCode.isAcceptableOrUnknown(
              data['solution_code']!, _solutionCodeMeta));
    }
    if (data.containsKey('github_sync_state')) {
      context.handle(
          _githubSyncStateMeta,
          githubSyncState.isAcceptableOrUnknown(
              data['github_sync_state']!, _githubSyncStateMeta));
    }
    if (data.containsKey('github_path')) {
      context.handle(
          _githubPathMeta,
          githubPath.isAcceptableOrUnknown(
              data['github_path']!, _githubPathMeta));
    }
    if (data.containsKey('github_commit_sha')) {
      context.handle(
          _githubCommitShaMeta,
          githubCommitSha.isAcceptableOrUnknown(
              data['github_commit_sha']!, _githubCommitShaMeta));
    }
    if (data.containsKey('github_commit_url')) {
      context.handle(
          _githubCommitUrlMeta,
          githubCommitUrl.isAcceptableOrUnknown(
              data['github_commit_url']!, _githubCommitUrlMeta));
    }
    if (data.containsKey('last_pushed_content_hash')) {
      context.handle(
          _lastPushedContentHashMeta,
          lastPushedContentHash.isAcceptableOrUnknown(
              data['last_pushed_content_hash']!, _lastPushedContentHashMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActivityEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      platform: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}platform'])!,
      topic: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}topic'])!,
      difficulty: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}difficulty'])!,
      problemUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}problem_url']),
      completionDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}completion_date'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      timeSpentMinutes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}time_spent_minutes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      externalId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}external_id']),
      problemNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}problem_number']),
      slug: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}slug']),
      solvedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}solved_at']),
      firstAcceptedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}first_accepted_at']),
      language: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}language']),
      runtimeMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}runtime_ms']),
      runtimePercentile: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}runtime_percentile']),
      memoryBytes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}memory_bytes']),
      memoryPercentile: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}memory_percentile']),
      tags: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tags']),
      solutionCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}solution_code']),
      githubSyncState: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}github_sync_state'])!,
      githubPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}github_path']),
      githubCommitSha: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}github_commit_sha']),
      githubCommitUrl: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}github_commit_url']),
      lastPushedContentHash: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}last_pushed_content_hash']),
    );
  }

  @override
  $ActivitiesTable createAlias(String alias) {
    return $ActivitiesTable(attachedDatabase, alias);
  }
}

class ActivityEntry extends DataClass implements Insertable<ActivityEntry> {
  final String id;
  final String title;
  final String platform;
  final String topic;
  final String difficulty;
  final String? problemUrl;
  final DateTime completionDate;
  final String? notes;
  final int? timeSpentMinutes;
  final DateTime createdAt;
  final String source;
  final String? externalId;
  final String? problemNumber;
  final String? slug;
  final DateTime? solvedAt;
  final DateTime? firstAcceptedAt;
  final String? language;
  final int? runtimeMs;
  final double? runtimePercentile;
  final int? memoryBytes;
  final double? memoryPercentile;
  final String? tags;
  final String? solutionCode;
  final String githubSyncState;
  final String? githubPath;
  final String? githubCommitSha;
  final String? githubCommitUrl;
  final String? lastPushedContentHash;
  const ActivityEntry(
      {required this.id,
      required this.title,
      required this.platform,
      required this.topic,
      required this.difficulty,
      this.problemUrl,
      required this.completionDate,
      this.notes,
      this.timeSpentMinutes,
      required this.createdAt,
      required this.source,
      this.externalId,
      this.problemNumber,
      this.slug,
      this.solvedAt,
      this.firstAcceptedAt,
      this.language,
      this.runtimeMs,
      this.runtimePercentile,
      this.memoryBytes,
      this.memoryPercentile,
      this.tags,
      this.solutionCode,
      required this.githubSyncState,
      this.githubPath,
      this.githubCommitSha,
      this.githubCommitUrl,
      this.lastPushedContentHash});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['platform'] = Variable<String>(platform);
    map['topic'] = Variable<String>(topic);
    map['difficulty'] = Variable<String>(difficulty);
    if (!nullToAbsent || problemUrl != null) {
      map['problem_url'] = Variable<String>(problemUrl);
    }
    map['completion_date'] = Variable<DateTime>(completionDate);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || timeSpentMinutes != null) {
      map['time_spent_minutes'] = Variable<int>(timeSpentMinutes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || externalId != null) {
      map['external_id'] = Variable<String>(externalId);
    }
    if (!nullToAbsent || problemNumber != null) {
      map['problem_number'] = Variable<String>(problemNumber);
    }
    if (!nullToAbsent || slug != null) {
      map['slug'] = Variable<String>(slug);
    }
    if (!nullToAbsent || solvedAt != null) {
      map['solved_at'] = Variable<DateTime>(solvedAt);
    }
    if (!nullToAbsent || firstAcceptedAt != null) {
      map['first_accepted_at'] = Variable<DateTime>(firstAcceptedAt);
    }
    if (!nullToAbsent || language != null) {
      map['language'] = Variable<String>(language);
    }
    if (!nullToAbsent || runtimeMs != null) {
      map['runtime_ms'] = Variable<int>(runtimeMs);
    }
    if (!nullToAbsent || runtimePercentile != null) {
      map['runtime_percentile'] = Variable<double>(runtimePercentile);
    }
    if (!nullToAbsent || memoryBytes != null) {
      map['memory_bytes'] = Variable<int>(memoryBytes);
    }
    if (!nullToAbsent || memoryPercentile != null) {
      map['memory_percentile'] = Variable<double>(memoryPercentile);
    }
    if (!nullToAbsent || tags != null) {
      map['tags'] = Variable<String>(tags);
    }
    if (!nullToAbsent || solutionCode != null) {
      map['solution_code'] = Variable<String>(solutionCode);
    }
    map['github_sync_state'] = Variable<String>(githubSyncState);
    if (!nullToAbsent || githubPath != null) {
      map['github_path'] = Variable<String>(githubPath);
    }
    if (!nullToAbsent || githubCommitSha != null) {
      map['github_commit_sha'] = Variable<String>(githubCommitSha);
    }
    if (!nullToAbsent || githubCommitUrl != null) {
      map['github_commit_url'] = Variable<String>(githubCommitUrl);
    }
    if (!nullToAbsent || lastPushedContentHash != null) {
      map['last_pushed_content_hash'] = Variable<String>(lastPushedContentHash);
    }
    return map;
  }

  ActivitiesCompanion toCompanion(bool nullToAbsent) {
    return ActivitiesCompanion(
      id: Value(id),
      title: Value(title),
      platform: Value(platform),
      topic: Value(topic),
      difficulty: Value(difficulty),
      problemUrl: problemUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(problemUrl),
      completionDate: Value(completionDate),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      timeSpentMinutes: timeSpentMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(timeSpentMinutes),
      createdAt: Value(createdAt),
      source: Value(source),
      externalId: externalId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalId),
      problemNumber: problemNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(problemNumber),
      slug: slug == null && nullToAbsent ? const Value.absent() : Value(slug),
      solvedAt: solvedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(solvedAt),
      firstAcceptedAt: firstAcceptedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(firstAcceptedAt),
      language: language == null && nullToAbsent
          ? const Value.absent()
          : Value(language),
      runtimeMs: runtimeMs == null && nullToAbsent
          ? const Value.absent()
          : Value(runtimeMs),
      runtimePercentile: runtimePercentile == null && nullToAbsent
          ? const Value.absent()
          : Value(runtimePercentile),
      memoryBytes: memoryBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(memoryBytes),
      memoryPercentile: memoryPercentile == null && nullToAbsent
          ? const Value.absent()
          : Value(memoryPercentile),
      tags: tags == null && nullToAbsent ? const Value.absent() : Value(tags),
      solutionCode: solutionCode == null && nullToAbsent
          ? const Value.absent()
          : Value(solutionCode),
      githubSyncState: Value(githubSyncState),
      githubPath: githubPath == null && nullToAbsent
          ? const Value.absent()
          : Value(githubPath),
      githubCommitSha: githubCommitSha == null && nullToAbsent
          ? const Value.absent()
          : Value(githubCommitSha),
      githubCommitUrl: githubCommitUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(githubCommitUrl),
      lastPushedContentHash: lastPushedContentHash == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPushedContentHash),
    );
  }

  factory ActivityEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityEntry(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      platform: serializer.fromJson<String>(json['platform']),
      topic: serializer.fromJson<String>(json['topic']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      problemUrl: serializer.fromJson<String?>(json['problemUrl']),
      completionDate: serializer.fromJson<DateTime>(json['completionDate']),
      notes: serializer.fromJson<String?>(json['notes']),
      timeSpentMinutes: serializer.fromJson<int?>(json['timeSpentMinutes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      source: serializer.fromJson<String>(json['source']),
      externalId: serializer.fromJson<String?>(json['externalId']),
      problemNumber: serializer.fromJson<String?>(json['problemNumber']),
      slug: serializer.fromJson<String?>(json['slug']),
      solvedAt: serializer.fromJson<DateTime?>(json['solvedAt']),
      firstAcceptedAt: serializer.fromJson<DateTime?>(json['firstAcceptedAt']),
      language: serializer.fromJson<String?>(json['language']),
      runtimeMs: serializer.fromJson<int?>(json['runtimeMs']),
      runtimePercentile:
          serializer.fromJson<double?>(json['runtimePercentile']),
      memoryBytes: serializer.fromJson<int?>(json['memoryBytes']),
      memoryPercentile: serializer.fromJson<double?>(json['memoryPercentile']),
      tags: serializer.fromJson<String?>(json['tags']),
      solutionCode: serializer.fromJson<String?>(json['solutionCode']),
      githubSyncState: serializer.fromJson<String>(json['githubSyncState']),
      githubPath: serializer.fromJson<String?>(json['githubPath']),
      githubCommitSha: serializer.fromJson<String?>(json['githubCommitSha']),
      githubCommitUrl: serializer.fromJson<String?>(json['githubCommitUrl']),
      lastPushedContentHash:
          serializer.fromJson<String?>(json['lastPushedContentHash']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'platform': serializer.toJson<String>(platform),
      'topic': serializer.toJson<String>(topic),
      'difficulty': serializer.toJson<String>(difficulty),
      'problemUrl': serializer.toJson<String?>(problemUrl),
      'completionDate': serializer.toJson<DateTime>(completionDate),
      'notes': serializer.toJson<String?>(notes),
      'timeSpentMinutes': serializer.toJson<int?>(timeSpentMinutes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'source': serializer.toJson<String>(source),
      'externalId': serializer.toJson<String?>(externalId),
      'problemNumber': serializer.toJson<String?>(problemNumber),
      'slug': serializer.toJson<String?>(slug),
      'solvedAt': serializer.toJson<DateTime?>(solvedAt),
      'firstAcceptedAt': serializer.toJson<DateTime?>(firstAcceptedAt),
      'language': serializer.toJson<String?>(language),
      'runtimeMs': serializer.toJson<int?>(runtimeMs),
      'runtimePercentile': serializer.toJson<double?>(runtimePercentile),
      'memoryBytes': serializer.toJson<int?>(memoryBytes),
      'memoryPercentile': serializer.toJson<double?>(memoryPercentile),
      'tags': serializer.toJson<String?>(tags),
      'solutionCode': serializer.toJson<String?>(solutionCode),
      'githubSyncState': serializer.toJson<String>(githubSyncState),
      'githubPath': serializer.toJson<String?>(githubPath),
      'githubCommitSha': serializer.toJson<String?>(githubCommitSha),
      'githubCommitUrl': serializer.toJson<String?>(githubCommitUrl),
      'lastPushedContentHash':
          serializer.toJson<String?>(lastPushedContentHash),
    };
  }

  ActivityEntry copyWith(
          {String? id,
          String? title,
          String? platform,
          String? topic,
          String? difficulty,
          Value<String?> problemUrl = const Value.absent(),
          DateTime? completionDate,
          Value<String?> notes = const Value.absent(),
          Value<int?> timeSpentMinutes = const Value.absent(),
          DateTime? createdAt,
          String? source,
          Value<String?> externalId = const Value.absent(),
          Value<String?> problemNumber = const Value.absent(),
          Value<String?> slug = const Value.absent(),
          Value<DateTime?> solvedAt = const Value.absent(),
          Value<DateTime?> firstAcceptedAt = const Value.absent(),
          Value<String?> language = const Value.absent(),
          Value<int?> runtimeMs = const Value.absent(),
          Value<double?> runtimePercentile = const Value.absent(),
          Value<int?> memoryBytes = const Value.absent(),
          Value<double?> memoryPercentile = const Value.absent(),
          Value<String?> tags = const Value.absent(),
          Value<String?> solutionCode = const Value.absent(),
          String? githubSyncState,
          Value<String?> githubPath = const Value.absent(),
          Value<String?> githubCommitSha = const Value.absent(),
          Value<String?> githubCommitUrl = const Value.absent(),
          Value<String?> lastPushedContentHash = const Value.absent()}) =>
      ActivityEntry(
        id: id ?? this.id,
        title: title ?? this.title,
        platform: platform ?? this.platform,
        topic: topic ?? this.topic,
        difficulty: difficulty ?? this.difficulty,
        problemUrl: problemUrl.present ? problemUrl.value : this.problemUrl,
        completionDate: completionDate ?? this.completionDate,
        notes: notes.present ? notes.value : this.notes,
        timeSpentMinutes: timeSpentMinutes.present
            ? timeSpentMinutes.value
            : this.timeSpentMinutes,
        createdAt: createdAt ?? this.createdAt,
        source: source ?? this.source,
        externalId: externalId.present ? externalId.value : this.externalId,
        problemNumber:
            problemNumber.present ? problemNumber.value : this.problemNumber,
        slug: slug.present ? slug.value : this.slug,
        solvedAt: solvedAt.present ? solvedAt.value : this.solvedAt,
        firstAcceptedAt: firstAcceptedAt.present
            ? firstAcceptedAt.value
            : this.firstAcceptedAt,
        language: language.present ? language.value : this.language,
        runtimeMs: runtimeMs.present ? runtimeMs.value : this.runtimeMs,
        runtimePercentile: runtimePercentile.present
            ? runtimePercentile.value
            : this.runtimePercentile,
        memoryBytes: memoryBytes.present ? memoryBytes.value : this.memoryBytes,
        memoryPercentile: memoryPercentile.present
            ? memoryPercentile.value
            : this.memoryPercentile,
        tags: tags.present ? tags.value : this.tags,
        solutionCode:
            solutionCode.present ? solutionCode.value : this.solutionCode,
        githubSyncState: githubSyncState ?? this.githubSyncState,
        githubPath: githubPath.present ? githubPath.value : this.githubPath,
        githubCommitSha: githubCommitSha.present
            ? githubCommitSha.value
            : this.githubCommitSha,
        githubCommitUrl: githubCommitUrl.present
            ? githubCommitUrl.value
            : this.githubCommitUrl,
        lastPushedContentHash: lastPushedContentHash.present
            ? lastPushedContentHash.value
            : this.lastPushedContentHash,
      );
  ActivityEntry copyWithCompanion(ActivitiesCompanion data) {
    return ActivityEntry(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      platform: data.platform.present ? data.platform.value : this.platform,
      topic: data.topic.present ? data.topic.value : this.topic,
      difficulty:
          data.difficulty.present ? data.difficulty.value : this.difficulty,
      problemUrl:
          data.problemUrl.present ? data.problemUrl.value : this.problemUrl,
      completionDate: data.completionDate.present
          ? data.completionDate.value
          : this.completionDate,
      notes: data.notes.present ? data.notes.value : this.notes,
      timeSpentMinutes: data.timeSpentMinutes.present
          ? data.timeSpentMinutes.value
          : this.timeSpentMinutes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      source: data.source.present ? data.source.value : this.source,
      externalId:
          data.externalId.present ? data.externalId.value : this.externalId,
      problemNumber: data.problemNumber.present
          ? data.problemNumber.value
          : this.problemNumber,
      slug: data.slug.present ? data.slug.value : this.slug,
      solvedAt: data.solvedAt.present ? data.solvedAt.value : this.solvedAt,
      firstAcceptedAt: data.firstAcceptedAt.present
          ? data.firstAcceptedAt.value
          : this.firstAcceptedAt,
      language: data.language.present ? data.language.value : this.language,
      runtimeMs: data.runtimeMs.present ? data.runtimeMs.value : this.runtimeMs,
      runtimePercentile: data.runtimePercentile.present
          ? data.runtimePercentile.value
          : this.runtimePercentile,
      memoryBytes:
          data.memoryBytes.present ? data.memoryBytes.value : this.memoryBytes,
      memoryPercentile: data.memoryPercentile.present
          ? data.memoryPercentile.value
          : this.memoryPercentile,
      tags: data.tags.present ? data.tags.value : this.tags,
      solutionCode: data.solutionCode.present
          ? data.solutionCode.value
          : this.solutionCode,
      githubSyncState: data.githubSyncState.present
          ? data.githubSyncState.value
          : this.githubSyncState,
      githubPath:
          data.githubPath.present ? data.githubPath.value : this.githubPath,
      githubCommitSha: data.githubCommitSha.present
          ? data.githubCommitSha.value
          : this.githubCommitSha,
      githubCommitUrl: data.githubCommitUrl.present
          ? data.githubCommitUrl.value
          : this.githubCommitUrl,
      lastPushedContentHash: data.lastPushedContentHash.present
          ? data.lastPushedContentHash.value
          : this.lastPushedContentHash,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityEntry(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('platform: $platform, ')
          ..write('topic: $topic, ')
          ..write('difficulty: $difficulty, ')
          ..write('problemUrl: $problemUrl, ')
          ..write('completionDate: $completionDate, ')
          ..write('notes: $notes, ')
          ..write('timeSpentMinutes: $timeSpentMinutes, ')
          ..write('createdAt: $createdAt, ')
          ..write('source: $source, ')
          ..write('externalId: $externalId, ')
          ..write('problemNumber: $problemNumber, ')
          ..write('slug: $slug, ')
          ..write('solvedAt: $solvedAt, ')
          ..write('firstAcceptedAt: $firstAcceptedAt, ')
          ..write('language: $language, ')
          ..write('runtimeMs: $runtimeMs, ')
          ..write('runtimePercentile: $runtimePercentile, ')
          ..write('memoryBytes: $memoryBytes, ')
          ..write('memoryPercentile: $memoryPercentile, ')
          ..write('tags: $tags, ')
          ..write('solutionCode: $solutionCode, ')
          ..write('githubSyncState: $githubSyncState, ')
          ..write('githubPath: $githubPath, ')
          ..write('githubCommitSha: $githubCommitSha, ')
          ..write('githubCommitUrl: $githubCommitUrl, ')
          ..write('lastPushedContentHash: $lastPushedContentHash')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        title,
        platform,
        topic,
        difficulty,
        problemUrl,
        completionDate,
        notes,
        timeSpentMinutes,
        createdAt,
        source,
        externalId,
        problemNumber,
        slug,
        solvedAt,
        firstAcceptedAt,
        language,
        runtimeMs,
        runtimePercentile,
        memoryBytes,
        memoryPercentile,
        tags,
        solutionCode,
        githubSyncState,
        githubPath,
        githubCommitSha,
        githubCommitUrl,
        lastPushedContentHash
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityEntry &&
          other.id == this.id &&
          other.title == this.title &&
          other.platform == this.platform &&
          other.topic == this.topic &&
          other.difficulty == this.difficulty &&
          other.problemUrl == this.problemUrl &&
          other.completionDate == this.completionDate &&
          other.notes == this.notes &&
          other.timeSpentMinutes == this.timeSpentMinutes &&
          other.createdAt == this.createdAt &&
          other.source == this.source &&
          other.externalId == this.externalId &&
          other.problemNumber == this.problemNumber &&
          other.slug == this.slug &&
          other.solvedAt == this.solvedAt &&
          other.firstAcceptedAt == this.firstAcceptedAt &&
          other.language == this.language &&
          other.runtimeMs == this.runtimeMs &&
          other.runtimePercentile == this.runtimePercentile &&
          other.memoryBytes == this.memoryBytes &&
          other.memoryPercentile == this.memoryPercentile &&
          other.tags == this.tags &&
          other.solutionCode == this.solutionCode &&
          other.githubSyncState == this.githubSyncState &&
          other.githubPath == this.githubPath &&
          other.githubCommitSha == this.githubCommitSha &&
          other.githubCommitUrl == this.githubCommitUrl &&
          other.lastPushedContentHash == this.lastPushedContentHash);
}

class ActivitiesCompanion extends UpdateCompanion<ActivityEntry> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> platform;
  final Value<String> topic;
  final Value<String> difficulty;
  final Value<String?> problemUrl;
  final Value<DateTime> completionDate;
  final Value<String?> notes;
  final Value<int?> timeSpentMinutes;
  final Value<DateTime> createdAt;
  final Value<String> source;
  final Value<String?> externalId;
  final Value<String?> problemNumber;
  final Value<String?> slug;
  final Value<DateTime?> solvedAt;
  final Value<DateTime?> firstAcceptedAt;
  final Value<String?> language;
  final Value<int?> runtimeMs;
  final Value<double?> runtimePercentile;
  final Value<int?> memoryBytes;
  final Value<double?> memoryPercentile;
  final Value<String?> tags;
  final Value<String?> solutionCode;
  final Value<String> githubSyncState;
  final Value<String?> githubPath;
  final Value<String?> githubCommitSha;
  final Value<String?> githubCommitUrl;
  final Value<String?> lastPushedContentHash;
  final Value<int> rowid;
  const ActivitiesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.platform = const Value.absent(),
    this.topic = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.problemUrl = const Value.absent(),
    this.completionDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.timeSpentMinutes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.source = const Value.absent(),
    this.externalId = const Value.absent(),
    this.problemNumber = const Value.absent(),
    this.slug = const Value.absent(),
    this.solvedAt = const Value.absent(),
    this.firstAcceptedAt = const Value.absent(),
    this.language = const Value.absent(),
    this.runtimeMs = const Value.absent(),
    this.runtimePercentile = const Value.absent(),
    this.memoryBytes = const Value.absent(),
    this.memoryPercentile = const Value.absent(),
    this.tags = const Value.absent(),
    this.solutionCode = const Value.absent(),
    this.githubSyncState = const Value.absent(),
    this.githubPath = const Value.absent(),
    this.githubCommitSha = const Value.absent(),
    this.githubCommitUrl = const Value.absent(),
    this.lastPushedContentHash = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActivitiesCompanion.insert({
    required String id,
    required String title,
    required String platform,
    required String topic,
    required String difficulty,
    this.problemUrl = const Value.absent(),
    required DateTime completionDate,
    this.notes = const Value.absent(),
    this.timeSpentMinutes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.source = const Value.absent(),
    this.externalId = const Value.absent(),
    this.problemNumber = const Value.absent(),
    this.slug = const Value.absent(),
    this.solvedAt = const Value.absent(),
    this.firstAcceptedAt = const Value.absent(),
    this.language = const Value.absent(),
    this.runtimeMs = const Value.absent(),
    this.runtimePercentile = const Value.absent(),
    this.memoryBytes = const Value.absent(),
    this.memoryPercentile = const Value.absent(),
    this.tags = const Value.absent(),
    this.solutionCode = const Value.absent(),
    this.githubSyncState = const Value.absent(),
    this.githubPath = const Value.absent(),
    this.githubCommitSha = const Value.absent(),
    this.githubCommitUrl = const Value.absent(),
    this.lastPushedContentHash = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        title = Value(title),
        platform = Value(platform),
        topic = Value(topic),
        difficulty = Value(difficulty),
        completionDate = Value(completionDate);
  static Insertable<ActivityEntry> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? platform,
    Expression<String>? topic,
    Expression<String>? difficulty,
    Expression<String>? problemUrl,
    Expression<DateTime>? completionDate,
    Expression<String>? notes,
    Expression<int>? timeSpentMinutes,
    Expression<DateTime>? createdAt,
    Expression<String>? source,
    Expression<String>? externalId,
    Expression<String>? problemNumber,
    Expression<String>? slug,
    Expression<DateTime>? solvedAt,
    Expression<DateTime>? firstAcceptedAt,
    Expression<String>? language,
    Expression<int>? runtimeMs,
    Expression<double>? runtimePercentile,
    Expression<int>? memoryBytes,
    Expression<double>? memoryPercentile,
    Expression<String>? tags,
    Expression<String>? solutionCode,
    Expression<String>? githubSyncState,
    Expression<String>? githubPath,
    Expression<String>? githubCommitSha,
    Expression<String>? githubCommitUrl,
    Expression<String>? lastPushedContentHash,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (platform != null) 'platform': platform,
      if (topic != null) 'topic': topic,
      if (difficulty != null) 'difficulty': difficulty,
      if (problemUrl != null) 'problem_url': problemUrl,
      if (completionDate != null) 'completion_date': completionDate,
      if (notes != null) 'notes': notes,
      if (timeSpentMinutes != null) 'time_spent_minutes': timeSpentMinutes,
      if (createdAt != null) 'created_at': createdAt,
      if (source != null) 'source': source,
      if (externalId != null) 'external_id': externalId,
      if (problemNumber != null) 'problem_number': problemNumber,
      if (slug != null) 'slug': slug,
      if (solvedAt != null) 'solved_at': solvedAt,
      if (firstAcceptedAt != null) 'first_accepted_at': firstAcceptedAt,
      if (language != null) 'language': language,
      if (runtimeMs != null) 'runtime_ms': runtimeMs,
      if (runtimePercentile != null) 'runtime_percentile': runtimePercentile,
      if (memoryBytes != null) 'memory_bytes': memoryBytes,
      if (memoryPercentile != null) 'memory_percentile': memoryPercentile,
      if (tags != null) 'tags': tags,
      if (solutionCode != null) 'solution_code': solutionCode,
      if (githubSyncState != null) 'github_sync_state': githubSyncState,
      if (githubPath != null) 'github_path': githubPath,
      if (githubCommitSha != null) 'github_commit_sha': githubCommitSha,
      if (githubCommitUrl != null) 'github_commit_url': githubCommitUrl,
      if (lastPushedContentHash != null)
        'last_pushed_content_hash': lastPushedContentHash,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActivitiesCompanion copyWith(
      {Value<String>? id,
      Value<String>? title,
      Value<String>? platform,
      Value<String>? topic,
      Value<String>? difficulty,
      Value<String?>? problemUrl,
      Value<DateTime>? completionDate,
      Value<String?>? notes,
      Value<int?>? timeSpentMinutes,
      Value<DateTime>? createdAt,
      Value<String>? source,
      Value<String?>? externalId,
      Value<String?>? problemNumber,
      Value<String?>? slug,
      Value<DateTime?>? solvedAt,
      Value<DateTime?>? firstAcceptedAt,
      Value<String?>? language,
      Value<int?>? runtimeMs,
      Value<double?>? runtimePercentile,
      Value<int?>? memoryBytes,
      Value<double?>? memoryPercentile,
      Value<String?>? tags,
      Value<String?>? solutionCode,
      Value<String>? githubSyncState,
      Value<String?>? githubPath,
      Value<String?>? githubCommitSha,
      Value<String?>? githubCommitUrl,
      Value<String?>? lastPushedContentHash,
      Value<int>? rowid}) {
    return ActivitiesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      platform: platform ?? this.platform,
      topic: topic ?? this.topic,
      difficulty: difficulty ?? this.difficulty,
      problemUrl: problemUrl ?? this.problemUrl,
      completionDate: completionDate ?? this.completionDate,
      notes: notes ?? this.notes,
      timeSpentMinutes: timeSpentMinutes ?? this.timeSpentMinutes,
      createdAt: createdAt ?? this.createdAt,
      source: source ?? this.source,
      externalId: externalId ?? this.externalId,
      problemNumber: problemNumber ?? this.problemNumber,
      slug: slug ?? this.slug,
      solvedAt: solvedAt ?? this.solvedAt,
      firstAcceptedAt: firstAcceptedAt ?? this.firstAcceptedAt,
      language: language ?? this.language,
      runtimeMs: runtimeMs ?? this.runtimeMs,
      runtimePercentile: runtimePercentile ?? this.runtimePercentile,
      memoryBytes: memoryBytes ?? this.memoryBytes,
      memoryPercentile: memoryPercentile ?? this.memoryPercentile,
      tags: tags ?? this.tags,
      solutionCode: solutionCode ?? this.solutionCode,
      githubSyncState: githubSyncState ?? this.githubSyncState,
      githubPath: githubPath ?? this.githubPath,
      githubCommitSha: githubCommitSha ?? this.githubCommitSha,
      githubCommitUrl: githubCommitUrl ?? this.githubCommitUrl,
      lastPushedContentHash:
          lastPushedContentHash ?? this.lastPushedContentHash,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    if (topic.present) {
      map['topic'] = Variable<String>(topic.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (problemUrl.present) {
      map['problem_url'] = Variable<String>(problemUrl.value);
    }
    if (completionDate.present) {
      map['completion_date'] = Variable<DateTime>(completionDate.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (timeSpentMinutes.present) {
      map['time_spent_minutes'] = Variable<int>(timeSpentMinutes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (externalId.present) {
      map['external_id'] = Variable<String>(externalId.value);
    }
    if (problemNumber.present) {
      map['problem_number'] = Variable<String>(problemNumber.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (solvedAt.present) {
      map['solved_at'] = Variable<DateTime>(solvedAt.value);
    }
    if (firstAcceptedAt.present) {
      map['first_accepted_at'] = Variable<DateTime>(firstAcceptedAt.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (runtimeMs.present) {
      map['runtime_ms'] = Variable<int>(runtimeMs.value);
    }
    if (runtimePercentile.present) {
      map['runtime_percentile'] = Variable<double>(runtimePercentile.value);
    }
    if (memoryBytes.present) {
      map['memory_bytes'] = Variable<int>(memoryBytes.value);
    }
    if (memoryPercentile.present) {
      map['memory_percentile'] = Variable<double>(memoryPercentile.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (solutionCode.present) {
      map['solution_code'] = Variable<String>(solutionCode.value);
    }
    if (githubSyncState.present) {
      map['github_sync_state'] = Variable<String>(githubSyncState.value);
    }
    if (githubPath.present) {
      map['github_path'] = Variable<String>(githubPath.value);
    }
    if (githubCommitSha.present) {
      map['github_commit_sha'] = Variable<String>(githubCommitSha.value);
    }
    if (githubCommitUrl.present) {
      map['github_commit_url'] = Variable<String>(githubCommitUrl.value);
    }
    if (lastPushedContentHash.present) {
      map['last_pushed_content_hash'] =
          Variable<String>(lastPushedContentHash.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivitiesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('platform: $platform, ')
          ..write('topic: $topic, ')
          ..write('difficulty: $difficulty, ')
          ..write('problemUrl: $problemUrl, ')
          ..write('completionDate: $completionDate, ')
          ..write('notes: $notes, ')
          ..write('timeSpentMinutes: $timeSpentMinutes, ')
          ..write('createdAt: $createdAt, ')
          ..write('source: $source, ')
          ..write('externalId: $externalId, ')
          ..write('problemNumber: $problemNumber, ')
          ..write('slug: $slug, ')
          ..write('solvedAt: $solvedAt, ')
          ..write('firstAcceptedAt: $firstAcceptedAt, ')
          ..write('language: $language, ')
          ..write('runtimeMs: $runtimeMs, ')
          ..write('runtimePercentile: $runtimePercentile, ')
          ..write('memoryBytes: $memoryBytes, ')
          ..write('memoryPercentile: $memoryPercentile, ')
          ..write('tags: $tags, ')
          ..write('solutionCode: $solutionCode, ')
          ..write('githubSyncState: $githubSyncState, ')
          ..write('githubPath: $githubPath, ')
          ..write('githubCommitSha: $githubCommitSha, ')
          ..write('githubCommitUrl: $githubCommitUrl, ')
          ..write('lastPushedContentHash: $lastPushedContentHash, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReminderSettingsTable extends ReminderSettings
    with TableInfo<$ReminderSettingsTable, ReminderSettingsEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReminderSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _isEnabledMeta =
      const VerificationMeta('isEnabled');
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
      'is_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _hourMeta = const VerificationMeta('hour');
  @override
  late final GeneratedColumn<int> hour = GeneratedColumn<int>(
      'hour', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(20));
  static const VerificationMeta _minuteMeta = const VerificationMeta('minute');
  @override
  late final GeneratedColumn<int> minute = GeneratedColumn<int>(
      'minute', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _repeatDaysMeta =
      const VerificationMeta('repeatDays');
  @override
  late final GeneratedColumn<String> repeatDays = GeneratedColumn<String>(
      'repeat_days', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('1,2,3,4,5,6,7'));
  static const VerificationMeta _customMessageMeta =
      const VerificationMeta('customMessage');
  @override
  late final GeneratedColumn<String> customMessage = GeneratedColumn<String>(
      'custom_message', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Time to keep your streak in orbit!'));
  @override
  List<GeneratedColumn> get $columns =>
      [id, isEnabled, hour, minute, repeatDays, customMessage];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminder_settings';
  @override
  VerificationContext validateIntegrity(
      Insertable<ReminderSettingsEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('is_enabled')) {
      context.handle(_isEnabledMeta,
          isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta));
    }
    if (data.containsKey('hour')) {
      context.handle(
          _hourMeta, hour.isAcceptableOrUnknown(data['hour']!, _hourMeta));
    }
    if (data.containsKey('minute')) {
      context.handle(_minuteMeta,
          minute.isAcceptableOrUnknown(data['minute']!, _minuteMeta));
    }
    if (data.containsKey('repeat_days')) {
      context.handle(
          _repeatDaysMeta,
          repeatDays.isAcceptableOrUnknown(
              data['repeat_days']!, _repeatDaysMeta));
    }
    if (data.containsKey('custom_message')) {
      context.handle(
          _customMessageMeta,
          customMessage.isAcceptableOrUnknown(
              data['custom_message']!, _customMessageMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReminderSettingsEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderSettingsEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      isEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_enabled'])!,
      hour: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}hour'])!,
      minute: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}minute'])!,
      repeatDays: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}repeat_days'])!,
      customMessage: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}custom_message'])!,
    );
  }

  @override
  $ReminderSettingsTable createAlias(String alias) {
    return $ReminderSettingsTable(attachedDatabase, alias);
  }
}

class ReminderSettingsEntry extends DataClass
    implements Insertable<ReminderSettingsEntry> {
  final int id;
  final bool isEnabled;
  final int hour;
  final int minute;
  final String repeatDays;
  final String customMessage;
  const ReminderSettingsEntry(
      {required this.id,
      required this.isEnabled,
      required this.hour,
      required this.minute,
      required this.repeatDays,
      required this.customMessage});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['hour'] = Variable<int>(hour);
    map['minute'] = Variable<int>(minute);
    map['repeat_days'] = Variable<String>(repeatDays);
    map['custom_message'] = Variable<String>(customMessage);
    return map;
  }

  ReminderSettingsCompanion toCompanion(bool nullToAbsent) {
    return ReminderSettingsCompanion(
      id: Value(id),
      isEnabled: Value(isEnabled),
      hour: Value(hour),
      minute: Value(minute),
      repeatDays: Value(repeatDays),
      customMessage: Value(customMessage),
    );
  }

  factory ReminderSettingsEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderSettingsEntry(
      id: serializer.fromJson<int>(json['id']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      hour: serializer.fromJson<int>(json['hour']),
      minute: serializer.fromJson<int>(json['minute']),
      repeatDays: serializer.fromJson<String>(json['repeatDays']),
      customMessage: serializer.fromJson<String>(json['customMessage']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'hour': serializer.toJson<int>(hour),
      'minute': serializer.toJson<int>(minute),
      'repeatDays': serializer.toJson<String>(repeatDays),
      'customMessage': serializer.toJson<String>(customMessage),
    };
  }

  ReminderSettingsEntry copyWith(
          {int? id,
          bool? isEnabled,
          int? hour,
          int? minute,
          String? repeatDays,
          String? customMessage}) =>
      ReminderSettingsEntry(
        id: id ?? this.id,
        isEnabled: isEnabled ?? this.isEnabled,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        repeatDays: repeatDays ?? this.repeatDays,
        customMessage: customMessage ?? this.customMessage,
      );
  ReminderSettingsEntry copyWithCompanion(ReminderSettingsCompanion data) {
    return ReminderSettingsEntry(
      id: data.id.present ? data.id.value : this.id,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      hour: data.hour.present ? data.hour.value : this.hour,
      minute: data.minute.present ? data.minute.value : this.minute,
      repeatDays:
          data.repeatDays.present ? data.repeatDays.value : this.repeatDays,
      customMessage: data.customMessage.present
          ? data.customMessage.value
          : this.customMessage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderSettingsEntry(')
          ..write('id: $id, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('repeatDays: $repeatDays, ')
          ..write('customMessage: $customMessage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, isEnabled, hour, minute, repeatDays, customMessage);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderSettingsEntry &&
          other.id == this.id &&
          other.isEnabled == this.isEnabled &&
          other.hour == this.hour &&
          other.minute == this.minute &&
          other.repeatDays == this.repeatDays &&
          other.customMessage == this.customMessage);
}

class ReminderSettingsCompanion extends UpdateCompanion<ReminderSettingsEntry> {
  final Value<int> id;
  final Value<bool> isEnabled;
  final Value<int> hour;
  final Value<int> minute;
  final Value<String> repeatDays;
  final Value<String> customMessage;
  const ReminderSettingsCompanion({
    this.id = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.hour = const Value.absent(),
    this.minute = const Value.absent(),
    this.repeatDays = const Value.absent(),
    this.customMessage = const Value.absent(),
  });
  ReminderSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.hour = const Value.absent(),
    this.minute = const Value.absent(),
    this.repeatDays = const Value.absent(),
    this.customMessage = const Value.absent(),
  });
  static Insertable<ReminderSettingsEntry> custom({
    Expression<int>? id,
    Expression<bool>? isEnabled,
    Expression<int>? hour,
    Expression<int>? minute,
    Expression<String>? repeatDays,
    Expression<String>? customMessage,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (hour != null) 'hour': hour,
      if (minute != null) 'minute': minute,
      if (repeatDays != null) 'repeat_days': repeatDays,
      if (customMessage != null) 'custom_message': customMessage,
    });
  }

  ReminderSettingsCompanion copyWith(
      {Value<int>? id,
      Value<bool>? isEnabled,
      Value<int>? hour,
      Value<int>? minute,
      Value<String>? repeatDays,
      Value<String>? customMessage}) {
    return ReminderSettingsCompanion(
      id: id ?? this.id,
      isEnabled: isEnabled ?? this.isEnabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      repeatDays: repeatDays ?? this.repeatDays,
      customMessage: customMessage ?? this.customMessage,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (hour.present) {
      map['hour'] = Variable<int>(hour.value);
    }
    if (minute.present) {
      map['minute'] = Variable<int>(minute.value);
    }
    if (repeatDays.present) {
      map['repeat_days'] = Variable<String>(repeatDays.value);
    }
    if (customMessage.present) {
      map['custom_message'] = Variable<String>(customMessage.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReminderSettingsCompanion(')
          ..write('id: $id, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('repeatDays: $repeatDays, ')
          ..write('customMessage: $customMessage')
          ..write(')'))
        .toString();
  }
}

class $ConnectedAccountsTable extends ConnectedAccounts
    with TableInfo<$ConnectedAccountsTable, ConnectedAccountEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConnectedAccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _platformMeta =
      const VerificationMeta('platform');
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
      'platform', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _usernameMeta =
      const VerificationMeta('username');
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
      'username', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
      'mode', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('public'));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('not_connected'));
  static const VerificationMeta _lastSyncAtMeta =
      const VerificationMeta('lastSyncAt');
  @override
  late final GeneratedColumn<DateTime> lastSyncAt = GeneratedColumn<DateTime>(
      'last_sync_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lastSyncedSubmissionIdMeta =
      const VerificationMeta('lastSyncedSubmissionId');
  @override
  late final GeneratedColumn<String> lastSyncedSubmissionId =
      GeneratedColumn<String>('last_synced_submission_id', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastSyncAddedCountMeta =
      const VerificationMeta('lastSyncAddedCount');
  @override
  late final GeneratedColumn<int> lastSyncAddedCount = GeneratedColumn<int>(
      'last_sync_added_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastErrorCodeMeta =
      const VerificationMeta('lastErrorCode');
  @override
  late final GeneratedColumn<String> lastErrorCode = GeneratedColumn<String>(
      'last_error_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastErrorMessageMeta =
      const VerificationMeta('lastErrorMessage');
  @override
  late final GeneratedColumn<String> lastErrorMessage = GeneratedColumn<String>(
      'last_error_message', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _importedCountMeta =
      const VerificationMeta('importedCount');
  @override
  late final GeneratedColumn<int> importedCount = GeneratedColumn<int>(
      'imported_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _platformTotalSolvedMeta =
      const VerificationMeta('platformTotalSolved');
  @override
  late final GeneratedColumn<int> platformTotalSolved = GeneratedColumn<int>(
      'platform_total_solved', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _platformEasyCountMeta =
      const VerificationMeta('platformEasyCount');
  @override
  late final GeneratedColumn<int> platformEasyCount = GeneratedColumn<int>(
      'platform_easy_count', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _platformMediumCountMeta =
      const VerificationMeta('platformMediumCount');
  @override
  late final GeneratedColumn<int> platformMediumCount = GeneratedColumn<int>(
      'platform_medium_count', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _platformHardCountMeta =
      const VerificationMeta('platformHardCount');
  @override
  late final GeneratedColumn<int> platformHardCount = GeneratedColumn<int>(
      'platform_hard_count', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _platformStreakMeta =
      const VerificationMeta('platformStreak');
  @override
  late final GeneratedColumn<int> platformStreak = GeneratedColumn<int>(
      'platform_streak', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _platformActiveDaysMeta =
      const VerificationMeta('platformActiveDays');
  @override
  late final GeneratedColumn<int> platformActiveDays = GeneratedColumn<int>(
      'platform_active_days', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        platform,
        username,
        mode,
        status,
        lastSyncAt,
        lastSyncedSubmissionId,
        lastSyncAddedCount,
        lastErrorCode,
        lastErrorMessage,
        importedCount,
        platformTotalSolved,
        platformEasyCount,
        platformMediumCount,
        platformHardCount,
        platformStreak,
        platformActiveDays,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'connected_accounts';
  @override
  VerificationContext validateIntegrity(
      Insertable<ConnectedAccountEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('platform')) {
      context.handle(_platformMeta,
          platform.isAcceptableOrUnknown(data['platform']!, _platformMeta));
    } else if (isInserting) {
      context.missing(_platformMeta);
    }
    if (data.containsKey('username')) {
      context.handle(_usernameMeta,
          username.isAcceptableOrUnknown(data['username']!, _usernameMeta));
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
          _modeMeta, mode.isAcceptableOrUnknown(data['mode']!, _modeMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('last_sync_at')) {
      context.handle(
          _lastSyncAtMeta,
          lastSyncAt.isAcceptableOrUnknown(
              data['last_sync_at']!, _lastSyncAtMeta));
    }
    if (data.containsKey('last_synced_submission_id')) {
      context.handle(
          _lastSyncedSubmissionIdMeta,
          lastSyncedSubmissionId.isAcceptableOrUnknown(
              data['last_synced_submission_id']!, _lastSyncedSubmissionIdMeta));
    }
    if (data.containsKey('last_sync_added_count')) {
      context.handle(
          _lastSyncAddedCountMeta,
          lastSyncAddedCount.isAcceptableOrUnknown(
              data['last_sync_added_count']!, _lastSyncAddedCountMeta));
    }
    if (data.containsKey('last_error_code')) {
      context.handle(
          _lastErrorCodeMeta,
          lastErrorCode.isAcceptableOrUnknown(
              data['last_error_code']!, _lastErrorCodeMeta));
    }
    if (data.containsKey('last_error_message')) {
      context.handle(
          _lastErrorMessageMeta,
          lastErrorMessage.isAcceptableOrUnknown(
              data['last_error_message']!, _lastErrorMessageMeta));
    }
    if (data.containsKey('imported_count')) {
      context.handle(
          _importedCountMeta,
          importedCount.isAcceptableOrUnknown(
              data['imported_count']!, _importedCountMeta));
    }
    if (data.containsKey('platform_total_solved')) {
      context.handle(
          _platformTotalSolvedMeta,
          platformTotalSolved.isAcceptableOrUnknown(
              data['platform_total_solved']!, _platformTotalSolvedMeta));
    }
    if (data.containsKey('platform_easy_count')) {
      context.handle(
          _platformEasyCountMeta,
          platformEasyCount.isAcceptableOrUnknown(
              data['platform_easy_count']!, _platformEasyCountMeta));
    }
    if (data.containsKey('platform_medium_count')) {
      context.handle(
          _platformMediumCountMeta,
          platformMediumCount.isAcceptableOrUnknown(
              data['platform_medium_count']!, _platformMediumCountMeta));
    }
    if (data.containsKey('platform_hard_count')) {
      context.handle(
          _platformHardCountMeta,
          platformHardCount.isAcceptableOrUnknown(
              data['platform_hard_count']!, _platformHardCountMeta));
    }
    if (data.containsKey('platform_streak')) {
      context.handle(
          _platformStreakMeta,
          platformStreak.isAcceptableOrUnknown(
              data['platform_streak']!, _platformStreakMeta));
    }
    if (data.containsKey('platform_active_days')) {
      context.handle(
          _platformActiveDaysMeta,
          platformActiveDays.isAcceptableOrUnknown(
              data['platform_active_days']!, _platformActiveDaysMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConnectedAccountEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConnectedAccountEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      platform: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}platform'])!,
      username: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}username'])!,
      mode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mode'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      lastSyncAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}last_sync_at']),
      lastSyncedSubmissionId: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}last_synced_submission_id']),
      lastSyncAddedCount: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}last_sync_added_count'])!,
      lastErrorCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error_code']),
      lastErrorMessage: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}last_error_message']),
      importedCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}imported_count'])!,
      platformTotalSolved: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}platform_total_solved']),
      platformEasyCount: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}platform_easy_count']),
      platformMediumCount: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}platform_medium_count']),
      platformHardCount: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}platform_hard_count']),
      platformStreak: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}platform_streak']),
      platformActiveDays: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}platform_active_days']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $ConnectedAccountsTable createAlias(String alias) {
    return $ConnectedAccountsTable(attachedDatabase, alias);
  }
}

class ConnectedAccountEntry extends DataClass
    implements Insertable<ConnectedAccountEntry> {
  final String id;
  final String platform;
  final String username;
  final String mode;
  final String status;
  final DateTime? lastSyncAt;
  final String? lastSyncedSubmissionId;
  final int lastSyncAddedCount;
  final String? lastErrorCode;
  final String? lastErrorMessage;
  final int importedCount;
  final int? platformTotalSolved;
  final int? platformEasyCount;
  final int? platformMediumCount;
  final int? platformHardCount;
  final int? platformStreak;
  final int? platformActiveDays;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ConnectedAccountEntry(
      {required this.id,
      required this.platform,
      required this.username,
      required this.mode,
      required this.status,
      this.lastSyncAt,
      this.lastSyncedSubmissionId,
      required this.lastSyncAddedCount,
      this.lastErrorCode,
      this.lastErrorMessage,
      required this.importedCount,
      this.platformTotalSolved,
      this.platformEasyCount,
      this.platformMediumCount,
      this.platformHardCount,
      this.platformStreak,
      this.platformActiveDays,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['platform'] = Variable<String>(platform);
    map['username'] = Variable<String>(username);
    map['mode'] = Variable<String>(mode);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || lastSyncAt != null) {
      map['last_sync_at'] = Variable<DateTime>(lastSyncAt);
    }
    if (!nullToAbsent || lastSyncedSubmissionId != null) {
      map['last_synced_submission_id'] =
          Variable<String>(lastSyncedSubmissionId);
    }
    map['last_sync_added_count'] = Variable<int>(lastSyncAddedCount);
    if (!nullToAbsent || lastErrorCode != null) {
      map['last_error_code'] = Variable<String>(lastErrorCode);
    }
    if (!nullToAbsent || lastErrorMessage != null) {
      map['last_error_message'] = Variable<String>(lastErrorMessage);
    }
    map['imported_count'] = Variable<int>(importedCount);
    if (!nullToAbsent || platformTotalSolved != null) {
      map['platform_total_solved'] = Variable<int>(platformTotalSolved);
    }
    if (!nullToAbsent || platformEasyCount != null) {
      map['platform_easy_count'] = Variable<int>(platformEasyCount);
    }
    if (!nullToAbsent || platformMediumCount != null) {
      map['platform_medium_count'] = Variable<int>(platformMediumCount);
    }
    if (!nullToAbsent || platformHardCount != null) {
      map['platform_hard_count'] = Variable<int>(platformHardCount);
    }
    if (!nullToAbsent || platformStreak != null) {
      map['platform_streak'] = Variable<int>(platformStreak);
    }
    if (!nullToAbsent || platformActiveDays != null) {
      map['platform_active_days'] = Variable<int>(platformActiveDays);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ConnectedAccountsCompanion toCompanion(bool nullToAbsent) {
    return ConnectedAccountsCompanion(
      id: Value(id),
      platform: Value(platform),
      username: Value(username),
      mode: Value(mode),
      status: Value(status),
      lastSyncAt: lastSyncAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncAt),
      lastSyncedSubmissionId: lastSyncedSubmissionId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedSubmissionId),
      lastSyncAddedCount: Value(lastSyncAddedCount),
      lastErrorCode: lastErrorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorCode),
      lastErrorMessage: lastErrorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorMessage),
      importedCount: Value(importedCount),
      platformTotalSolved: platformTotalSolved == null && nullToAbsent
          ? const Value.absent()
          : Value(platformTotalSolved),
      platformEasyCount: platformEasyCount == null && nullToAbsent
          ? const Value.absent()
          : Value(platformEasyCount),
      platformMediumCount: platformMediumCount == null && nullToAbsent
          ? const Value.absent()
          : Value(platformMediumCount),
      platformHardCount: platformHardCount == null && nullToAbsent
          ? const Value.absent()
          : Value(platformHardCount),
      platformStreak: platformStreak == null && nullToAbsent
          ? const Value.absent()
          : Value(platformStreak),
      platformActiveDays: platformActiveDays == null && nullToAbsent
          ? const Value.absent()
          : Value(platformActiveDays),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ConnectedAccountEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConnectedAccountEntry(
      id: serializer.fromJson<String>(json['id']),
      platform: serializer.fromJson<String>(json['platform']),
      username: serializer.fromJson<String>(json['username']),
      mode: serializer.fromJson<String>(json['mode']),
      status: serializer.fromJson<String>(json['status']),
      lastSyncAt: serializer.fromJson<DateTime?>(json['lastSyncAt']),
      lastSyncedSubmissionId:
          serializer.fromJson<String?>(json['lastSyncedSubmissionId']),
      lastSyncAddedCount: serializer.fromJson<int>(json['lastSyncAddedCount']),
      lastErrorCode: serializer.fromJson<String?>(json['lastErrorCode']),
      lastErrorMessage: serializer.fromJson<String?>(json['lastErrorMessage']),
      importedCount: serializer.fromJson<int>(json['importedCount']),
      platformTotalSolved:
          serializer.fromJson<int?>(json['platformTotalSolved']),
      platformEasyCount: serializer.fromJson<int?>(json['platformEasyCount']),
      platformMediumCount:
          serializer.fromJson<int?>(json['platformMediumCount']),
      platformHardCount: serializer.fromJson<int?>(json['platformHardCount']),
      platformStreak: serializer.fromJson<int?>(json['platformStreak']),
      platformActiveDays: serializer.fromJson<int?>(json['platformActiveDays']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'platform': serializer.toJson<String>(platform),
      'username': serializer.toJson<String>(username),
      'mode': serializer.toJson<String>(mode),
      'status': serializer.toJson<String>(status),
      'lastSyncAt': serializer.toJson<DateTime?>(lastSyncAt),
      'lastSyncedSubmissionId':
          serializer.toJson<String?>(lastSyncedSubmissionId),
      'lastSyncAddedCount': serializer.toJson<int>(lastSyncAddedCount),
      'lastErrorCode': serializer.toJson<String?>(lastErrorCode),
      'lastErrorMessage': serializer.toJson<String?>(lastErrorMessage),
      'importedCount': serializer.toJson<int>(importedCount),
      'platformTotalSolved': serializer.toJson<int?>(platformTotalSolved),
      'platformEasyCount': serializer.toJson<int?>(platformEasyCount),
      'platformMediumCount': serializer.toJson<int?>(platformMediumCount),
      'platformHardCount': serializer.toJson<int?>(platformHardCount),
      'platformStreak': serializer.toJson<int?>(platformStreak),
      'platformActiveDays': serializer.toJson<int?>(platformActiveDays),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ConnectedAccountEntry copyWith(
          {String? id,
          String? platform,
          String? username,
          String? mode,
          String? status,
          Value<DateTime?> lastSyncAt = const Value.absent(),
          Value<String?> lastSyncedSubmissionId = const Value.absent(),
          int? lastSyncAddedCount,
          Value<String?> lastErrorCode = const Value.absent(),
          Value<String?> lastErrorMessage = const Value.absent(),
          int? importedCount,
          Value<int?> platformTotalSolved = const Value.absent(),
          Value<int?> platformEasyCount = const Value.absent(),
          Value<int?> platformMediumCount = const Value.absent(),
          Value<int?> platformHardCount = const Value.absent(),
          Value<int?> platformStreak = const Value.absent(),
          Value<int?> platformActiveDays = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      ConnectedAccountEntry(
        id: id ?? this.id,
        platform: platform ?? this.platform,
        username: username ?? this.username,
        mode: mode ?? this.mode,
        status: status ?? this.status,
        lastSyncAt: lastSyncAt.present ? lastSyncAt.value : this.lastSyncAt,
        lastSyncedSubmissionId: lastSyncedSubmissionId.present
            ? lastSyncedSubmissionId.value
            : this.lastSyncedSubmissionId,
        lastSyncAddedCount: lastSyncAddedCount ?? this.lastSyncAddedCount,
        lastErrorCode:
            lastErrorCode.present ? lastErrorCode.value : this.lastErrorCode,
        lastErrorMessage: lastErrorMessage.present
            ? lastErrorMessage.value
            : this.lastErrorMessage,
        importedCount: importedCount ?? this.importedCount,
        platformTotalSolved: platformTotalSolved.present
            ? platformTotalSolved.value
            : this.platformTotalSolved,
        platformEasyCount: platformEasyCount.present
            ? platformEasyCount.value
            : this.platformEasyCount,
        platformMediumCount: platformMediumCount.present
            ? platformMediumCount.value
            : this.platformMediumCount,
        platformHardCount: platformHardCount.present
            ? platformHardCount.value
            : this.platformHardCount,
        platformStreak:
            platformStreak.present ? platformStreak.value : this.platformStreak,
        platformActiveDays: platformActiveDays.present
            ? platformActiveDays.value
            : this.platformActiveDays,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  ConnectedAccountEntry copyWithCompanion(ConnectedAccountsCompanion data) {
    return ConnectedAccountEntry(
      id: data.id.present ? data.id.value : this.id,
      platform: data.platform.present ? data.platform.value : this.platform,
      username: data.username.present ? data.username.value : this.username,
      mode: data.mode.present ? data.mode.value : this.mode,
      status: data.status.present ? data.status.value : this.status,
      lastSyncAt:
          data.lastSyncAt.present ? data.lastSyncAt.value : this.lastSyncAt,
      lastSyncedSubmissionId: data.lastSyncedSubmissionId.present
          ? data.lastSyncedSubmissionId.value
          : this.lastSyncedSubmissionId,
      lastSyncAddedCount: data.lastSyncAddedCount.present
          ? data.lastSyncAddedCount.value
          : this.lastSyncAddedCount,
      lastErrorCode: data.lastErrorCode.present
          ? data.lastErrorCode.value
          : this.lastErrorCode,
      lastErrorMessage: data.lastErrorMessage.present
          ? data.lastErrorMessage.value
          : this.lastErrorMessage,
      importedCount: data.importedCount.present
          ? data.importedCount.value
          : this.importedCount,
      platformTotalSolved: data.platformTotalSolved.present
          ? data.platformTotalSolved.value
          : this.platformTotalSolved,
      platformEasyCount: data.platformEasyCount.present
          ? data.platformEasyCount.value
          : this.platformEasyCount,
      platformMediumCount: data.platformMediumCount.present
          ? data.platformMediumCount.value
          : this.platformMediumCount,
      platformHardCount: data.platformHardCount.present
          ? data.platformHardCount.value
          : this.platformHardCount,
      platformStreak: data.platformStreak.present
          ? data.platformStreak.value
          : this.platformStreak,
      platformActiveDays: data.platformActiveDays.present
          ? data.platformActiveDays.value
          : this.platformActiveDays,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConnectedAccountEntry(')
          ..write('id: $id, ')
          ..write('platform: $platform, ')
          ..write('username: $username, ')
          ..write('mode: $mode, ')
          ..write('status: $status, ')
          ..write('lastSyncAt: $lastSyncAt, ')
          ..write('lastSyncedSubmissionId: $lastSyncedSubmissionId, ')
          ..write('lastSyncAddedCount: $lastSyncAddedCount, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('lastErrorMessage: $lastErrorMessage, ')
          ..write('importedCount: $importedCount, ')
          ..write('platformTotalSolved: $platformTotalSolved, ')
          ..write('platformEasyCount: $platformEasyCount, ')
          ..write('platformMediumCount: $platformMediumCount, ')
          ..write('platformHardCount: $platformHardCount, ')
          ..write('platformStreak: $platformStreak, ')
          ..write('platformActiveDays: $platformActiveDays, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      platform,
      username,
      mode,
      status,
      lastSyncAt,
      lastSyncedSubmissionId,
      lastSyncAddedCount,
      lastErrorCode,
      lastErrorMessage,
      importedCount,
      platformTotalSolved,
      platformEasyCount,
      platformMediumCount,
      platformHardCount,
      platformStreak,
      platformActiveDays,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConnectedAccountEntry &&
          other.id == this.id &&
          other.platform == this.platform &&
          other.username == this.username &&
          other.mode == this.mode &&
          other.status == this.status &&
          other.lastSyncAt == this.lastSyncAt &&
          other.lastSyncedSubmissionId == this.lastSyncedSubmissionId &&
          other.lastSyncAddedCount == this.lastSyncAddedCount &&
          other.lastErrorCode == this.lastErrorCode &&
          other.lastErrorMessage == this.lastErrorMessage &&
          other.importedCount == this.importedCount &&
          other.platformTotalSolved == this.platformTotalSolved &&
          other.platformEasyCount == this.platformEasyCount &&
          other.platformMediumCount == this.platformMediumCount &&
          other.platformHardCount == this.platformHardCount &&
          other.platformStreak == this.platformStreak &&
          other.platformActiveDays == this.platformActiveDays &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ConnectedAccountsCompanion
    extends UpdateCompanion<ConnectedAccountEntry> {
  final Value<String> id;
  final Value<String> platform;
  final Value<String> username;
  final Value<String> mode;
  final Value<String> status;
  final Value<DateTime?> lastSyncAt;
  final Value<String?> lastSyncedSubmissionId;
  final Value<int> lastSyncAddedCount;
  final Value<String?> lastErrorCode;
  final Value<String?> lastErrorMessage;
  final Value<int> importedCount;
  final Value<int?> platformTotalSolved;
  final Value<int?> platformEasyCount;
  final Value<int?> platformMediumCount;
  final Value<int?> platformHardCount;
  final Value<int?> platformStreak;
  final Value<int?> platformActiveDays;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ConnectedAccountsCompanion({
    this.id = const Value.absent(),
    this.platform = const Value.absent(),
    this.username = const Value.absent(),
    this.mode = const Value.absent(),
    this.status = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
    this.lastSyncedSubmissionId = const Value.absent(),
    this.lastSyncAddedCount = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.lastErrorMessage = const Value.absent(),
    this.importedCount = const Value.absent(),
    this.platformTotalSolved = const Value.absent(),
    this.platformEasyCount = const Value.absent(),
    this.platformMediumCount = const Value.absent(),
    this.platformHardCount = const Value.absent(),
    this.platformStreak = const Value.absent(),
    this.platformActiveDays = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConnectedAccountsCompanion.insert({
    required String id,
    required String platform,
    required String username,
    this.mode = const Value.absent(),
    this.status = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
    this.lastSyncedSubmissionId = const Value.absent(),
    this.lastSyncAddedCount = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.lastErrorMessage = const Value.absent(),
    this.importedCount = const Value.absent(),
    this.platformTotalSolved = const Value.absent(),
    this.platformEasyCount = const Value.absent(),
    this.platformMediumCount = const Value.absent(),
    this.platformHardCount = const Value.absent(),
    this.platformStreak = const Value.absent(),
    this.platformActiveDays = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        platform = Value(platform),
        username = Value(username);
  static Insertable<ConnectedAccountEntry> custom({
    Expression<String>? id,
    Expression<String>? platform,
    Expression<String>? username,
    Expression<String>? mode,
    Expression<String>? status,
    Expression<DateTime>? lastSyncAt,
    Expression<String>? lastSyncedSubmissionId,
    Expression<int>? lastSyncAddedCount,
    Expression<String>? lastErrorCode,
    Expression<String>? lastErrorMessage,
    Expression<int>? importedCount,
    Expression<int>? platformTotalSolved,
    Expression<int>? platformEasyCount,
    Expression<int>? platformMediumCount,
    Expression<int>? platformHardCount,
    Expression<int>? platformStreak,
    Expression<int>? platformActiveDays,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (platform != null) 'platform': platform,
      if (username != null) 'username': username,
      if (mode != null) 'mode': mode,
      if (status != null) 'status': status,
      if (lastSyncAt != null) 'last_sync_at': lastSyncAt,
      if (lastSyncedSubmissionId != null)
        'last_synced_submission_id': lastSyncedSubmissionId,
      if (lastSyncAddedCount != null)
        'last_sync_added_count': lastSyncAddedCount,
      if (lastErrorCode != null) 'last_error_code': lastErrorCode,
      if (lastErrorMessage != null) 'last_error_message': lastErrorMessage,
      if (importedCount != null) 'imported_count': importedCount,
      if (platformTotalSolved != null)
        'platform_total_solved': platformTotalSolved,
      if (platformEasyCount != null) 'platform_easy_count': platformEasyCount,
      if (platformMediumCount != null)
        'platform_medium_count': platformMediumCount,
      if (platformHardCount != null) 'platform_hard_count': platformHardCount,
      if (platformStreak != null) 'platform_streak': platformStreak,
      if (platformActiveDays != null)
        'platform_active_days': platformActiveDays,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConnectedAccountsCompanion copyWith(
      {Value<String>? id,
      Value<String>? platform,
      Value<String>? username,
      Value<String>? mode,
      Value<String>? status,
      Value<DateTime?>? lastSyncAt,
      Value<String?>? lastSyncedSubmissionId,
      Value<int>? lastSyncAddedCount,
      Value<String?>? lastErrorCode,
      Value<String?>? lastErrorMessage,
      Value<int>? importedCount,
      Value<int?>? platformTotalSolved,
      Value<int?>? platformEasyCount,
      Value<int?>? platformMediumCount,
      Value<int?>? platformHardCount,
      Value<int?>? platformStreak,
      Value<int?>? platformActiveDays,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return ConnectedAccountsCompanion(
      id: id ?? this.id,
      platform: platform ?? this.platform,
      username: username ?? this.username,
      mode: mode ?? this.mode,
      status: status ?? this.status,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      lastSyncedSubmissionId:
          lastSyncedSubmissionId ?? this.lastSyncedSubmissionId,
      lastSyncAddedCount: lastSyncAddedCount ?? this.lastSyncAddedCount,
      lastErrorCode: lastErrorCode ?? this.lastErrorCode,
      lastErrorMessage: lastErrorMessage ?? this.lastErrorMessage,
      importedCount: importedCount ?? this.importedCount,
      platformTotalSolved: platformTotalSolved ?? this.platformTotalSolved,
      platformEasyCount: platformEasyCount ?? this.platformEasyCount,
      platformMediumCount: platformMediumCount ?? this.platformMediumCount,
      platformHardCount: platformHardCount ?? this.platformHardCount,
      platformStreak: platformStreak ?? this.platformStreak,
      platformActiveDays: platformActiveDays ?? this.platformActiveDays,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (lastSyncAt.present) {
      map['last_sync_at'] = Variable<DateTime>(lastSyncAt.value);
    }
    if (lastSyncedSubmissionId.present) {
      map['last_synced_submission_id'] =
          Variable<String>(lastSyncedSubmissionId.value);
    }
    if (lastSyncAddedCount.present) {
      map['last_sync_added_count'] = Variable<int>(lastSyncAddedCount.value);
    }
    if (lastErrorCode.present) {
      map['last_error_code'] = Variable<String>(lastErrorCode.value);
    }
    if (lastErrorMessage.present) {
      map['last_error_message'] = Variable<String>(lastErrorMessage.value);
    }
    if (importedCount.present) {
      map['imported_count'] = Variable<int>(importedCount.value);
    }
    if (platformTotalSolved.present) {
      map['platform_total_solved'] = Variable<int>(platformTotalSolved.value);
    }
    if (platformEasyCount.present) {
      map['platform_easy_count'] = Variable<int>(platformEasyCount.value);
    }
    if (platformMediumCount.present) {
      map['platform_medium_count'] = Variable<int>(platformMediumCount.value);
    }
    if (platformHardCount.present) {
      map['platform_hard_count'] = Variable<int>(platformHardCount.value);
    }
    if (platformStreak.present) {
      map['platform_streak'] = Variable<int>(platformStreak.value);
    }
    if (platformActiveDays.present) {
      map['platform_active_days'] = Variable<int>(platformActiveDays.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConnectedAccountsCompanion(')
          ..write('id: $id, ')
          ..write('platform: $platform, ')
          ..write('username: $username, ')
          ..write('mode: $mode, ')
          ..write('status: $status, ')
          ..write('lastSyncAt: $lastSyncAt, ')
          ..write('lastSyncedSubmissionId: $lastSyncedSubmissionId, ')
          ..write('lastSyncAddedCount: $lastSyncAddedCount, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('lastErrorMessage: $lastErrorMessage, ')
          ..write('importedCount: $importedCount, ')
          ..write('platformTotalSolved: $platformTotalSolved, ')
          ..write('platformEasyCount: $platformEasyCount, ')
          ..write('platformMediumCount: $platformMediumCount, ')
          ..write('platformHardCount: $platformHardCount, ')
          ..write('platformStreak: $platformStreak, ')
          ..write('platformActiveDays: $platformActiveDays, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScratchpadNotesTable extends ScratchpadNotes
    with TableInfo<$ScratchpadNotesTable, ScratchpadNoteEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScratchpadNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _problemIdMeta =
      const VerificationMeta('problemId');
  @override
  late final GeneratedColumn<String> problemId = GeneratedColumn<String>(
      'problem_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _platformMeta =
      const VerificationMeta('platform');
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
      'platform', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
      'slug', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [problemId, platform, slug, notes, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scratchpad_notes';
  @override
  VerificationContext validateIntegrity(
      Insertable<ScratchpadNoteEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('problem_id')) {
      context.handle(_problemIdMeta,
          problemId.isAcceptableOrUnknown(data['problem_id']!, _problemIdMeta));
    } else if (isInserting) {
      context.missing(_problemIdMeta);
    }
    if (data.containsKey('platform')) {
      context.handle(_platformMeta,
          platform.isAcceptableOrUnknown(data['platform']!, _platformMeta));
    } else if (isInserting) {
      context.missing(_platformMeta);
    }
    if (data.containsKey('slug')) {
      context.handle(
          _slugMeta, slug.isAcceptableOrUnknown(data['slug']!, _slugMeta));
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {problemId};
  @override
  ScratchpadNoteEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScratchpadNoteEntry(
      problemId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}problem_id'])!,
      platform: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}platform'])!,
      slug: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}slug'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $ScratchpadNotesTable createAlias(String alias) {
    return $ScratchpadNotesTable(attachedDatabase, alias);
  }
}

class ScratchpadNoteEntry extends DataClass
    implements Insertable<ScratchpadNoteEntry> {
  final String problemId;
  final String platform;
  final String slug;
  final String notes;
  final DateTime updatedAt;
  const ScratchpadNoteEntry(
      {required this.problemId,
      required this.platform,
      required this.slug,
      required this.notes,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['problem_id'] = Variable<String>(problemId);
    map['platform'] = Variable<String>(platform);
    map['slug'] = Variable<String>(slug);
    map['notes'] = Variable<String>(notes);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ScratchpadNotesCompanion toCompanion(bool nullToAbsent) {
    return ScratchpadNotesCompanion(
      problemId: Value(problemId),
      platform: Value(platform),
      slug: Value(slug),
      notes: Value(notes),
      updatedAt: Value(updatedAt),
    );
  }

  factory ScratchpadNoteEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScratchpadNoteEntry(
      problemId: serializer.fromJson<String>(json['problemId']),
      platform: serializer.fromJson<String>(json['platform']),
      slug: serializer.fromJson<String>(json['slug']),
      notes: serializer.fromJson<String>(json['notes']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'problemId': serializer.toJson<String>(problemId),
      'platform': serializer.toJson<String>(platform),
      'slug': serializer.toJson<String>(slug),
      'notes': serializer.toJson<String>(notes),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ScratchpadNoteEntry copyWith(
          {String? problemId,
          String? platform,
          String? slug,
          String? notes,
          DateTime? updatedAt}) =>
      ScratchpadNoteEntry(
        problemId: problemId ?? this.problemId,
        platform: platform ?? this.platform,
        slug: slug ?? this.slug,
        notes: notes ?? this.notes,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  ScratchpadNoteEntry copyWithCompanion(ScratchpadNotesCompanion data) {
    return ScratchpadNoteEntry(
      problemId: data.problemId.present ? data.problemId.value : this.problemId,
      platform: data.platform.present ? data.platform.value : this.platform,
      slug: data.slug.present ? data.slug.value : this.slug,
      notes: data.notes.present ? data.notes.value : this.notes,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScratchpadNoteEntry(')
          ..write('problemId: $problemId, ')
          ..write('platform: $platform, ')
          ..write('slug: $slug, ')
          ..write('notes: $notes, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(problemId, platform, slug, notes, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScratchpadNoteEntry &&
          other.problemId == this.problemId &&
          other.platform == this.platform &&
          other.slug == this.slug &&
          other.notes == this.notes &&
          other.updatedAt == this.updatedAt);
}

class ScratchpadNotesCompanion extends UpdateCompanion<ScratchpadNoteEntry> {
  final Value<String> problemId;
  final Value<String> platform;
  final Value<String> slug;
  final Value<String> notes;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ScratchpadNotesCompanion({
    this.problemId = const Value.absent(),
    this.platform = const Value.absent(),
    this.slug = const Value.absent(),
    this.notes = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScratchpadNotesCompanion.insert({
    required String problemId,
    required String platform,
    required String slug,
    this.notes = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : problemId = Value(problemId),
        platform = Value(platform),
        slug = Value(slug);
  static Insertable<ScratchpadNoteEntry> custom({
    Expression<String>? problemId,
    Expression<String>? platform,
    Expression<String>? slug,
    Expression<String>? notes,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (problemId != null) 'problem_id': problemId,
      if (platform != null) 'platform': platform,
      if (slug != null) 'slug': slug,
      if (notes != null) 'notes': notes,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScratchpadNotesCompanion copyWith(
      {Value<String>? problemId,
      Value<String>? platform,
      Value<String>? slug,
      Value<String>? notes,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return ScratchpadNotesCompanion(
      problemId: problemId ?? this.problemId,
      platform: platform ?? this.platform,
      slug: slug ?? this.slug,
      notes: notes ?? this.notes,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (problemId.present) {
      map['problem_id'] = Variable<String>(problemId.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScratchpadNotesCompanion(')
          ..write('problemId: $problemId, ')
          ..write('platform: $platform, ')
          ..write('slug: $slug, ')
          ..write('notes: $notes, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SketchesTable extends Sketches
    with TableInfo<$SketchesTable, SketchEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SketchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _problemSlugMeta =
      const VerificationMeta('problemSlug');
  @override
  late final GeneratedColumn<String> problemSlug = GeneratedColumn<String>(
      'problem_slug', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _strokeDataJsonMeta =
      const VerificationMeta('strokeDataJson');
  @override
  late final GeneratedColumn<String> strokeDataJson = GeneratedColumn<String>(
      'stroke_data_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _svgDataMeta =
      const VerificationMeta('svgData');
  @override
  late final GeneratedColumn<String> svgData = GeneratedColumn<String>(
      'svg_data', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, problemSlug, name, sortOrder, strokeDataJson, svgData, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sketches';
  @override
  VerificationContext validateIntegrity(Insertable<SketchEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('problem_slug')) {
      context.handle(
          _problemSlugMeta,
          problemSlug.isAcceptableOrUnknown(
              data['problem_slug']!, _problemSlugMeta));
    } else if (isInserting) {
      context.missing(_problemSlugMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('stroke_data_json')) {
      context.handle(
          _strokeDataJsonMeta,
          strokeDataJson.isAcceptableOrUnknown(
              data['stroke_data_json']!, _strokeDataJsonMeta));
    }
    if (data.containsKey('svg_data')) {
      context.handle(_svgDataMeta,
          svgData.isAcceptableOrUnknown(data['svg_data']!, _svgDataMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SketchEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SketchEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      problemSlug: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}problem_slug'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      strokeDataJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}stroke_data_json'])!,
      svgData: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}svg_data'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SketchesTable createAlias(String alias) {
    return $SketchesTable(attachedDatabase, alias);
  }
}

class SketchEntry extends DataClass implements Insertable<SketchEntry> {
  final String id;
  final String problemSlug;
  final String name;
  final int sortOrder;
  final String strokeDataJson;
  final String svgData;
  final DateTime updatedAt;
  const SketchEntry(
      {required this.id,
      required this.problemSlug,
      required this.name,
      required this.sortOrder,
      required this.strokeDataJson,
      required this.svgData,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['problem_slug'] = Variable<String>(problemSlug);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    map['stroke_data_json'] = Variable<String>(strokeDataJson);
    map['svg_data'] = Variable<String>(svgData);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SketchesCompanion toCompanion(bool nullToAbsent) {
    return SketchesCompanion(
      id: Value(id),
      problemSlug: Value(problemSlug),
      name: Value(name),
      sortOrder: Value(sortOrder),
      strokeDataJson: Value(strokeDataJson),
      svgData: Value(svgData),
      updatedAt: Value(updatedAt),
    );
  }

  factory SketchEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SketchEntry(
      id: serializer.fromJson<String>(json['id']),
      problemSlug: serializer.fromJson<String>(json['problemSlug']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      strokeDataJson: serializer.fromJson<String>(json['strokeDataJson']),
      svgData: serializer.fromJson<String>(json['svgData']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'problemSlug': serializer.toJson<String>(problemSlug),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'strokeDataJson': serializer.toJson<String>(strokeDataJson),
      'svgData': serializer.toJson<String>(svgData),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SketchEntry copyWith(
          {String? id,
          String? problemSlug,
          String? name,
          int? sortOrder,
          String? strokeDataJson,
          String? svgData,
          DateTime? updatedAt}) =>
      SketchEntry(
        id: id ?? this.id,
        problemSlug: problemSlug ?? this.problemSlug,
        name: name ?? this.name,
        sortOrder: sortOrder ?? this.sortOrder,
        strokeDataJson: strokeDataJson ?? this.strokeDataJson,
        svgData: svgData ?? this.svgData,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SketchEntry copyWithCompanion(SketchesCompanion data) {
    return SketchEntry(
      id: data.id.present ? data.id.value : this.id,
      problemSlug:
          data.problemSlug.present ? data.problemSlug.value : this.problemSlug,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      strokeDataJson: data.strokeDataJson.present
          ? data.strokeDataJson.value
          : this.strokeDataJson,
      svgData: data.svgData.present ? data.svgData.value : this.svgData,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SketchEntry(')
          ..write('id: $id, ')
          ..write('problemSlug: $problemSlug, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('strokeDataJson: $strokeDataJson, ')
          ..write('svgData: $svgData, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, problemSlug, name, sortOrder, strokeDataJson, svgData, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SketchEntry &&
          other.id == this.id &&
          other.problemSlug == this.problemSlug &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.strokeDataJson == this.strokeDataJson &&
          other.svgData == this.svgData &&
          other.updatedAt == this.updatedAt);
}

class SketchesCompanion extends UpdateCompanion<SketchEntry> {
  final Value<String> id;
  final Value<String> problemSlug;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<String> strokeDataJson;
  final Value<String> svgData;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SketchesCompanion({
    this.id = const Value.absent(),
    this.problemSlug = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.strokeDataJson = const Value.absent(),
    this.svgData = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SketchesCompanion.insert({
    required String id,
    required String problemSlug,
    required String name,
    this.sortOrder = const Value.absent(),
    this.strokeDataJson = const Value.absent(),
    this.svgData = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        problemSlug = Value(problemSlug),
        name = Value(name);
  static Insertable<SketchEntry> custom({
    Expression<String>? id,
    Expression<String>? problemSlug,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<String>? strokeDataJson,
    Expression<String>? svgData,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (problemSlug != null) 'problem_slug': problemSlug,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (strokeDataJson != null) 'stroke_data_json': strokeDataJson,
      if (svgData != null) 'svg_data': svgData,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SketchesCompanion copyWith(
      {Value<String>? id,
      Value<String>? problemSlug,
      Value<String>? name,
      Value<int>? sortOrder,
      Value<String>? strokeDataJson,
      Value<String>? svgData,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return SketchesCompanion(
      id: id ?? this.id,
      problemSlug: problemSlug ?? this.problemSlug,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      strokeDataJson: strokeDataJson ?? this.strokeDataJson,
      svgData: svgData ?? this.svgData,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (problemSlug.present) {
      map['problem_slug'] = Variable<String>(problemSlug.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (strokeDataJson.present) {
      map['stroke_data_json'] = Variable<String>(strokeDataJson.value);
    }
    if (svgData.present) {
      map['svg_data'] = Variable<String>(svgData.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SketchesCompanion(')
          ..write('id: $id, ')
          ..write('problemSlug: $problemSlug, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('strokeDataJson: $strokeDataJson, ')
          ..write('svgData: $svgData, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TopicNotesTable extends TopicNotes
    with TableInfo<$TopicNotesTable, TopicNoteEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TopicNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _topicMeta = const VerificationMeta('topic');
  @override
  late final GeneratedColumn<String> topic = GeneratedColumn<String>(
      'topic', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contentMarkdownMeta =
      const VerificationMeta('contentMarkdown');
  @override
  late final GeneratedColumn<String> contentMarkdown = GeneratedColumn<String>(
      'content_markdown', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [topic, contentMarkdown, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'topic_notes';
  @override
  VerificationContext validateIntegrity(Insertable<TopicNoteEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('topic')) {
      context.handle(
          _topicMeta, topic.isAcceptableOrUnknown(data['topic']!, _topicMeta));
    } else if (isInserting) {
      context.missing(_topicMeta);
    }
    if (data.containsKey('content_markdown')) {
      context.handle(
          _contentMarkdownMeta,
          contentMarkdown.isAcceptableOrUnknown(
              data['content_markdown']!, _contentMarkdownMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {topic};
  @override
  TopicNoteEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TopicNoteEntry(
      topic: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}topic'])!,
      contentMarkdown: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}content_markdown'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $TopicNotesTable createAlias(String alias) {
    return $TopicNotesTable(attachedDatabase, alias);
  }
}

class TopicNoteEntry extends DataClass implements Insertable<TopicNoteEntry> {
  final String topic;
  final String contentMarkdown;
  final DateTime updatedAt;
  const TopicNoteEntry(
      {required this.topic,
      required this.contentMarkdown,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['topic'] = Variable<String>(topic);
    map['content_markdown'] = Variable<String>(contentMarkdown);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TopicNotesCompanion toCompanion(bool nullToAbsent) {
    return TopicNotesCompanion(
      topic: Value(topic),
      contentMarkdown: Value(contentMarkdown),
      updatedAt: Value(updatedAt),
    );
  }

  factory TopicNoteEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TopicNoteEntry(
      topic: serializer.fromJson<String>(json['topic']),
      contentMarkdown: serializer.fromJson<String>(json['contentMarkdown']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'topic': serializer.toJson<String>(topic),
      'contentMarkdown': serializer.toJson<String>(contentMarkdown),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  TopicNoteEntry copyWith(
          {String? topic, String? contentMarkdown, DateTime? updatedAt}) =>
      TopicNoteEntry(
        topic: topic ?? this.topic,
        contentMarkdown: contentMarkdown ?? this.contentMarkdown,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  TopicNoteEntry copyWithCompanion(TopicNotesCompanion data) {
    return TopicNoteEntry(
      topic: data.topic.present ? data.topic.value : this.topic,
      contentMarkdown: data.contentMarkdown.present
          ? data.contentMarkdown.value
          : this.contentMarkdown,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TopicNoteEntry(')
          ..write('topic: $topic, ')
          ..write('contentMarkdown: $contentMarkdown, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(topic, contentMarkdown, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TopicNoteEntry &&
          other.topic == this.topic &&
          other.contentMarkdown == this.contentMarkdown &&
          other.updatedAt == this.updatedAt);
}

class TopicNotesCompanion extends UpdateCompanion<TopicNoteEntry> {
  final Value<String> topic;
  final Value<String> contentMarkdown;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const TopicNotesCompanion({
    this.topic = const Value.absent(),
    this.contentMarkdown = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TopicNotesCompanion.insert({
    required String topic,
    this.contentMarkdown = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : topic = Value(topic);
  static Insertable<TopicNoteEntry> custom({
    Expression<String>? topic,
    Expression<String>? contentMarkdown,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (topic != null) 'topic': topic,
      if (contentMarkdown != null) 'content_markdown': contentMarkdown,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TopicNotesCompanion copyWith(
      {Value<String>? topic,
      Value<String>? contentMarkdown,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return TopicNotesCompanion(
      topic: topic ?? this.topic,
      contentMarkdown: contentMarkdown ?? this.contentMarkdown,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (topic.present) {
      map['topic'] = Variable<String>(topic.value);
    }
    if (contentMarkdown.present) {
      map['content_markdown'] = Variable<String>(contentMarkdown.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TopicNotesCompanion(')
          ..write('topic: $topic, ')
          ..write('contentMarkdown: $contentMarkdown, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserTemplatesTable extends UserTemplates
    with TableInfo<$UserTemplatesTable, UserTemplateEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _topicMeta = const VerificationMeta('topic');
  @override
  late final GeneratedColumn<String> topic = GeneratedColumn<String>(
      'topic', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _languageMeta =
      const VerificationMeta('language');
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
      'language', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _templateNameMeta =
      const VerificationMeta('templateName');
  @override
  late final GeneratedColumn<String> templateName = GeneratedColumn<String>(
      'template_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
      'code', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _isDefaultMeta =
      const VerificationMeta('isDefault');
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
      'is_default', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_default" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, topic, language, templateName, code, isDefault, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_templates';
  @override
  VerificationContext validateIntegrity(Insertable<UserTemplateEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('topic')) {
      context.handle(
          _topicMeta, topic.isAcceptableOrUnknown(data['topic']!, _topicMeta));
    } else if (isInserting) {
      context.missing(_topicMeta);
    }
    if (data.containsKey('language')) {
      context.handle(_languageMeta,
          language.isAcceptableOrUnknown(data['language']!, _languageMeta));
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('template_name')) {
      context.handle(
          _templateNameMeta,
          templateName.isAcceptableOrUnknown(
              data['template_name']!, _templateNameMeta));
    } else if (isInserting) {
      context.missing(_templateNameMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
          _codeMeta, code.isAcceptableOrUnknown(data['code']!, _codeMeta));
    }
    if (data.containsKey('is_default')) {
      context.handle(_isDefaultMeta,
          isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserTemplateEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserTemplateEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      topic: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}topic'])!,
      language: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}language'])!,
      templateName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}template_name'])!,
      code: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}code'])!,
      isDefault: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_default'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $UserTemplatesTable createAlias(String alias) {
    return $UserTemplatesTable(attachedDatabase, alias);
  }
}

class UserTemplateEntry extends DataClass
    implements Insertable<UserTemplateEntry> {
  final String id;
  final String topic;
  final String language;
  final String templateName;
  final String code;
  final bool isDefault;
  final DateTime updatedAt;
  const UserTemplateEntry(
      {required this.id,
      required this.topic,
      required this.language,
      required this.templateName,
      required this.code,
      required this.isDefault,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['topic'] = Variable<String>(topic);
    map['language'] = Variable<String>(language);
    map['template_name'] = Variable<String>(templateName);
    map['code'] = Variable<String>(code);
    map['is_default'] = Variable<bool>(isDefault);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserTemplatesCompanion toCompanion(bool nullToAbsent) {
    return UserTemplatesCompanion(
      id: Value(id),
      topic: Value(topic),
      language: Value(language),
      templateName: Value(templateName),
      code: Value(code),
      isDefault: Value(isDefault),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserTemplateEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserTemplateEntry(
      id: serializer.fromJson<String>(json['id']),
      topic: serializer.fromJson<String>(json['topic']),
      language: serializer.fromJson<String>(json['language']),
      templateName: serializer.fromJson<String>(json['templateName']),
      code: serializer.fromJson<String>(json['code']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'topic': serializer.toJson<String>(topic),
      'language': serializer.toJson<String>(language),
      'templateName': serializer.toJson<String>(templateName),
      'code': serializer.toJson<String>(code),
      'isDefault': serializer.toJson<bool>(isDefault),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserTemplateEntry copyWith(
          {String? id,
          String? topic,
          String? language,
          String? templateName,
          String? code,
          bool? isDefault,
          DateTime? updatedAt}) =>
      UserTemplateEntry(
        id: id ?? this.id,
        topic: topic ?? this.topic,
        language: language ?? this.language,
        templateName: templateName ?? this.templateName,
        code: code ?? this.code,
        isDefault: isDefault ?? this.isDefault,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  UserTemplateEntry copyWithCompanion(UserTemplatesCompanion data) {
    return UserTemplateEntry(
      id: data.id.present ? data.id.value : this.id,
      topic: data.topic.present ? data.topic.value : this.topic,
      language: data.language.present ? data.language.value : this.language,
      templateName: data.templateName.present
          ? data.templateName.value
          : this.templateName,
      code: data.code.present ? data.code.value : this.code,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserTemplateEntry(')
          ..write('id: $id, ')
          ..write('topic: $topic, ')
          ..write('language: $language, ')
          ..write('templateName: $templateName, ')
          ..write('code: $code, ')
          ..write('isDefault: $isDefault, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, topic, language, templateName, code, isDefault, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserTemplateEntry &&
          other.id == this.id &&
          other.topic == this.topic &&
          other.language == this.language &&
          other.templateName == this.templateName &&
          other.code == this.code &&
          other.isDefault == this.isDefault &&
          other.updatedAt == this.updatedAt);
}

class UserTemplatesCompanion extends UpdateCompanion<UserTemplateEntry> {
  final Value<String> id;
  final Value<String> topic;
  final Value<String> language;
  final Value<String> templateName;
  final Value<String> code;
  final Value<bool> isDefault;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const UserTemplatesCompanion({
    this.id = const Value.absent(),
    this.topic = const Value.absent(),
    this.language = const Value.absent(),
    this.templateName = const Value.absent(),
    this.code = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserTemplatesCompanion.insert({
    required String id,
    required String topic,
    required String language,
    required String templateName,
    this.code = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        topic = Value(topic),
        language = Value(language),
        templateName = Value(templateName);
  static Insertable<UserTemplateEntry> custom({
    Expression<String>? id,
    Expression<String>? topic,
    Expression<String>? language,
    Expression<String>? templateName,
    Expression<String>? code,
    Expression<bool>? isDefault,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (topic != null) 'topic': topic,
      if (language != null) 'language': language,
      if (templateName != null) 'template_name': templateName,
      if (code != null) 'code': code,
      if (isDefault != null) 'is_default': isDefault,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserTemplatesCompanion copyWith(
      {Value<String>? id,
      Value<String>? topic,
      Value<String>? language,
      Value<String>? templateName,
      Value<String>? code,
      Value<bool>? isDefault,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return UserTemplatesCompanion(
      id: id ?? this.id,
      topic: topic ?? this.topic,
      language: language ?? this.language,
      templateName: templateName ?? this.templateName,
      code: code ?? this.code,
      isDefault: isDefault ?? this.isDefault,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (topic.present) {
      map['topic'] = Variable<String>(topic.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (templateName.present) {
      map['template_name'] = Variable<String>(templateName.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('topic: $topic, ')
          ..write('language: $language, ')
          ..write('templateName: $templateName, ')
          ..write('code: $code, ')
          ..write('isDefault: $isDefault, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RepoSettingsTable extends RepoSettings
    with TableInfo<$RepoSettingsTable, RepoSettingsEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RepoSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('default'));
  static const VerificationMeta _repoOwnerMeta =
      const VerificationMeta('repoOwner');
  @override
  late final GeneratedColumn<String> repoOwner = GeneratedColumn<String>(
      'repo_owner', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _repoNameMeta =
      const VerificationMeta('repoName');
  @override
  late final GeneratedColumn<String> repoName = GeneratedColumn<String>(
      'repo_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _defaultBranchMeta =
      const VerificationMeta('defaultBranch');
  @override
  late final GeneratedColumn<String> defaultBranch = GeneratedColumn<String>(
      'default_branch', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('main'));
  static const VerificationMeta _syncFolderMeta =
      const VerificationMeta('syncFolder');
  @override
  late final GeneratedColumn<String> syncFolder = GeneratedColumn<String>(
      'sync_folder', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('solutions'));
  static const VerificationMeta _useDifficultyFoldersMeta =
      const VerificationMeta('useDifficultyFolders');
  @override
  late final GeneratedColumn<bool> useDifficultyFolders = GeneratedColumn<bool>(
      'use_difficulty_folders', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("use_difficulty_folders" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _useLanguageFoldersMeta =
      const VerificationMeta('useLanguageFolders');
  @override
  late final GeneratedColumn<bool> useLanguageFolders = GeneratedColumn<bool>(
      'use_language_folders', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("use_language_folders" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _useTimestampFilenamesMeta =
      const VerificationMeta('useTimestampFilenames');
  @override
  late final GeneratedColumn<bool> useTimestampFilenames =
      GeneratedColumn<bool>('use_timestamp_filenames', aliasedName, false,
          type: DriftSqlType.bool,
          requiredDuringInsert: false,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'CHECK ("use_timestamp_filenames" IN (0, 1))'),
          defaultValue: const Constant(false));
  static const VerificationMeta _commitMessageTemplateMeta =
      const VerificationMeta('commitMessageTemplate');
  @override
  late final GeneratedColumn<String> commitMessageTemplate =
      GeneratedColumn<String>('commit_message_template', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue:
              const Constant('{platform} {number} {problem} - Code Orbit'));
  static const VerificationMeta _repeatSolvePolicyMeta =
      const VerificationMeta('repeatSolvePolicy');
  @override
  late final GeneratedColumn<String> repeatSolvePolicy =
      GeneratedColumn<String>('repeat_solve_policy', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('update_all'));
  static const VerificationMeta _syncReadmeMeta =
      const VerificationMeta('syncReadme');
  @override
  late final GeneratedColumn<bool> syncReadme = GeneratedColumn<bool>(
      'sync_readme', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("sync_readme" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _syncNotesAndSketchesMeta =
      const VerificationMeta('syncNotesAndSketches');
  @override
  late final GeneratedColumn<bool> syncNotesAndSketches = GeneratedColumn<bool>(
      'sync_notes_and_sketches', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("sync_notes_and_sketches" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        repoOwner,
        repoName,
        defaultBranch,
        syncFolder,
        useDifficultyFolders,
        useLanguageFolders,
        useTimestampFilenames,
        commitMessageTemplate,
        repeatSolvePolicy,
        syncReadme,
        syncNotesAndSketches,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'repo_settings';
  @override
  VerificationContext validateIntegrity(Insertable<RepoSettingsEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('repo_owner')) {
      context.handle(_repoOwnerMeta,
          repoOwner.isAcceptableOrUnknown(data['repo_owner']!, _repoOwnerMeta));
    }
    if (data.containsKey('repo_name')) {
      context.handle(_repoNameMeta,
          repoName.isAcceptableOrUnknown(data['repo_name']!, _repoNameMeta));
    }
    if (data.containsKey('default_branch')) {
      context.handle(
          _defaultBranchMeta,
          defaultBranch.isAcceptableOrUnknown(
              data['default_branch']!, _defaultBranchMeta));
    }
    if (data.containsKey('sync_folder')) {
      context.handle(
          _syncFolderMeta,
          syncFolder.isAcceptableOrUnknown(
              data['sync_folder']!, _syncFolderMeta));
    }
    if (data.containsKey('use_difficulty_folders')) {
      context.handle(
          _useDifficultyFoldersMeta,
          useDifficultyFolders.isAcceptableOrUnknown(
              data['use_difficulty_folders']!, _useDifficultyFoldersMeta));
    }
    if (data.containsKey('use_language_folders')) {
      context.handle(
          _useLanguageFoldersMeta,
          useLanguageFolders.isAcceptableOrUnknown(
              data['use_language_folders']!, _useLanguageFoldersMeta));
    }
    if (data.containsKey('use_timestamp_filenames')) {
      context.handle(
          _useTimestampFilenamesMeta,
          useTimestampFilenames.isAcceptableOrUnknown(
              data['use_timestamp_filenames']!, _useTimestampFilenamesMeta));
    }
    if (data.containsKey('commit_message_template')) {
      context.handle(
          _commitMessageTemplateMeta,
          commitMessageTemplate.isAcceptableOrUnknown(
              data['commit_message_template']!, _commitMessageTemplateMeta));
    }
    if (data.containsKey('repeat_solve_policy')) {
      context.handle(
          _repeatSolvePolicyMeta,
          repeatSolvePolicy.isAcceptableOrUnknown(
              data['repeat_solve_policy']!, _repeatSolvePolicyMeta));
    }
    if (data.containsKey('sync_readme')) {
      context.handle(
          _syncReadmeMeta,
          syncReadme.isAcceptableOrUnknown(
              data['sync_readme']!, _syncReadmeMeta));
    }
    if (data.containsKey('sync_notes_and_sketches')) {
      context.handle(
          _syncNotesAndSketchesMeta,
          syncNotesAndSketches.isAcceptableOrUnknown(
              data['sync_notes_and_sketches']!, _syncNotesAndSketchesMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RepoSettingsEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RepoSettingsEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      repoOwner: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}repo_owner'])!,
      repoName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}repo_name'])!,
      defaultBranch: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}default_branch'])!,
      syncFolder: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_folder'])!,
      useDifficultyFolders: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}use_difficulty_folders'])!,
      useLanguageFolders: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}use_language_folders'])!,
      useTimestampFilenames: attachedDatabase.typeMapping.read(
          DriftSqlType.bool,
          data['${effectivePrefix}use_timestamp_filenames'])!,
      commitMessageTemplate: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}commit_message_template'])!,
      repeatSolvePolicy: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}repeat_solve_policy'])!,
      syncReadme: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}sync_readme'])!,
      syncNotesAndSketches: attachedDatabase.typeMapping.read(DriftSqlType.bool,
          data['${effectivePrefix}sync_notes_and_sketches'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $RepoSettingsTable createAlias(String alias) {
    return $RepoSettingsTable(attachedDatabase, alias);
  }
}

class RepoSettingsEntry extends DataClass
    implements Insertable<RepoSettingsEntry> {
  final String id;
  final String repoOwner;
  final String repoName;
  final String defaultBranch;
  final String syncFolder;
  final bool useDifficultyFolders;
  final bool useLanguageFolders;
  final bool useTimestampFilenames;
  final String commitMessageTemplate;
  final String repeatSolvePolicy;
  final bool syncReadme;
  final bool syncNotesAndSketches;
  final DateTime updatedAt;
  const RepoSettingsEntry(
      {required this.id,
      required this.repoOwner,
      required this.repoName,
      required this.defaultBranch,
      required this.syncFolder,
      required this.useDifficultyFolders,
      required this.useLanguageFolders,
      required this.useTimestampFilenames,
      required this.commitMessageTemplate,
      required this.repeatSolvePolicy,
      required this.syncReadme,
      required this.syncNotesAndSketches,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['repo_owner'] = Variable<String>(repoOwner);
    map['repo_name'] = Variable<String>(repoName);
    map['default_branch'] = Variable<String>(defaultBranch);
    map['sync_folder'] = Variable<String>(syncFolder);
    map['use_difficulty_folders'] = Variable<bool>(useDifficultyFolders);
    map['use_language_folders'] = Variable<bool>(useLanguageFolders);
    map['use_timestamp_filenames'] = Variable<bool>(useTimestampFilenames);
    map['commit_message_template'] = Variable<String>(commitMessageTemplate);
    map['repeat_solve_policy'] = Variable<String>(repeatSolvePolicy);
    map['sync_readme'] = Variable<bool>(syncReadme);
    map['sync_notes_and_sketches'] = Variable<bool>(syncNotesAndSketches);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RepoSettingsCompanion toCompanion(bool nullToAbsent) {
    return RepoSettingsCompanion(
      id: Value(id),
      repoOwner: Value(repoOwner),
      repoName: Value(repoName),
      defaultBranch: Value(defaultBranch),
      syncFolder: Value(syncFolder),
      useDifficultyFolders: Value(useDifficultyFolders),
      useLanguageFolders: Value(useLanguageFolders),
      useTimestampFilenames: Value(useTimestampFilenames),
      commitMessageTemplate: Value(commitMessageTemplate),
      repeatSolvePolicy: Value(repeatSolvePolicy),
      syncReadme: Value(syncReadme),
      syncNotesAndSketches: Value(syncNotesAndSketches),
      updatedAt: Value(updatedAt),
    );
  }

  factory RepoSettingsEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RepoSettingsEntry(
      id: serializer.fromJson<String>(json['id']),
      repoOwner: serializer.fromJson<String>(json['repoOwner']),
      repoName: serializer.fromJson<String>(json['repoName']),
      defaultBranch: serializer.fromJson<String>(json['defaultBranch']),
      syncFolder: serializer.fromJson<String>(json['syncFolder']),
      useDifficultyFolders:
          serializer.fromJson<bool>(json['useDifficultyFolders']),
      useLanguageFolders: serializer.fromJson<bool>(json['useLanguageFolders']),
      useTimestampFilenames:
          serializer.fromJson<bool>(json['useTimestampFilenames']),
      commitMessageTemplate:
          serializer.fromJson<String>(json['commitMessageTemplate']),
      repeatSolvePolicy: serializer.fromJson<String>(json['repeatSolvePolicy']),
      syncReadme: serializer.fromJson<bool>(json['syncReadme']),
      syncNotesAndSketches:
          serializer.fromJson<bool>(json['syncNotesAndSketches']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'repoOwner': serializer.toJson<String>(repoOwner),
      'repoName': serializer.toJson<String>(repoName),
      'defaultBranch': serializer.toJson<String>(defaultBranch),
      'syncFolder': serializer.toJson<String>(syncFolder),
      'useDifficultyFolders': serializer.toJson<bool>(useDifficultyFolders),
      'useLanguageFolders': serializer.toJson<bool>(useLanguageFolders),
      'useTimestampFilenames': serializer.toJson<bool>(useTimestampFilenames),
      'commitMessageTemplate': serializer.toJson<String>(commitMessageTemplate),
      'repeatSolvePolicy': serializer.toJson<String>(repeatSolvePolicy),
      'syncReadme': serializer.toJson<bool>(syncReadme),
      'syncNotesAndSketches': serializer.toJson<bool>(syncNotesAndSketches),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RepoSettingsEntry copyWith(
          {String? id,
          String? repoOwner,
          String? repoName,
          String? defaultBranch,
          String? syncFolder,
          bool? useDifficultyFolders,
          bool? useLanguageFolders,
          bool? useTimestampFilenames,
          String? commitMessageTemplate,
          String? repeatSolvePolicy,
          bool? syncReadme,
          bool? syncNotesAndSketches,
          DateTime? updatedAt}) =>
      RepoSettingsEntry(
        id: id ?? this.id,
        repoOwner: repoOwner ?? this.repoOwner,
        repoName: repoName ?? this.repoName,
        defaultBranch: defaultBranch ?? this.defaultBranch,
        syncFolder: syncFolder ?? this.syncFolder,
        useDifficultyFolders: useDifficultyFolders ?? this.useDifficultyFolders,
        useLanguageFolders: useLanguageFolders ?? this.useLanguageFolders,
        useTimestampFilenames:
            useTimestampFilenames ?? this.useTimestampFilenames,
        commitMessageTemplate:
            commitMessageTemplate ?? this.commitMessageTemplate,
        repeatSolvePolicy: repeatSolvePolicy ?? this.repeatSolvePolicy,
        syncReadme: syncReadme ?? this.syncReadme,
        syncNotesAndSketches: syncNotesAndSketches ?? this.syncNotesAndSketches,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  RepoSettingsEntry copyWithCompanion(RepoSettingsCompanion data) {
    return RepoSettingsEntry(
      id: data.id.present ? data.id.value : this.id,
      repoOwner: data.repoOwner.present ? data.repoOwner.value : this.repoOwner,
      repoName: data.repoName.present ? data.repoName.value : this.repoName,
      defaultBranch: data.defaultBranch.present
          ? data.defaultBranch.value
          : this.defaultBranch,
      syncFolder:
          data.syncFolder.present ? data.syncFolder.value : this.syncFolder,
      useDifficultyFolders: data.useDifficultyFolders.present
          ? data.useDifficultyFolders.value
          : this.useDifficultyFolders,
      useLanguageFolders: data.useLanguageFolders.present
          ? data.useLanguageFolders.value
          : this.useLanguageFolders,
      useTimestampFilenames: data.useTimestampFilenames.present
          ? data.useTimestampFilenames.value
          : this.useTimestampFilenames,
      commitMessageTemplate: data.commitMessageTemplate.present
          ? data.commitMessageTemplate.value
          : this.commitMessageTemplate,
      repeatSolvePolicy: data.repeatSolvePolicy.present
          ? data.repeatSolvePolicy.value
          : this.repeatSolvePolicy,
      syncReadme:
          data.syncReadme.present ? data.syncReadme.value : this.syncReadme,
      syncNotesAndSketches: data.syncNotesAndSketches.present
          ? data.syncNotesAndSketches.value
          : this.syncNotesAndSketches,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RepoSettingsEntry(')
          ..write('id: $id, ')
          ..write('repoOwner: $repoOwner, ')
          ..write('repoName: $repoName, ')
          ..write('defaultBranch: $defaultBranch, ')
          ..write('syncFolder: $syncFolder, ')
          ..write('useDifficultyFolders: $useDifficultyFolders, ')
          ..write('useLanguageFolders: $useLanguageFolders, ')
          ..write('useTimestampFilenames: $useTimestampFilenames, ')
          ..write('commitMessageTemplate: $commitMessageTemplate, ')
          ..write('repeatSolvePolicy: $repeatSolvePolicy, ')
          ..write('syncReadme: $syncReadme, ')
          ..write('syncNotesAndSketches: $syncNotesAndSketches, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      repoOwner,
      repoName,
      defaultBranch,
      syncFolder,
      useDifficultyFolders,
      useLanguageFolders,
      useTimestampFilenames,
      commitMessageTemplate,
      repeatSolvePolicy,
      syncReadme,
      syncNotesAndSketches,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RepoSettingsEntry &&
          other.id == this.id &&
          other.repoOwner == this.repoOwner &&
          other.repoName == this.repoName &&
          other.defaultBranch == this.defaultBranch &&
          other.syncFolder == this.syncFolder &&
          other.useDifficultyFolders == this.useDifficultyFolders &&
          other.useLanguageFolders == this.useLanguageFolders &&
          other.useTimestampFilenames == this.useTimestampFilenames &&
          other.commitMessageTemplate == this.commitMessageTemplate &&
          other.repeatSolvePolicy == this.repeatSolvePolicy &&
          other.syncReadme == this.syncReadme &&
          other.syncNotesAndSketches == this.syncNotesAndSketches &&
          other.updatedAt == this.updatedAt);
}

class RepoSettingsCompanion extends UpdateCompanion<RepoSettingsEntry> {
  final Value<String> id;
  final Value<String> repoOwner;
  final Value<String> repoName;
  final Value<String> defaultBranch;
  final Value<String> syncFolder;
  final Value<bool> useDifficultyFolders;
  final Value<bool> useLanguageFolders;
  final Value<bool> useTimestampFilenames;
  final Value<String> commitMessageTemplate;
  final Value<String> repeatSolvePolicy;
  final Value<bool> syncReadme;
  final Value<bool> syncNotesAndSketches;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const RepoSettingsCompanion({
    this.id = const Value.absent(),
    this.repoOwner = const Value.absent(),
    this.repoName = const Value.absent(),
    this.defaultBranch = const Value.absent(),
    this.syncFolder = const Value.absent(),
    this.useDifficultyFolders = const Value.absent(),
    this.useLanguageFolders = const Value.absent(),
    this.useTimestampFilenames = const Value.absent(),
    this.commitMessageTemplate = const Value.absent(),
    this.repeatSolvePolicy = const Value.absent(),
    this.syncReadme = const Value.absent(),
    this.syncNotesAndSketches = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RepoSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.repoOwner = const Value.absent(),
    this.repoName = const Value.absent(),
    this.defaultBranch = const Value.absent(),
    this.syncFolder = const Value.absent(),
    this.useDifficultyFolders = const Value.absent(),
    this.useLanguageFolders = const Value.absent(),
    this.useTimestampFilenames = const Value.absent(),
    this.commitMessageTemplate = const Value.absent(),
    this.repeatSolvePolicy = const Value.absent(),
    this.syncReadme = const Value.absent(),
    this.syncNotesAndSketches = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  static Insertable<RepoSettingsEntry> custom({
    Expression<String>? id,
    Expression<String>? repoOwner,
    Expression<String>? repoName,
    Expression<String>? defaultBranch,
    Expression<String>? syncFolder,
    Expression<bool>? useDifficultyFolders,
    Expression<bool>? useLanguageFolders,
    Expression<bool>? useTimestampFilenames,
    Expression<String>? commitMessageTemplate,
    Expression<String>? repeatSolvePolicy,
    Expression<bool>? syncReadme,
    Expression<bool>? syncNotesAndSketches,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (repoOwner != null) 'repo_owner': repoOwner,
      if (repoName != null) 'repo_name': repoName,
      if (defaultBranch != null) 'default_branch': defaultBranch,
      if (syncFolder != null) 'sync_folder': syncFolder,
      if (useDifficultyFolders != null)
        'use_difficulty_folders': useDifficultyFolders,
      if (useLanguageFolders != null)
        'use_language_folders': useLanguageFolders,
      if (useTimestampFilenames != null)
        'use_timestamp_filenames': useTimestampFilenames,
      if (commitMessageTemplate != null)
        'commit_message_template': commitMessageTemplate,
      if (repeatSolvePolicy != null) 'repeat_solve_policy': repeatSolvePolicy,
      if (syncReadme != null) 'sync_readme': syncReadme,
      if (syncNotesAndSketches != null)
        'sync_notes_and_sketches': syncNotesAndSketches,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RepoSettingsCompanion copyWith(
      {Value<String>? id,
      Value<String>? repoOwner,
      Value<String>? repoName,
      Value<String>? defaultBranch,
      Value<String>? syncFolder,
      Value<bool>? useDifficultyFolders,
      Value<bool>? useLanguageFolders,
      Value<bool>? useTimestampFilenames,
      Value<String>? commitMessageTemplate,
      Value<String>? repeatSolvePolicy,
      Value<bool>? syncReadme,
      Value<bool>? syncNotesAndSketches,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return RepoSettingsCompanion(
      id: id ?? this.id,
      repoOwner: repoOwner ?? this.repoOwner,
      repoName: repoName ?? this.repoName,
      defaultBranch: defaultBranch ?? this.defaultBranch,
      syncFolder: syncFolder ?? this.syncFolder,
      useDifficultyFolders: useDifficultyFolders ?? this.useDifficultyFolders,
      useLanguageFolders: useLanguageFolders ?? this.useLanguageFolders,
      useTimestampFilenames:
          useTimestampFilenames ?? this.useTimestampFilenames,
      commitMessageTemplate:
          commitMessageTemplate ?? this.commitMessageTemplate,
      repeatSolvePolicy: repeatSolvePolicy ?? this.repeatSolvePolicy,
      syncReadme: syncReadme ?? this.syncReadme,
      syncNotesAndSketches: syncNotesAndSketches ?? this.syncNotesAndSketches,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (repoOwner.present) {
      map['repo_owner'] = Variable<String>(repoOwner.value);
    }
    if (repoName.present) {
      map['repo_name'] = Variable<String>(repoName.value);
    }
    if (defaultBranch.present) {
      map['default_branch'] = Variable<String>(defaultBranch.value);
    }
    if (syncFolder.present) {
      map['sync_folder'] = Variable<String>(syncFolder.value);
    }
    if (useDifficultyFolders.present) {
      map['use_difficulty_folders'] =
          Variable<bool>(useDifficultyFolders.value);
    }
    if (useLanguageFolders.present) {
      map['use_language_folders'] = Variable<bool>(useLanguageFolders.value);
    }
    if (useTimestampFilenames.present) {
      map['use_timestamp_filenames'] =
          Variable<bool>(useTimestampFilenames.value);
    }
    if (commitMessageTemplate.present) {
      map['commit_message_template'] =
          Variable<String>(commitMessageTemplate.value);
    }
    if (repeatSolvePolicy.present) {
      map['repeat_solve_policy'] = Variable<String>(repeatSolvePolicy.value);
    }
    if (syncReadme.present) {
      map['sync_readme'] = Variable<bool>(syncReadme.value);
    }
    if (syncNotesAndSketches.present) {
      map['sync_notes_and_sketches'] =
          Variable<bool>(syncNotesAndSketches.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RepoSettingsCompanion(')
          ..write('id: $id, ')
          ..write('repoOwner: $repoOwner, ')
          ..write('repoName: $repoName, ')
          ..write('defaultBranch: $defaultBranch, ')
          ..write('syncFolder: $syncFolder, ')
          ..write('useDifficultyFolders: $useDifficultyFolders, ')
          ..write('useLanguageFolders: $useLanguageFolders, ')
          ..write('useTimestampFilenames: $useTimestampFilenames, ')
          ..write('commitMessageTemplate: $commitMessageTemplate, ')
          ..write('repeatSolvePolicy: $repeatSolvePolicy, ')
          ..write('syncReadme: $syncReadme, ')
          ..write('syncNotesAndSketches: $syncNotesAndSketches, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoneStatesTable extends StoneStates
    with TableInfo<$StoneStatesTable, StoneStateEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoneStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _stoneIdMeta =
      const VerificationMeta('stoneId');
  @override
  late final GeneratedColumn<String> stoneId = GeneratedColumn<String>(
      'stone_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _unlockedAtMeta =
      const VerificationMeta('unlockedAt');
  @override
  late final GeneratedColumn<int> unlockedAt = GeneratedColumn<int>(
      'unlocked_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _stageSeenMeta =
      const VerificationMeta('stageSeen');
  @override
  late final GeneratedColumn<int> stageSeen = GeneratedColumn<int>(
      'stage_seen', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _unlockAnimationPlayedMeta =
      const VerificationMeta('unlockAnimationPlayed');
  @override
  late final GeneratedColumn<int> unlockAnimationPlayed = GeneratedColumn<int>(
      'unlock_animation_played', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns =>
      [stoneId, unlockedAt, stageSeen, unlockAnimationPlayed];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stone_state';
  @override
  VerificationContext validateIntegrity(Insertable<StoneStateEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('stone_id')) {
      context.handle(_stoneIdMeta,
          stoneId.isAcceptableOrUnknown(data['stone_id']!, _stoneIdMeta));
    } else if (isInserting) {
      context.missing(_stoneIdMeta);
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
          _unlockedAtMeta,
          unlockedAt.isAcceptableOrUnknown(
              data['unlocked_at']!, _unlockedAtMeta));
    }
    if (data.containsKey('stage_seen')) {
      context.handle(_stageSeenMeta,
          stageSeen.isAcceptableOrUnknown(data['stage_seen']!, _stageSeenMeta));
    }
    if (data.containsKey('unlock_animation_played')) {
      context.handle(
          _unlockAnimationPlayedMeta,
          unlockAnimationPlayed.isAcceptableOrUnknown(
              data['unlock_animation_played']!, _unlockAnimationPlayedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {stoneId};
  @override
  StoneStateEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoneStateEntry(
      stoneId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}stone_id'])!,
      unlockedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}unlocked_at']),
      stageSeen: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}stage_seen'])!,
      unlockAnimationPlayed: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}unlock_animation_played'])!,
    );
  }

  @override
  $StoneStatesTable createAlias(String alias) {
    return $StoneStatesTable(attachedDatabase, alias);
  }
}

class StoneStateEntry extends DataClass implements Insertable<StoneStateEntry> {
  final String stoneId;
  final int? unlockedAt;
  final int stageSeen;
  final int unlockAnimationPlayed;
  const StoneStateEntry(
      {required this.stoneId,
      this.unlockedAt,
      required this.stageSeen,
      required this.unlockAnimationPlayed});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['stone_id'] = Variable<String>(stoneId);
    if (!nullToAbsent || unlockedAt != null) {
      map['unlocked_at'] = Variable<int>(unlockedAt);
    }
    map['stage_seen'] = Variable<int>(stageSeen);
    map['unlock_animation_played'] = Variable<int>(unlockAnimationPlayed);
    return map;
  }

  StoneStatesCompanion toCompanion(bool nullToAbsent) {
    return StoneStatesCompanion(
      stoneId: Value(stoneId),
      unlockedAt: unlockedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(unlockedAt),
      stageSeen: Value(stageSeen),
      unlockAnimationPlayed: Value(unlockAnimationPlayed),
    );
  }

  factory StoneStateEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoneStateEntry(
      stoneId: serializer.fromJson<String>(json['stoneId']),
      unlockedAt: serializer.fromJson<int?>(json['unlockedAt']),
      stageSeen: serializer.fromJson<int>(json['stageSeen']),
      unlockAnimationPlayed:
          serializer.fromJson<int>(json['unlockAnimationPlayed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'stoneId': serializer.toJson<String>(stoneId),
      'unlockedAt': serializer.toJson<int?>(unlockedAt),
      'stageSeen': serializer.toJson<int>(stageSeen),
      'unlockAnimationPlayed': serializer.toJson<int>(unlockAnimationPlayed),
    };
  }

  StoneStateEntry copyWith(
          {String? stoneId,
          Value<int?> unlockedAt = const Value.absent(),
          int? stageSeen,
          int? unlockAnimationPlayed}) =>
      StoneStateEntry(
        stoneId: stoneId ?? this.stoneId,
        unlockedAt: unlockedAt.present ? unlockedAt.value : this.unlockedAt,
        stageSeen: stageSeen ?? this.stageSeen,
        unlockAnimationPlayed:
            unlockAnimationPlayed ?? this.unlockAnimationPlayed,
      );
  StoneStateEntry copyWithCompanion(StoneStatesCompanion data) {
    return StoneStateEntry(
      stoneId: data.stoneId.present ? data.stoneId.value : this.stoneId,
      unlockedAt:
          data.unlockedAt.present ? data.unlockedAt.value : this.unlockedAt,
      stageSeen: data.stageSeen.present ? data.stageSeen.value : this.stageSeen,
      unlockAnimationPlayed: data.unlockAnimationPlayed.present
          ? data.unlockAnimationPlayed.value
          : this.unlockAnimationPlayed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoneStateEntry(')
          ..write('stoneId: $stoneId, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('stageSeen: $stageSeen, ')
          ..write('unlockAnimationPlayed: $unlockAnimationPlayed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(stoneId, unlockedAt, stageSeen, unlockAnimationPlayed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoneStateEntry &&
          other.stoneId == this.stoneId &&
          other.unlockedAt == this.unlockedAt &&
          other.stageSeen == this.stageSeen &&
          other.unlockAnimationPlayed == this.unlockAnimationPlayed);
}

class StoneStatesCompanion extends UpdateCompanion<StoneStateEntry> {
  final Value<String> stoneId;
  final Value<int?> unlockedAt;
  final Value<int> stageSeen;
  final Value<int> unlockAnimationPlayed;
  final Value<int> rowid;
  const StoneStatesCompanion({
    this.stoneId = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.stageSeen = const Value.absent(),
    this.unlockAnimationPlayed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoneStatesCompanion.insert({
    required String stoneId,
    this.unlockedAt = const Value.absent(),
    this.stageSeen = const Value.absent(),
    this.unlockAnimationPlayed = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : stoneId = Value(stoneId);
  static Insertable<StoneStateEntry> custom({
    Expression<String>? stoneId,
    Expression<int>? unlockedAt,
    Expression<int>? stageSeen,
    Expression<int>? unlockAnimationPlayed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (stoneId != null) 'stone_id': stoneId,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (stageSeen != null) 'stage_seen': stageSeen,
      if (unlockAnimationPlayed != null)
        'unlock_animation_played': unlockAnimationPlayed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoneStatesCompanion copyWith(
      {Value<String>? stoneId,
      Value<int?>? unlockedAt,
      Value<int>? stageSeen,
      Value<int>? unlockAnimationPlayed,
      Value<int>? rowid}) {
    return StoneStatesCompanion(
      stoneId: stoneId ?? this.stoneId,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      stageSeen: stageSeen ?? this.stageSeen,
      unlockAnimationPlayed:
          unlockAnimationPlayed ?? this.unlockAnimationPlayed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (stoneId.present) {
      map['stone_id'] = Variable<String>(stoneId.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<int>(unlockedAt.value);
    }
    if (stageSeen.present) {
      map['stage_seen'] = Variable<int>(stageSeen.value);
    }
    if (unlockAnimationPlayed.present) {
      map['unlock_animation_played'] =
          Variable<int>(unlockAnimationPlayed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoneStatesCompanion(')
          ..write('stoneId: $stoneId, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('stageSeen: $stageSeen, ')
          ..write('unlockAnimationPlayed: $unlockAnimationPlayed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BadgeStatesTable extends BadgeStates
    with TableInfo<$BadgeStatesTable, BadgeStateEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BadgeStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _badgeIdMeta =
      const VerificationMeta('badgeId');
  @override
  late final GeneratedColumn<String> badgeId = GeneratedColumn<String>(
      'badge_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _earnedAtMeta =
      const VerificationMeta('earnedAt');
  @override
  late final GeneratedColumn<int> earnedAt = GeneratedColumn<int>(
      'earned_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [badgeId, earnedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'badge_state';
  @override
  VerificationContext validateIntegrity(Insertable<BadgeStateEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('badge_id')) {
      context.handle(_badgeIdMeta,
          badgeId.isAcceptableOrUnknown(data['badge_id']!, _badgeIdMeta));
    } else if (isInserting) {
      context.missing(_badgeIdMeta);
    }
    if (data.containsKey('earned_at')) {
      context.handle(_earnedAtMeta,
          earnedAt.isAcceptableOrUnknown(data['earned_at']!, _earnedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {badgeId};
  @override
  BadgeStateEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BadgeStateEntry(
      badgeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}badge_id'])!,
      earnedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}earned_at']),
    );
  }

  @override
  $BadgeStatesTable createAlias(String alias) {
    return $BadgeStatesTable(attachedDatabase, alias);
  }
}

class BadgeStateEntry extends DataClass implements Insertable<BadgeStateEntry> {
  final String badgeId;
  final int? earnedAt;
  const BadgeStateEntry({required this.badgeId, this.earnedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['badge_id'] = Variable<String>(badgeId);
    if (!nullToAbsent || earnedAt != null) {
      map['earned_at'] = Variable<int>(earnedAt);
    }
    return map;
  }

  BadgeStatesCompanion toCompanion(bool nullToAbsent) {
    return BadgeStatesCompanion(
      badgeId: Value(badgeId),
      earnedAt: earnedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(earnedAt),
    );
  }

  factory BadgeStateEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BadgeStateEntry(
      badgeId: serializer.fromJson<String>(json['badgeId']),
      earnedAt: serializer.fromJson<int?>(json['earnedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'badgeId': serializer.toJson<String>(badgeId),
      'earnedAt': serializer.toJson<int?>(earnedAt),
    };
  }

  BadgeStateEntry copyWith(
          {String? badgeId, Value<int?> earnedAt = const Value.absent()}) =>
      BadgeStateEntry(
        badgeId: badgeId ?? this.badgeId,
        earnedAt: earnedAt.present ? earnedAt.value : this.earnedAt,
      );
  BadgeStateEntry copyWithCompanion(BadgeStatesCompanion data) {
    return BadgeStateEntry(
      badgeId: data.badgeId.present ? data.badgeId.value : this.badgeId,
      earnedAt: data.earnedAt.present ? data.earnedAt.value : this.earnedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BadgeStateEntry(')
          ..write('badgeId: $badgeId, ')
          ..write('earnedAt: $earnedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(badgeId, earnedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BadgeStateEntry &&
          other.badgeId == this.badgeId &&
          other.earnedAt == this.earnedAt);
}

class BadgeStatesCompanion extends UpdateCompanion<BadgeStateEntry> {
  final Value<String> badgeId;
  final Value<int?> earnedAt;
  final Value<int> rowid;
  const BadgeStatesCompanion({
    this.badgeId = const Value.absent(),
    this.earnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BadgeStatesCompanion.insert({
    required String badgeId,
    this.earnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : badgeId = Value(badgeId);
  static Insertable<BadgeStateEntry> custom({
    Expression<String>? badgeId,
    Expression<int>? earnedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (badgeId != null) 'badge_id': badgeId,
      if (earnedAt != null) 'earned_at': earnedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BadgeStatesCompanion copyWith(
      {Value<String>? badgeId, Value<int?>? earnedAt, Value<int>? rowid}) {
    return BadgeStatesCompanion(
      badgeId: badgeId ?? this.badgeId,
      earnedAt: earnedAt ?? this.earnedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (badgeId.present) {
      map['badge_id'] = Variable<String>(badgeId.value);
    }
    if (earnedAt.present) {
      map['earned_at'] = Variable<int>(earnedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BadgeStatesCompanion(')
          ..write('badgeId: $badgeId, ')
          ..write('earnedAt: $earnedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExoStatesTable extends ExoStates
    with TableInfo<$ExoStatesTable, ExoStateEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExoStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _deployCompletedAtMeta =
      const VerificationMeta('deployCompletedAt');
  @override
  late final GeneratedColumn<int> deployCompletedAt = GeneratedColumn<int>(
      'deploy_completed_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _trialCompletedAtMeta =
      const VerificationMeta('trialCompletedAt');
  @override
  late final GeneratedColumn<int> trialCompletedAt = GeneratedColumn<int>(
      'trial_completed_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, deployCompletedAt, trialCompletedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exo_state';
  @override
  VerificationContext validateIntegrity(Insertable<ExoStateEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('deploy_completed_at')) {
      context.handle(
          _deployCompletedAtMeta,
          deployCompletedAt.isAcceptableOrUnknown(
              data['deploy_completed_at']!, _deployCompletedAtMeta));
    }
    if (data.containsKey('trial_completed_at')) {
      context.handle(
          _trialCompletedAtMeta,
          trialCompletedAt.isAcceptableOrUnknown(
              data['trial_completed_at']!, _trialCompletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExoStateEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExoStateEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      deployCompletedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}deploy_completed_at']),
      trialCompletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}trial_completed_at']),
    );
  }

  @override
  $ExoStatesTable createAlias(String alias) {
    return $ExoStatesTable(attachedDatabase, alias);
  }
}

class ExoStateEntry extends DataClass implements Insertable<ExoStateEntry> {
  final int id;
  final int? deployCompletedAt;
  final int? trialCompletedAt;
  const ExoStateEntry(
      {required this.id, this.deployCompletedAt, this.trialCompletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || deployCompletedAt != null) {
      map['deploy_completed_at'] = Variable<int>(deployCompletedAt);
    }
    if (!nullToAbsent || trialCompletedAt != null) {
      map['trial_completed_at'] = Variable<int>(trialCompletedAt);
    }
    return map;
  }

  ExoStatesCompanion toCompanion(bool nullToAbsent) {
    return ExoStatesCompanion(
      id: Value(id),
      deployCompletedAt: deployCompletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deployCompletedAt),
      trialCompletedAt: trialCompletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(trialCompletedAt),
    );
  }

  factory ExoStateEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExoStateEntry(
      id: serializer.fromJson<int>(json['id']),
      deployCompletedAt: serializer.fromJson<int?>(json['deployCompletedAt']),
      trialCompletedAt: serializer.fromJson<int?>(json['trialCompletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'deployCompletedAt': serializer.toJson<int?>(deployCompletedAt),
      'trialCompletedAt': serializer.toJson<int?>(trialCompletedAt),
    };
  }

  ExoStateEntry copyWith(
          {int? id,
          Value<int?> deployCompletedAt = const Value.absent(),
          Value<int?> trialCompletedAt = const Value.absent()}) =>
      ExoStateEntry(
        id: id ?? this.id,
        deployCompletedAt: deployCompletedAt.present
            ? deployCompletedAt.value
            : this.deployCompletedAt,
        trialCompletedAt: trialCompletedAt.present
            ? trialCompletedAt.value
            : this.trialCompletedAt,
      );
  ExoStateEntry copyWithCompanion(ExoStatesCompanion data) {
    return ExoStateEntry(
      id: data.id.present ? data.id.value : this.id,
      deployCompletedAt: data.deployCompletedAt.present
          ? data.deployCompletedAt.value
          : this.deployCompletedAt,
      trialCompletedAt: data.trialCompletedAt.present
          ? data.trialCompletedAt.value
          : this.trialCompletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExoStateEntry(')
          ..write('id: $id, ')
          ..write('deployCompletedAt: $deployCompletedAt, ')
          ..write('trialCompletedAt: $trialCompletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, deployCompletedAt, trialCompletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExoStateEntry &&
          other.id == this.id &&
          other.deployCompletedAt == this.deployCompletedAt &&
          other.trialCompletedAt == this.trialCompletedAt);
}

class ExoStatesCompanion extends UpdateCompanion<ExoStateEntry> {
  final Value<int> id;
  final Value<int?> deployCompletedAt;
  final Value<int?> trialCompletedAt;
  const ExoStatesCompanion({
    this.id = const Value.absent(),
    this.deployCompletedAt = const Value.absent(),
    this.trialCompletedAt = const Value.absent(),
  });
  ExoStatesCompanion.insert({
    this.id = const Value.absent(),
    this.deployCompletedAt = const Value.absent(),
    this.trialCompletedAt = const Value.absent(),
  });
  static Insertable<ExoStateEntry> custom({
    Expression<int>? id,
    Expression<int>? deployCompletedAt,
    Expression<int>? trialCompletedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deployCompletedAt != null) 'deploy_completed_at': deployCompletedAt,
      if (trialCompletedAt != null) 'trial_completed_at': trialCompletedAt,
    });
  }

  ExoStatesCompanion copyWith(
      {Value<int>? id,
      Value<int?>? deployCompletedAt,
      Value<int?>? trialCompletedAt}) {
    return ExoStatesCompanion(
      id: id ?? this.id,
      deployCompletedAt: deployCompletedAt ?? this.deployCompletedAt,
      trialCompletedAt: trialCompletedAt ?? this.trialCompletedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (deployCompletedAt.present) {
      map['deploy_completed_at'] = Variable<int>(deployCompletedAt.value);
    }
    if (trialCompletedAt.present) {
      map['trial_completed_at'] = Variable<int>(trialCompletedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExoStatesCompanion(')
          ..write('id: $id, ')
          ..write('deployCompletedAt: $deployCompletedAt, ')
          ..write('trialCompletedAt: $trialCompletedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ActivitiesTable activities = $ActivitiesTable(this);
  late final $ReminderSettingsTable reminderSettings =
      $ReminderSettingsTable(this);
  late final $ConnectedAccountsTable connectedAccounts =
      $ConnectedAccountsTable(this);
  late final $ScratchpadNotesTable scratchpadNotes =
      $ScratchpadNotesTable(this);
  late final $SketchesTable sketches = $SketchesTable(this);
  late final $TopicNotesTable topicNotes = $TopicNotesTable(this);
  late final $UserTemplatesTable userTemplates = $UserTemplatesTable(this);
  late final $RepoSettingsTable repoSettings = $RepoSettingsTable(this);
  late final $StoneStatesTable stoneStates = $StoneStatesTable(this);
  late final $BadgeStatesTable badgeStates = $BadgeStatesTable(this);
  late final $ExoStatesTable exoStates = $ExoStatesTable(this);
  late final Index idxActivitiesCompletionDate = Index(
      'idx_activities_completion_date',
      'CREATE INDEX idx_activities_completion_date ON activities (completion_date)');
  late final Index idxActivitiesPlatform = Index('idx_activities_platform',
      'CREATE INDEX idx_activities_platform ON activities (platform)');
  late final Index idxActivitiesTopic = Index('idx_activities_topic',
      'CREATE INDEX idx_activities_topic ON activities (topic)');
  late final Index idxActivitiesDifficulty = Index('idx_activities_difficulty',
      'CREATE INDEX idx_activities_difficulty ON activities (difficulty)');
  late final Index idxActivitiesFilter = Index('idx_activities_filter',
      'CREATE INDEX idx_activities_filter ON activities (platform, difficulty, completion_date)');
  late final Index idxActivitiesExternal = Index('idx_activities_external',
      'CREATE INDEX idx_activities_external ON activities (platform, external_id)');
  late final Index idxActivitiesSource = Index('idx_activities_source',
      'CREATE INDEX idx_activities_source ON activities (source)');
  late final Index idxActivitiesSyncState = Index('idx_activities_sync_state',
      'CREATE INDEX idx_activities_sync_state ON activities (github_sync_state)');
  late final Index idxConnectedAccountsPlatform = Index(
      'idx_connected_accounts_platform',
      'CREATE INDEX idx_connected_accounts_platform ON connected_accounts (platform)');
  late final Index idxSketchesSlug = Index('idx_sketches_slug',
      'CREATE INDEX idx_sketches_slug ON sketches (problem_slug)');
  late final Index idxTemplatesTopicLang = Index('idx_templates_topic_lang',
      'CREATE INDEX idx_templates_topic_lang ON user_templates (topic, language)');
  late final ActivityDao activityDao = ActivityDao(this as AppDatabase);
  late final ReminderSettingsDao reminderSettingsDao =
      ReminderSettingsDao(this as AppDatabase);
  late final ConnectedAccountDao connectedAccountDao =
      ConnectedAccountDao(this as AppDatabase);
  late final ScratchpadDao scratchpadDao = ScratchpadDao(this as AppDatabase);
  late final StudyWorkspaceDao studyWorkspaceDao =
      StudyWorkspaceDao(this as AppDatabase);
  late final RepoSettingsDao repoSettingsDao =
      RepoSettingsDao(this as AppDatabase);
  late final StoneDao stoneDao = StoneDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        activities,
        reminderSettings,
        connectedAccounts,
        scratchpadNotes,
        sketches,
        topicNotes,
        userTemplates,
        repoSettings,
        stoneStates,
        badgeStates,
        exoStates,
        idxActivitiesCompletionDate,
        idxActivitiesPlatform,
        idxActivitiesTopic,
        idxActivitiesDifficulty,
        idxActivitiesFilter,
        idxActivitiesExternal,
        idxActivitiesSource,
        idxActivitiesSyncState,
        idxConnectedAccountsPlatform,
        idxSketchesSlug,
        idxTemplatesTopicLang
      ];
}

typedef $$ActivitiesTableCreateCompanionBuilder = ActivitiesCompanion Function({
  required String id,
  required String title,
  required String platform,
  required String topic,
  required String difficulty,
  Value<String?> problemUrl,
  required DateTime completionDate,
  Value<String?> notes,
  Value<int?> timeSpentMinutes,
  Value<DateTime> createdAt,
  Value<String> source,
  Value<String?> externalId,
  Value<String?> problemNumber,
  Value<String?> slug,
  Value<DateTime?> solvedAt,
  Value<DateTime?> firstAcceptedAt,
  Value<String?> language,
  Value<int?> runtimeMs,
  Value<double?> runtimePercentile,
  Value<int?> memoryBytes,
  Value<double?> memoryPercentile,
  Value<String?> tags,
  Value<String?> solutionCode,
  Value<String> githubSyncState,
  Value<String?> githubPath,
  Value<String?> githubCommitSha,
  Value<String?> githubCommitUrl,
  Value<String?> lastPushedContentHash,
  Value<int> rowid,
});
typedef $$ActivitiesTableUpdateCompanionBuilder = ActivitiesCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> platform,
  Value<String> topic,
  Value<String> difficulty,
  Value<String?> problemUrl,
  Value<DateTime> completionDate,
  Value<String?> notes,
  Value<int?> timeSpentMinutes,
  Value<DateTime> createdAt,
  Value<String> source,
  Value<String?> externalId,
  Value<String?> problemNumber,
  Value<String?> slug,
  Value<DateTime?> solvedAt,
  Value<DateTime?> firstAcceptedAt,
  Value<String?> language,
  Value<int?> runtimeMs,
  Value<double?> runtimePercentile,
  Value<int?> memoryBytes,
  Value<double?> memoryPercentile,
  Value<String?> tags,
  Value<String?> solutionCode,
  Value<String> githubSyncState,
  Value<String?> githubPath,
  Value<String?> githubCommitSha,
  Value<String?> githubCommitUrl,
  Value<String?> lastPushedContentHash,
  Value<int> rowid,
});

class $$ActivitiesTableFilterComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get platform => $composableBuilder(
      column: $table.platform, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get topic => $composableBuilder(
      column: $table.topic, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get problemUrl => $composableBuilder(
      column: $table.problemUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get completionDate => $composableBuilder(
      column: $table.completionDate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get timeSpentMinutes => $composableBuilder(
      column: $table.timeSpentMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get externalId => $composableBuilder(
      column: $table.externalId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get problemNumber => $composableBuilder(
      column: $table.problemNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get slug => $composableBuilder(
      column: $table.slug, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get solvedAt => $composableBuilder(
      column: $table.solvedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get firstAcceptedAt => $composableBuilder(
      column: $table.firstAcceptedAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get language => $composableBuilder(
      column: $table.language, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get runtimeMs => $composableBuilder(
      column: $table.runtimeMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get runtimePercentile => $composableBuilder(
      column: $table.runtimePercentile,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get memoryBytes => $composableBuilder(
      column: $table.memoryBytes, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get memoryPercentile => $composableBuilder(
      column: $table.memoryPercentile,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tags => $composableBuilder(
      column: $table.tags, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get solutionCode => $composableBuilder(
      column: $table.solutionCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get githubSyncState => $composableBuilder(
      column: $table.githubSyncState,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get githubPath => $composableBuilder(
      column: $table.githubPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get githubCommitSha => $composableBuilder(
      column: $table.githubCommitSha,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get githubCommitUrl => $composableBuilder(
      column: $table.githubCommitUrl,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastPushedContentHash => $composableBuilder(
      column: $table.lastPushedContentHash,
      builder: (column) => ColumnFilters(column));
}

class $$ActivitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get platform => $composableBuilder(
      column: $table.platform, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get topic => $composableBuilder(
      column: $table.topic, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get problemUrl => $composableBuilder(
      column: $table.problemUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get completionDate => $composableBuilder(
      column: $table.completionDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get timeSpentMinutes => $composableBuilder(
      column: $table.timeSpentMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get externalId => $composableBuilder(
      column: $table.externalId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get problemNumber => $composableBuilder(
      column: $table.problemNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get slug => $composableBuilder(
      column: $table.slug, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get solvedAt => $composableBuilder(
      column: $table.solvedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get firstAcceptedAt => $composableBuilder(
      column: $table.firstAcceptedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get language => $composableBuilder(
      column: $table.language, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get runtimeMs => $composableBuilder(
      column: $table.runtimeMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get runtimePercentile => $composableBuilder(
      column: $table.runtimePercentile,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get memoryBytes => $composableBuilder(
      column: $table.memoryBytes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get memoryPercentile => $composableBuilder(
      column: $table.memoryPercentile,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tags => $composableBuilder(
      column: $table.tags, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get solutionCode => $composableBuilder(
      column: $table.solutionCode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get githubSyncState => $composableBuilder(
      column: $table.githubSyncState,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get githubPath => $composableBuilder(
      column: $table.githubPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get githubCommitSha => $composableBuilder(
      column: $table.githubCommitSha,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get githubCommitUrl => $composableBuilder(
      column: $table.githubCommitUrl,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastPushedContentHash => $composableBuilder(
      column: $table.lastPushedContentHash,
      builder: (column) => ColumnOrderings(column));
}

class $$ActivitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<String> get topic =>
      $composableBuilder(column: $table.topic, builder: (column) => column);

  GeneratedColumn<String> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => column);

  GeneratedColumn<String> get problemUrl => $composableBuilder(
      column: $table.problemUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get completionDate => $composableBuilder(
      column: $table.completionDate, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get timeSpentMinutes => $composableBuilder(
      column: $table.timeSpentMinutes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get externalId => $composableBuilder(
      column: $table.externalId, builder: (column) => column);

  GeneratedColumn<String> get problemNumber => $composableBuilder(
      column: $table.problemNumber, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<DateTime> get solvedAt =>
      $composableBuilder(column: $table.solvedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get firstAcceptedAt => $composableBuilder(
      column: $table.firstAcceptedAt, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<int> get runtimeMs =>
      $composableBuilder(column: $table.runtimeMs, builder: (column) => column);

  GeneratedColumn<double> get runtimePercentile => $composableBuilder(
      column: $table.runtimePercentile, builder: (column) => column);

  GeneratedColumn<int> get memoryBytes => $composableBuilder(
      column: $table.memoryBytes, builder: (column) => column);

  GeneratedColumn<double> get memoryPercentile => $composableBuilder(
      column: $table.memoryPercentile, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get solutionCode => $composableBuilder(
      column: $table.solutionCode, builder: (column) => column);

  GeneratedColumn<String> get githubSyncState => $composableBuilder(
      column: $table.githubSyncState, builder: (column) => column);

  GeneratedColumn<String> get githubPath => $composableBuilder(
      column: $table.githubPath, builder: (column) => column);

  GeneratedColumn<String> get githubCommitSha => $composableBuilder(
      column: $table.githubCommitSha, builder: (column) => column);

  GeneratedColumn<String> get githubCommitUrl => $composableBuilder(
      column: $table.githubCommitUrl, builder: (column) => column);

  GeneratedColumn<String> get lastPushedContentHash => $composableBuilder(
      column: $table.lastPushedContentHash, builder: (column) => column);
}

class $$ActivitiesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ActivitiesTable,
    ActivityEntry,
    $$ActivitiesTableFilterComposer,
    $$ActivitiesTableOrderingComposer,
    $$ActivitiesTableAnnotationComposer,
    $$ActivitiesTableCreateCompanionBuilder,
    $$ActivitiesTableUpdateCompanionBuilder,
    (
      ActivityEntry,
      BaseReferences<_$AppDatabase, $ActivitiesTable, ActivityEntry>
    ),
    ActivityEntry,
    PrefetchHooks Function()> {
  $$ActivitiesTableTableManager(_$AppDatabase db, $ActivitiesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> platform = const Value.absent(),
            Value<String> topic = const Value.absent(),
            Value<String> difficulty = const Value.absent(),
            Value<String?> problemUrl = const Value.absent(),
            Value<DateTime> completionDate = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<int?> timeSpentMinutes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<String?> externalId = const Value.absent(),
            Value<String?> problemNumber = const Value.absent(),
            Value<String?> slug = const Value.absent(),
            Value<DateTime?> solvedAt = const Value.absent(),
            Value<DateTime?> firstAcceptedAt = const Value.absent(),
            Value<String?> language = const Value.absent(),
            Value<int?> runtimeMs = const Value.absent(),
            Value<double?> runtimePercentile = const Value.absent(),
            Value<int?> memoryBytes = const Value.absent(),
            Value<double?> memoryPercentile = const Value.absent(),
            Value<String?> tags = const Value.absent(),
            Value<String?> solutionCode = const Value.absent(),
            Value<String> githubSyncState = const Value.absent(),
            Value<String?> githubPath = const Value.absent(),
            Value<String?> githubCommitSha = const Value.absent(),
            Value<String?> githubCommitUrl = const Value.absent(),
            Value<String?> lastPushedContentHash = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ActivitiesCompanion(
            id: id,
            title: title,
            platform: platform,
            topic: topic,
            difficulty: difficulty,
            problemUrl: problemUrl,
            completionDate: completionDate,
            notes: notes,
            timeSpentMinutes: timeSpentMinutes,
            createdAt: createdAt,
            source: source,
            externalId: externalId,
            problemNumber: problemNumber,
            slug: slug,
            solvedAt: solvedAt,
            firstAcceptedAt: firstAcceptedAt,
            language: language,
            runtimeMs: runtimeMs,
            runtimePercentile: runtimePercentile,
            memoryBytes: memoryBytes,
            memoryPercentile: memoryPercentile,
            tags: tags,
            solutionCode: solutionCode,
            githubSyncState: githubSyncState,
            githubPath: githubPath,
            githubCommitSha: githubCommitSha,
            githubCommitUrl: githubCommitUrl,
            lastPushedContentHash: lastPushedContentHash,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String title,
            required String platform,
            required String topic,
            required String difficulty,
            Value<String?> problemUrl = const Value.absent(),
            required DateTime completionDate,
            Value<String?> notes = const Value.absent(),
            Value<int?> timeSpentMinutes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<String?> externalId = const Value.absent(),
            Value<String?> problemNumber = const Value.absent(),
            Value<String?> slug = const Value.absent(),
            Value<DateTime?> solvedAt = const Value.absent(),
            Value<DateTime?> firstAcceptedAt = const Value.absent(),
            Value<String?> language = const Value.absent(),
            Value<int?> runtimeMs = const Value.absent(),
            Value<double?> runtimePercentile = const Value.absent(),
            Value<int?> memoryBytes = const Value.absent(),
            Value<double?> memoryPercentile = const Value.absent(),
            Value<String?> tags = const Value.absent(),
            Value<String?> solutionCode = const Value.absent(),
            Value<String> githubSyncState = const Value.absent(),
            Value<String?> githubPath = const Value.absent(),
            Value<String?> githubCommitSha = const Value.absent(),
            Value<String?> githubCommitUrl = const Value.absent(),
            Value<String?> lastPushedContentHash = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ActivitiesCompanion.insert(
            id: id,
            title: title,
            platform: platform,
            topic: topic,
            difficulty: difficulty,
            problemUrl: problemUrl,
            completionDate: completionDate,
            notes: notes,
            timeSpentMinutes: timeSpentMinutes,
            createdAt: createdAt,
            source: source,
            externalId: externalId,
            problemNumber: problemNumber,
            slug: slug,
            solvedAt: solvedAt,
            firstAcceptedAt: firstAcceptedAt,
            language: language,
            runtimeMs: runtimeMs,
            runtimePercentile: runtimePercentile,
            memoryBytes: memoryBytes,
            memoryPercentile: memoryPercentile,
            tags: tags,
            solutionCode: solutionCode,
            githubSyncState: githubSyncState,
            githubPath: githubPath,
            githubCommitSha: githubCommitSha,
            githubCommitUrl: githubCommitUrl,
            lastPushedContentHash: lastPushedContentHash,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ActivitiesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ActivitiesTable,
    ActivityEntry,
    $$ActivitiesTableFilterComposer,
    $$ActivitiesTableOrderingComposer,
    $$ActivitiesTableAnnotationComposer,
    $$ActivitiesTableCreateCompanionBuilder,
    $$ActivitiesTableUpdateCompanionBuilder,
    (
      ActivityEntry,
      BaseReferences<_$AppDatabase, $ActivitiesTable, ActivityEntry>
    ),
    ActivityEntry,
    PrefetchHooks Function()>;
typedef $$ReminderSettingsTableCreateCompanionBuilder
    = ReminderSettingsCompanion Function({
  Value<int> id,
  Value<bool> isEnabled,
  Value<int> hour,
  Value<int> minute,
  Value<String> repeatDays,
  Value<String> customMessage,
});
typedef $$ReminderSettingsTableUpdateCompanionBuilder
    = ReminderSettingsCompanion Function({
  Value<int> id,
  Value<bool> isEnabled,
  Value<int> hour,
  Value<int> minute,
  Value<String> repeatDays,
  Value<String> customMessage,
});

class $$ReminderSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $ReminderSettingsTable> {
  $$ReminderSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isEnabled => $composableBuilder(
      column: $table.isEnabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get hour => $composableBuilder(
      column: $table.hour, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get minute => $composableBuilder(
      column: $table.minute, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get repeatDays => $composableBuilder(
      column: $table.repeatDays, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customMessage => $composableBuilder(
      column: $table.customMessage, builder: (column) => ColumnFilters(column));
}

class $$ReminderSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReminderSettingsTable> {
  $$ReminderSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
      column: $table.isEnabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get hour => $composableBuilder(
      column: $table.hour, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get minute => $composableBuilder(
      column: $table.minute, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get repeatDays => $composableBuilder(
      column: $table.repeatDays, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customMessage => $composableBuilder(
      column: $table.customMessage,
      builder: (column) => ColumnOrderings(column));
}

class $$ReminderSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReminderSettingsTable> {
  $$ReminderSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<int> get hour =>
      $composableBuilder(column: $table.hour, builder: (column) => column);

  GeneratedColumn<int> get minute =>
      $composableBuilder(column: $table.minute, builder: (column) => column);

  GeneratedColumn<String> get repeatDays => $composableBuilder(
      column: $table.repeatDays, builder: (column) => column);

  GeneratedColumn<String> get customMessage => $composableBuilder(
      column: $table.customMessage, builder: (column) => column);
}

class $$ReminderSettingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ReminderSettingsTable,
    ReminderSettingsEntry,
    $$ReminderSettingsTableFilterComposer,
    $$ReminderSettingsTableOrderingComposer,
    $$ReminderSettingsTableAnnotationComposer,
    $$ReminderSettingsTableCreateCompanionBuilder,
    $$ReminderSettingsTableUpdateCompanionBuilder,
    (
      ReminderSettingsEntry,
      BaseReferences<_$AppDatabase, $ReminderSettingsTable,
          ReminderSettingsEntry>
    ),
    ReminderSettingsEntry,
    PrefetchHooks Function()> {
  $$ReminderSettingsTableTableManager(
      _$AppDatabase db, $ReminderSettingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReminderSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReminderSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReminderSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<bool> isEnabled = const Value.absent(),
            Value<int> hour = const Value.absent(),
            Value<int> minute = const Value.absent(),
            Value<String> repeatDays = const Value.absent(),
            Value<String> customMessage = const Value.absent(),
          }) =>
              ReminderSettingsCompanion(
            id: id,
            isEnabled: isEnabled,
            hour: hour,
            minute: minute,
            repeatDays: repeatDays,
            customMessage: customMessage,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<bool> isEnabled = const Value.absent(),
            Value<int> hour = const Value.absent(),
            Value<int> minute = const Value.absent(),
            Value<String> repeatDays = const Value.absent(),
            Value<String> customMessage = const Value.absent(),
          }) =>
              ReminderSettingsCompanion.insert(
            id: id,
            isEnabled: isEnabled,
            hour: hour,
            minute: minute,
            repeatDays: repeatDays,
            customMessage: customMessage,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ReminderSettingsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ReminderSettingsTable,
    ReminderSettingsEntry,
    $$ReminderSettingsTableFilterComposer,
    $$ReminderSettingsTableOrderingComposer,
    $$ReminderSettingsTableAnnotationComposer,
    $$ReminderSettingsTableCreateCompanionBuilder,
    $$ReminderSettingsTableUpdateCompanionBuilder,
    (
      ReminderSettingsEntry,
      BaseReferences<_$AppDatabase, $ReminderSettingsTable,
          ReminderSettingsEntry>
    ),
    ReminderSettingsEntry,
    PrefetchHooks Function()>;
typedef $$ConnectedAccountsTableCreateCompanionBuilder
    = ConnectedAccountsCompanion Function({
  required String id,
  required String platform,
  required String username,
  Value<String> mode,
  Value<String> status,
  Value<DateTime?> lastSyncAt,
  Value<String?> lastSyncedSubmissionId,
  Value<int> lastSyncAddedCount,
  Value<String?> lastErrorCode,
  Value<String?> lastErrorMessage,
  Value<int> importedCount,
  Value<int?> platformTotalSolved,
  Value<int?> platformEasyCount,
  Value<int?> platformMediumCount,
  Value<int?> platformHardCount,
  Value<int?> platformStreak,
  Value<int?> platformActiveDays,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$ConnectedAccountsTableUpdateCompanionBuilder
    = ConnectedAccountsCompanion Function({
  Value<String> id,
  Value<String> platform,
  Value<String> username,
  Value<String> mode,
  Value<String> status,
  Value<DateTime?> lastSyncAt,
  Value<String?> lastSyncedSubmissionId,
  Value<int> lastSyncAddedCount,
  Value<String?> lastErrorCode,
  Value<String?> lastErrorMessage,
  Value<int> importedCount,
  Value<int?> platformTotalSolved,
  Value<int?> platformEasyCount,
  Value<int?> platformMediumCount,
  Value<int?> platformHardCount,
  Value<int?> platformStreak,
  Value<int?> platformActiveDays,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$ConnectedAccountsTableFilterComposer
    extends Composer<_$AppDatabase, $ConnectedAccountsTable> {
  $$ConnectedAccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get platform => $composableBuilder(
      column: $table.platform, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get username => $composableBuilder(
      column: $table.username, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mode => $composableBuilder(
      column: $table.mode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastSyncAt => $composableBuilder(
      column: $table.lastSyncAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastSyncedSubmissionId => $composableBuilder(
      column: $table.lastSyncedSubmissionId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastSyncAddedCount => $composableBuilder(
      column: $table.lastSyncAddedCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastErrorCode => $composableBuilder(
      column: $table.lastErrorCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastErrorMessage => $composableBuilder(
      column: $table.lastErrorMessage,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get importedCount => $composableBuilder(
      column: $table.importedCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get platformTotalSolved => $composableBuilder(
      column: $table.platformTotalSolved,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get platformEasyCount => $composableBuilder(
      column: $table.platformEasyCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get platformMediumCount => $composableBuilder(
      column: $table.platformMediumCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get platformHardCount => $composableBuilder(
      column: $table.platformHardCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get platformStreak => $composableBuilder(
      column: $table.platformStreak,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get platformActiveDays => $composableBuilder(
      column: $table.platformActiveDays,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$ConnectedAccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConnectedAccountsTable> {
  $$ConnectedAccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get platform => $composableBuilder(
      column: $table.platform, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get username => $composableBuilder(
      column: $table.username, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mode => $composableBuilder(
      column: $table.mode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastSyncAt => $composableBuilder(
      column: $table.lastSyncAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastSyncedSubmissionId => $composableBuilder(
      column: $table.lastSyncedSubmissionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastSyncAddedCount => $composableBuilder(
      column: $table.lastSyncAddedCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastErrorCode => $composableBuilder(
      column: $table.lastErrorCode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastErrorMessage => $composableBuilder(
      column: $table.lastErrorMessage,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get importedCount => $composableBuilder(
      column: $table.importedCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get platformTotalSolved => $composableBuilder(
      column: $table.platformTotalSolved,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get platformEasyCount => $composableBuilder(
      column: $table.platformEasyCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get platformMediumCount => $composableBuilder(
      column: $table.platformMediumCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get platformHardCount => $composableBuilder(
      column: $table.platformHardCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get platformStreak => $composableBuilder(
      column: $table.platformStreak,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get platformActiveDays => $composableBuilder(
      column: $table.platformActiveDays,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$ConnectedAccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConnectedAccountsTable> {
  $$ConnectedAccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncAt => $composableBuilder(
      column: $table.lastSyncAt, builder: (column) => column);

  GeneratedColumn<String> get lastSyncedSubmissionId => $composableBuilder(
      column: $table.lastSyncedSubmissionId, builder: (column) => column);

  GeneratedColumn<int> get lastSyncAddedCount => $composableBuilder(
      column: $table.lastSyncAddedCount, builder: (column) => column);

  GeneratedColumn<String> get lastErrorCode => $composableBuilder(
      column: $table.lastErrorCode, builder: (column) => column);

  GeneratedColumn<String> get lastErrorMessage => $composableBuilder(
      column: $table.lastErrorMessage, builder: (column) => column);

  GeneratedColumn<int> get importedCount => $composableBuilder(
      column: $table.importedCount, builder: (column) => column);

  GeneratedColumn<int> get platformTotalSolved => $composableBuilder(
      column: $table.platformTotalSolved, builder: (column) => column);

  GeneratedColumn<int> get platformEasyCount => $composableBuilder(
      column: $table.platformEasyCount, builder: (column) => column);

  GeneratedColumn<int> get platformMediumCount => $composableBuilder(
      column: $table.platformMediumCount, builder: (column) => column);

  GeneratedColumn<int> get platformHardCount => $composableBuilder(
      column: $table.platformHardCount, builder: (column) => column);

  GeneratedColumn<int> get platformStreak => $composableBuilder(
      column: $table.platformStreak, builder: (column) => column);

  GeneratedColumn<int> get platformActiveDays => $composableBuilder(
      column: $table.platformActiveDays, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ConnectedAccountsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ConnectedAccountsTable,
    ConnectedAccountEntry,
    $$ConnectedAccountsTableFilterComposer,
    $$ConnectedAccountsTableOrderingComposer,
    $$ConnectedAccountsTableAnnotationComposer,
    $$ConnectedAccountsTableCreateCompanionBuilder,
    $$ConnectedAccountsTableUpdateCompanionBuilder,
    (
      ConnectedAccountEntry,
      BaseReferences<_$AppDatabase, $ConnectedAccountsTable,
          ConnectedAccountEntry>
    ),
    ConnectedAccountEntry,
    PrefetchHooks Function()> {
  $$ConnectedAccountsTableTableManager(
      _$AppDatabase db, $ConnectedAccountsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConnectedAccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConnectedAccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConnectedAccountsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> platform = const Value.absent(),
            Value<String> username = const Value.absent(),
            Value<String> mode = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime?> lastSyncAt = const Value.absent(),
            Value<String?> lastSyncedSubmissionId = const Value.absent(),
            Value<int> lastSyncAddedCount = const Value.absent(),
            Value<String?> lastErrorCode = const Value.absent(),
            Value<String?> lastErrorMessage = const Value.absent(),
            Value<int> importedCount = const Value.absent(),
            Value<int?> platformTotalSolved = const Value.absent(),
            Value<int?> platformEasyCount = const Value.absent(),
            Value<int?> platformMediumCount = const Value.absent(),
            Value<int?> platformHardCount = const Value.absent(),
            Value<int?> platformStreak = const Value.absent(),
            Value<int?> platformActiveDays = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ConnectedAccountsCompanion(
            id: id,
            platform: platform,
            username: username,
            mode: mode,
            status: status,
            lastSyncAt: lastSyncAt,
            lastSyncedSubmissionId: lastSyncedSubmissionId,
            lastSyncAddedCount: lastSyncAddedCount,
            lastErrorCode: lastErrorCode,
            lastErrorMessage: lastErrorMessage,
            importedCount: importedCount,
            platformTotalSolved: platformTotalSolved,
            platformEasyCount: platformEasyCount,
            platformMediumCount: platformMediumCount,
            platformHardCount: platformHardCount,
            platformStreak: platformStreak,
            platformActiveDays: platformActiveDays,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String platform,
            required String username,
            Value<String> mode = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime?> lastSyncAt = const Value.absent(),
            Value<String?> lastSyncedSubmissionId = const Value.absent(),
            Value<int> lastSyncAddedCount = const Value.absent(),
            Value<String?> lastErrorCode = const Value.absent(),
            Value<String?> lastErrorMessage = const Value.absent(),
            Value<int> importedCount = const Value.absent(),
            Value<int?> platformTotalSolved = const Value.absent(),
            Value<int?> platformEasyCount = const Value.absent(),
            Value<int?> platformMediumCount = const Value.absent(),
            Value<int?> platformHardCount = const Value.absent(),
            Value<int?> platformStreak = const Value.absent(),
            Value<int?> platformActiveDays = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ConnectedAccountsCompanion.insert(
            id: id,
            platform: platform,
            username: username,
            mode: mode,
            status: status,
            lastSyncAt: lastSyncAt,
            lastSyncedSubmissionId: lastSyncedSubmissionId,
            lastSyncAddedCount: lastSyncAddedCount,
            lastErrorCode: lastErrorCode,
            lastErrorMessage: lastErrorMessage,
            importedCount: importedCount,
            platformTotalSolved: platformTotalSolved,
            platformEasyCount: platformEasyCount,
            platformMediumCount: platformMediumCount,
            platformHardCount: platformHardCount,
            platformStreak: platformStreak,
            platformActiveDays: platformActiveDays,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ConnectedAccountsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ConnectedAccountsTable,
    ConnectedAccountEntry,
    $$ConnectedAccountsTableFilterComposer,
    $$ConnectedAccountsTableOrderingComposer,
    $$ConnectedAccountsTableAnnotationComposer,
    $$ConnectedAccountsTableCreateCompanionBuilder,
    $$ConnectedAccountsTableUpdateCompanionBuilder,
    (
      ConnectedAccountEntry,
      BaseReferences<_$AppDatabase, $ConnectedAccountsTable,
          ConnectedAccountEntry>
    ),
    ConnectedAccountEntry,
    PrefetchHooks Function()>;
typedef $$ScratchpadNotesTableCreateCompanionBuilder = ScratchpadNotesCompanion
    Function({
  required String problemId,
  required String platform,
  required String slug,
  Value<String> notes,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$ScratchpadNotesTableUpdateCompanionBuilder = ScratchpadNotesCompanion
    Function({
  Value<String> problemId,
  Value<String> platform,
  Value<String> slug,
  Value<String> notes,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$ScratchpadNotesTableFilterComposer
    extends Composer<_$AppDatabase, $ScratchpadNotesTable> {
  $$ScratchpadNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get problemId => $composableBuilder(
      column: $table.problemId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get platform => $composableBuilder(
      column: $table.platform, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get slug => $composableBuilder(
      column: $table.slug, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$ScratchpadNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $ScratchpadNotesTable> {
  $$ScratchpadNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get problemId => $composableBuilder(
      column: $table.problemId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get platform => $composableBuilder(
      column: $table.platform, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get slug => $composableBuilder(
      column: $table.slug, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$ScratchpadNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScratchpadNotesTable> {
  $$ScratchpadNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get problemId =>
      $composableBuilder(column: $table.problemId, builder: (column) => column);

  GeneratedColumn<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ScratchpadNotesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ScratchpadNotesTable,
    ScratchpadNoteEntry,
    $$ScratchpadNotesTableFilterComposer,
    $$ScratchpadNotesTableOrderingComposer,
    $$ScratchpadNotesTableAnnotationComposer,
    $$ScratchpadNotesTableCreateCompanionBuilder,
    $$ScratchpadNotesTableUpdateCompanionBuilder,
    (
      ScratchpadNoteEntry,
      BaseReferences<_$AppDatabase, $ScratchpadNotesTable, ScratchpadNoteEntry>
    ),
    ScratchpadNoteEntry,
    PrefetchHooks Function()> {
  $$ScratchpadNotesTableTableManager(
      _$AppDatabase db, $ScratchpadNotesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScratchpadNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScratchpadNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScratchpadNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> problemId = const Value.absent(),
            Value<String> platform = const Value.absent(),
            Value<String> slug = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ScratchpadNotesCompanion(
            problemId: problemId,
            platform: platform,
            slug: slug,
            notes: notes,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String problemId,
            required String platform,
            required String slug,
            Value<String> notes = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ScratchpadNotesCompanion.insert(
            problemId: problemId,
            platform: platform,
            slug: slug,
            notes: notes,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ScratchpadNotesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ScratchpadNotesTable,
    ScratchpadNoteEntry,
    $$ScratchpadNotesTableFilterComposer,
    $$ScratchpadNotesTableOrderingComposer,
    $$ScratchpadNotesTableAnnotationComposer,
    $$ScratchpadNotesTableCreateCompanionBuilder,
    $$ScratchpadNotesTableUpdateCompanionBuilder,
    (
      ScratchpadNoteEntry,
      BaseReferences<_$AppDatabase, $ScratchpadNotesTable, ScratchpadNoteEntry>
    ),
    ScratchpadNoteEntry,
    PrefetchHooks Function()>;
typedef $$SketchesTableCreateCompanionBuilder = SketchesCompanion Function({
  required String id,
  required String problemSlug,
  required String name,
  Value<int> sortOrder,
  Value<String> strokeDataJson,
  Value<String> svgData,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$SketchesTableUpdateCompanionBuilder = SketchesCompanion Function({
  Value<String> id,
  Value<String> problemSlug,
  Value<String> name,
  Value<int> sortOrder,
  Value<String> strokeDataJson,
  Value<String> svgData,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$SketchesTableFilterComposer
    extends Composer<_$AppDatabase, $SketchesTable> {
  $$SketchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get problemSlug => $composableBuilder(
      column: $table.problemSlug, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get strokeDataJson => $composableBuilder(
      column: $table.strokeDataJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get svgData => $composableBuilder(
      column: $table.svgData, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$SketchesTableOrderingComposer
    extends Composer<_$AppDatabase, $SketchesTable> {
  $$SketchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get problemSlug => $composableBuilder(
      column: $table.problemSlug, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get strokeDataJson => $composableBuilder(
      column: $table.strokeDataJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get svgData => $composableBuilder(
      column: $table.svgData, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$SketchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SketchesTable> {
  $$SketchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get problemSlug => $composableBuilder(
      column: $table.problemSlug, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get strokeDataJson => $composableBuilder(
      column: $table.strokeDataJson, builder: (column) => column);

  GeneratedColumn<String> get svgData =>
      $composableBuilder(column: $table.svgData, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SketchesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SketchesTable,
    SketchEntry,
    $$SketchesTableFilterComposer,
    $$SketchesTableOrderingComposer,
    $$SketchesTableAnnotationComposer,
    $$SketchesTableCreateCompanionBuilder,
    $$SketchesTableUpdateCompanionBuilder,
    (SketchEntry, BaseReferences<_$AppDatabase, $SketchesTable, SketchEntry>),
    SketchEntry,
    PrefetchHooks Function()> {
  $$SketchesTableTableManager(_$AppDatabase db, $SketchesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SketchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SketchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SketchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> problemSlug = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<String> strokeDataJson = const Value.absent(),
            Value<String> svgData = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SketchesCompanion(
            id: id,
            problemSlug: problemSlug,
            name: name,
            sortOrder: sortOrder,
            strokeDataJson: strokeDataJson,
            svgData: svgData,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String problemSlug,
            required String name,
            Value<int> sortOrder = const Value.absent(),
            Value<String> strokeDataJson = const Value.absent(),
            Value<String> svgData = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SketchesCompanion.insert(
            id: id,
            problemSlug: problemSlug,
            name: name,
            sortOrder: sortOrder,
            strokeDataJson: strokeDataJson,
            svgData: svgData,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SketchesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SketchesTable,
    SketchEntry,
    $$SketchesTableFilterComposer,
    $$SketchesTableOrderingComposer,
    $$SketchesTableAnnotationComposer,
    $$SketchesTableCreateCompanionBuilder,
    $$SketchesTableUpdateCompanionBuilder,
    (SketchEntry, BaseReferences<_$AppDatabase, $SketchesTable, SketchEntry>),
    SketchEntry,
    PrefetchHooks Function()>;
typedef $$TopicNotesTableCreateCompanionBuilder = TopicNotesCompanion Function({
  required String topic,
  Value<String> contentMarkdown,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$TopicNotesTableUpdateCompanionBuilder = TopicNotesCompanion Function({
  Value<String> topic,
  Value<String> contentMarkdown,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$TopicNotesTableFilterComposer
    extends Composer<_$AppDatabase, $TopicNotesTable> {
  $$TopicNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get topic => $composableBuilder(
      column: $table.topic, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contentMarkdown => $composableBuilder(
      column: $table.contentMarkdown,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$TopicNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $TopicNotesTable> {
  $$TopicNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get topic => $composableBuilder(
      column: $table.topic, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contentMarkdown => $composableBuilder(
      column: $table.contentMarkdown,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$TopicNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TopicNotesTable> {
  $$TopicNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get topic =>
      $composableBuilder(column: $table.topic, builder: (column) => column);

  GeneratedColumn<String> get contentMarkdown => $composableBuilder(
      column: $table.contentMarkdown, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$TopicNotesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TopicNotesTable,
    TopicNoteEntry,
    $$TopicNotesTableFilterComposer,
    $$TopicNotesTableOrderingComposer,
    $$TopicNotesTableAnnotationComposer,
    $$TopicNotesTableCreateCompanionBuilder,
    $$TopicNotesTableUpdateCompanionBuilder,
    (
      TopicNoteEntry,
      BaseReferences<_$AppDatabase, $TopicNotesTable, TopicNoteEntry>
    ),
    TopicNoteEntry,
    PrefetchHooks Function()> {
  $$TopicNotesTableTableManager(_$AppDatabase db, $TopicNotesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TopicNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TopicNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TopicNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> topic = const Value.absent(),
            Value<String> contentMarkdown = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TopicNotesCompanion(
            topic: topic,
            contentMarkdown: contentMarkdown,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String topic,
            Value<String> contentMarkdown = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TopicNotesCompanion.insert(
            topic: topic,
            contentMarkdown: contentMarkdown,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TopicNotesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TopicNotesTable,
    TopicNoteEntry,
    $$TopicNotesTableFilterComposer,
    $$TopicNotesTableOrderingComposer,
    $$TopicNotesTableAnnotationComposer,
    $$TopicNotesTableCreateCompanionBuilder,
    $$TopicNotesTableUpdateCompanionBuilder,
    (
      TopicNoteEntry,
      BaseReferences<_$AppDatabase, $TopicNotesTable, TopicNoteEntry>
    ),
    TopicNoteEntry,
    PrefetchHooks Function()>;
typedef $$UserTemplatesTableCreateCompanionBuilder = UserTemplatesCompanion
    Function({
  required String id,
  required String topic,
  required String language,
  required String templateName,
  Value<String> code,
  Value<bool> isDefault,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$UserTemplatesTableUpdateCompanionBuilder = UserTemplatesCompanion
    Function({
  Value<String> id,
  Value<String> topic,
  Value<String> language,
  Value<String> templateName,
  Value<String> code,
  Value<bool> isDefault,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$UserTemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $UserTemplatesTable> {
  $$UserTemplatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get topic => $composableBuilder(
      column: $table.topic, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get language => $composableBuilder(
      column: $table.language, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get templateName => $composableBuilder(
      column: $table.templateName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDefault => $composableBuilder(
      column: $table.isDefault, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$UserTemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserTemplatesTable> {
  $$UserTemplatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get topic => $composableBuilder(
      column: $table.topic, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get language => $composableBuilder(
      column: $table.language, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get templateName => $composableBuilder(
      column: $table.templateName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDefault => $composableBuilder(
      column: $table.isDefault, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$UserTemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserTemplatesTable> {
  $$UserTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get topic =>
      $composableBuilder(column: $table.topic, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get templateName => $composableBuilder(
      column: $table.templateName, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserTemplatesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UserTemplatesTable,
    UserTemplateEntry,
    $$UserTemplatesTableFilterComposer,
    $$UserTemplatesTableOrderingComposer,
    $$UserTemplatesTableAnnotationComposer,
    $$UserTemplatesTableCreateCompanionBuilder,
    $$UserTemplatesTableUpdateCompanionBuilder,
    (
      UserTemplateEntry,
      BaseReferences<_$AppDatabase, $UserTemplatesTable, UserTemplateEntry>
    ),
    UserTemplateEntry,
    PrefetchHooks Function()> {
  $$UserTemplatesTableTableManager(_$AppDatabase db, $UserTemplatesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserTemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> topic = const Value.absent(),
            Value<String> language = const Value.absent(),
            Value<String> templateName = const Value.absent(),
            Value<String> code = const Value.absent(),
            Value<bool> isDefault = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserTemplatesCompanion(
            id: id,
            topic: topic,
            language: language,
            templateName: templateName,
            code: code,
            isDefault: isDefault,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String topic,
            required String language,
            required String templateName,
            Value<String> code = const Value.absent(),
            Value<bool> isDefault = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserTemplatesCompanion.insert(
            id: id,
            topic: topic,
            language: language,
            templateName: templateName,
            code: code,
            isDefault: isDefault,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UserTemplatesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UserTemplatesTable,
    UserTemplateEntry,
    $$UserTemplatesTableFilterComposer,
    $$UserTemplatesTableOrderingComposer,
    $$UserTemplatesTableAnnotationComposer,
    $$UserTemplatesTableCreateCompanionBuilder,
    $$UserTemplatesTableUpdateCompanionBuilder,
    (
      UserTemplateEntry,
      BaseReferences<_$AppDatabase, $UserTemplatesTable, UserTemplateEntry>
    ),
    UserTemplateEntry,
    PrefetchHooks Function()>;
typedef $$RepoSettingsTableCreateCompanionBuilder = RepoSettingsCompanion
    Function({
  Value<String> id,
  Value<String> repoOwner,
  Value<String> repoName,
  Value<String> defaultBranch,
  Value<String> syncFolder,
  Value<bool> useDifficultyFolders,
  Value<bool> useLanguageFolders,
  Value<bool> useTimestampFilenames,
  Value<String> commitMessageTemplate,
  Value<String> repeatSolvePolicy,
  Value<bool> syncReadme,
  Value<bool> syncNotesAndSketches,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$RepoSettingsTableUpdateCompanionBuilder = RepoSettingsCompanion
    Function({
  Value<String> id,
  Value<String> repoOwner,
  Value<String> repoName,
  Value<String> defaultBranch,
  Value<String> syncFolder,
  Value<bool> useDifficultyFolders,
  Value<bool> useLanguageFolders,
  Value<bool> useTimestampFilenames,
  Value<String> commitMessageTemplate,
  Value<String> repeatSolvePolicy,
  Value<bool> syncReadme,
  Value<bool> syncNotesAndSketches,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$RepoSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $RepoSettingsTable> {
  $$RepoSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get repoOwner => $composableBuilder(
      column: $table.repoOwner, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get repoName => $composableBuilder(
      column: $table.repoName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get defaultBranch => $composableBuilder(
      column: $table.defaultBranch, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncFolder => $composableBuilder(
      column: $table.syncFolder, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get useDifficultyFolders => $composableBuilder(
      column: $table.useDifficultyFolders,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get useLanguageFolders => $composableBuilder(
      column: $table.useLanguageFolders,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get useTimestampFilenames => $composableBuilder(
      column: $table.useTimestampFilenames,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get commitMessageTemplate => $composableBuilder(
      column: $table.commitMessageTemplate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get repeatSolvePolicy => $composableBuilder(
      column: $table.repeatSolvePolicy,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get syncReadme => $composableBuilder(
      column: $table.syncReadme, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get syncNotesAndSketches => $composableBuilder(
      column: $table.syncNotesAndSketches,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$RepoSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $RepoSettingsTable> {
  $$RepoSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get repoOwner => $composableBuilder(
      column: $table.repoOwner, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get repoName => $composableBuilder(
      column: $table.repoName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get defaultBranch => $composableBuilder(
      column: $table.defaultBranch,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncFolder => $composableBuilder(
      column: $table.syncFolder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get useDifficultyFolders => $composableBuilder(
      column: $table.useDifficultyFolders,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get useLanguageFolders => $composableBuilder(
      column: $table.useLanguageFolders,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get useTimestampFilenames => $composableBuilder(
      column: $table.useTimestampFilenames,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get commitMessageTemplate => $composableBuilder(
      column: $table.commitMessageTemplate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get repeatSolvePolicy => $composableBuilder(
      column: $table.repeatSolvePolicy,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get syncReadme => $composableBuilder(
      column: $table.syncReadme, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get syncNotesAndSketches => $composableBuilder(
      column: $table.syncNotesAndSketches,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$RepoSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RepoSettingsTable> {
  $$RepoSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get repoOwner =>
      $composableBuilder(column: $table.repoOwner, builder: (column) => column);

  GeneratedColumn<String> get repoName =>
      $composableBuilder(column: $table.repoName, builder: (column) => column);

  GeneratedColumn<String> get defaultBranch => $composableBuilder(
      column: $table.defaultBranch, builder: (column) => column);

  GeneratedColumn<String> get syncFolder => $composableBuilder(
      column: $table.syncFolder, builder: (column) => column);

  GeneratedColumn<bool> get useDifficultyFolders => $composableBuilder(
      column: $table.useDifficultyFolders, builder: (column) => column);

  GeneratedColumn<bool> get useLanguageFolders => $composableBuilder(
      column: $table.useLanguageFolders, builder: (column) => column);

  GeneratedColumn<bool> get useTimestampFilenames => $composableBuilder(
      column: $table.useTimestampFilenames, builder: (column) => column);

  GeneratedColumn<String> get commitMessageTemplate => $composableBuilder(
      column: $table.commitMessageTemplate, builder: (column) => column);

  GeneratedColumn<String> get repeatSolvePolicy => $composableBuilder(
      column: $table.repeatSolvePolicy, builder: (column) => column);

  GeneratedColumn<bool> get syncReadme => $composableBuilder(
      column: $table.syncReadme, builder: (column) => column);

  GeneratedColumn<bool> get syncNotesAndSketches => $composableBuilder(
      column: $table.syncNotesAndSketches, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RepoSettingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RepoSettingsTable,
    RepoSettingsEntry,
    $$RepoSettingsTableFilterComposer,
    $$RepoSettingsTableOrderingComposer,
    $$RepoSettingsTableAnnotationComposer,
    $$RepoSettingsTableCreateCompanionBuilder,
    $$RepoSettingsTableUpdateCompanionBuilder,
    (
      RepoSettingsEntry,
      BaseReferences<_$AppDatabase, $RepoSettingsTable, RepoSettingsEntry>
    ),
    RepoSettingsEntry,
    PrefetchHooks Function()> {
  $$RepoSettingsTableTableManager(_$AppDatabase db, $RepoSettingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RepoSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RepoSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RepoSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> repoOwner = const Value.absent(),
            Value<String> repoName = const Value.absent(),
            Value<String> defaultBranch = const Value.absent(),
            Value<String> syncFolder = const Value.absent(),
            Value<bool> useDifficultyFolders = const Value.absent(),
            Value<bool> useLanguageFolders = const Value.absent(),
            Value<bool> useTimestampFilenames = const Value.absent(),
            Value<String> commitMessageTemplate = const Value.absent(),
            Value<String> repeatSolvePolicy = const Value.absent(),
            Value<bool> syncReadme = const Value.absent(),
            Value<bool> syncNotesAndSketches = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RepoSettingsCompanion(
            id: id,
            repoOwner: repoOwner,
            repoName: repoName,
            defaultBranch: defaultBranch,
            syncFolder: syncFolder,
            useDifficultyFolders: useDifficultyFolders,
            useLanguageFolders: useLanguageFolders,
            useTimestampFilenames: useTimestampFilenames,
            commitMessageTemplate: commitMessageTemplate,
            repeatSolvePolicy: repeatSolvePolicy,
            syncReadme: syncReadme,
            syncNotesAndSketches: syncNotesAndSketches,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> repoOwner = const Value.absent(),
            Value<String> repoName = const Value.absent(),
            Value<String> defaultBranch = const Value.absent(),
            Value<String> syncFolder = const Value.absent(),
            Value<bool> useDifficultyFolders = const Value.absent(),
            Value<bool> useLanguageFolders = const Value.absent(),
            Value<bool> useTimestampFilenames = const Value.absent(),
            Value<String> commitMessageTemplate = const Value.absent(),
            Value<String> repeatSolvePolicy = const Value.absent(),
            Value<bool> syncReadme = const Value.absent(),
            Value<bool> syncNotesAndSketches = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RepoSettingsCompanion.insert(
            id: id,
            repoOwner: repoOwner,
            repoName: repoName,
            defaultBranch: defaultBranch,
            syncFolder: syncFolder,
            useDifficultyFolders: useDifficultyFolders,
            useLanguageFolders: useLanguageFolders,
            useTimestampFilenames: useTimestampFilenames,
            commitMessageTemplate: commitMessageTemplate,
            repeatSolvePolicy: repeatSolvePolicy,
            syncReadme: syncReadme,
            syncNotesAndSketches: syncNotesAndSketches,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$RepoSettingsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RepoSettingsTable,
    RepoSettingsEntry,
    $$RepoSettingsTableFilterComposer,
    $$RepoSettingsTableOrderingComposer,
    $$RepoSettingsTableAnnotationComposer,
    $$RepoSettingsTableCreateCompanionBuilder,
    $$RepoSettingsTableUpdateCompanionBuilder,
    (
      RepoSettingsEntry,
      BaseReferences<_$AppDatabase, $RepoSettingsTable, RepoSettingsEntry>
    ),
    RepoSettingsEntry,
    PrefetchHooks Function()>;
typedef $$StoneStatesTableCreateCompanionBuilder = StoneStatesCompanion
    Function({
  required String stoneId,
  Value<int?> unlockedAt,
  Value<int> stageSeen,
  Value<int> unlockAnimationPlayed,
  Value<int> rowid,
});
typedef $$StoneStatesTableUpdateCompanionBuilder = StoneStatesCompanion
    Function({
  Value<String> stoneId,
  Value<int?> unlockedAt,
  Value<int> stageSeen,
  Value<int> unlockAnimationPlayed,
  Value<int> rowid,
});

class $$StoneStatesTableFilterComposer
    extends Composer<_$AppDatabase, $StoneStatesTable> {
  $$StoneStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get stoneId => $composableBuilder(
      column: $table.stoneId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get unlockedAt => $composableBuilder(
      column: $table.unlockedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get stageSeen => $composableBuilder(
      column: $table.stageSeen, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get unlockAnimationPlayed => $composableBuilder(
      column: $table.unlockAnimationPlayed,
      builder: (column) => ColumnFilters(column));
}

class $$StoneStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $StoneStatesTable> {
  $$StoneStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get stoneId => $composableBuilder(
      column: $table.stoneId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get unlockedAt => $composableBuilder(
      column: $table.unlockedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get stageSeen => $composableBuilder(
      column: $table.stageSeen, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get unlockAnimationPlayed => $composableBuilder(
      column: $table.unlockAnimationPlayed,
      builder: (column) => ColumnOrderings(column));
}

class $$StoneStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoneStatesTable> {
  $$StoneStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get stoneId =>
      $composableBuilder(column: $table.stoneId, builder: (column) => column);

  GeneratedColumn<int> get unlockedAt => $composableBuilder(
      column: $table.unlockedAt, builder: (column) => column);

  GeneratedColumn<int> get stageSeen =>
      $composableBuilder(column: $table.stageSeen, builder: (column) => column);

  GeneratedColumn<int> get unlockAnimationPlayed => $composableBuilder(
      column: $table.unlockAnimationPlayed, builder: (column) => column);
}

class $$StoneStatesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StoneStatesTable,
    StoneStateEntry,
    $$StoneStatesTableFilterComposer,
    $$StoneStatesTableOrderingComposer,
    $$StoneStatesTableAnnotationComposer,
    $$StoneStatesTableCreateCompanionBuilder,
    $$StoneStatesTableUpdateCompanionBuilder,
    (
      StoneStateEntry,
      BaseReferences<_$AppDatabase, $StoneStatesTable, StoneStateEntry>
    ),
    StoneStateEntry,
    PrefetchHooks Function()> {
  $$StoneStatesTableTableManager(_$AppDatabase db, $StoneStatesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoneStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoneStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoneStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> stoneId = const Value.absent(),
            Value<int?> unlockedAt = const Value.absent(),
            Value<int> stageSeen = const Value.absent(),
            Value<int> unlockAnimationPlayed = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StoneStatesCompanion(
            stoneId: stoneId,
            unlockedAt: unlockedAt,
            stageSeen: stageSeen,
            unlockAnimationPlayed: unlockAnimationPlayed,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String stoneId,
            Value<int?> unlockedAt = const Value.absent(),
            Value<int> stageSeen = const Value.absent(),
            Value<int> unlockAnimationPlayed = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StoneStatesCompanion.insert(
            stoneId: stoneId,
            unlockedAt: unlockedAt,
            stageSeen: stageSeen,
            unlockAnimationPlayed: unlockAnimationPlayed,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$StoneStatesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StoneStatesTable,
    StoneStateEntry,
    $$StoneStatesTableFilterComposer,
    $$StoneStatesTableOrderingComposer,
    $$StoneStatesTableAnnotationComposer,
    $$StoneStatesTableCreateCompanionBuilder,
    $$StoneStatesTableUpdateCompanionBuilder,
    (
      StoneStateEntry,
      BaseReferences<_$AppDatabase, $StoneStatesTable, StoneStateEntry>
    ),
    StoneStateEntry,
    PrefetchHooks Function()>;
typedef $$BadgeStatesTableCreateCompanionBuilder = BadgeStatesCompanion
    Function({
  required String badgeId,
  Value<int?> earnedAt,
  Value<int> rowid,
});
typedef $$BadgeStatesTableUpdateCompanionBuilder = BadgeStatesCompanion
    Function({
  Value<String> badgeId,
  Value<int?> earnedAt,
  Value<int> rowid,
});

class $$BadgeStatesTableFilterComposer
    extends Composer<_$AppDatabase, $BadgeStatesTable> {
  $$BadgeStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get badgeId => $composableBuilder(
      column: $table.badgeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get earnedAt => $composableBuilder(
      column: $table.earnedAt, builder: (column) => ColumnFilters(column));
}

class $$BadgeStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $BadgeStatesTable> {
  $$BadgeStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get badgeId => $composableBuilder(
      column: $table.badgeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get earnedAt => $composableBuilder(
      column: $table.earnedAt, builder: (column) => ColumnOrderings(column));
}

class $$BadgeStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BadgeStatesTable> {
  $$BadgeStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get badgeId =>
      $composableBuilder(column: $table.badgeId, builder: (column) => column);

  GeneratedColumn<int> get earnedAt =>
      $composableBuilder(column: $table.earnedAt, builder: (column) => column);
}

class $$BadgeStatesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BadgeStatesTable,
    BadgeStateEntry,
    $$BadgeStatesTableFilterComposer,
    $$BadgeStatesTableOrderingComposer,
    $$BadgeStatesTableAnnotationComposer,
    $$BadgeStatesTableCreateCompanionBuilder,
    $$BadgeStatesTableUpdateCompanionBuilder,
    (
      BadgeStateEntry,
      BaseReferences<_$AppDatabase, $BadgeStatesTable, BadgeStateEntry>
    ),
    BadgeStateEntry,
    PrefetchHooks Function()> {
  $$BadgeStatesTableTableManager(_$AppDatabase db, $BadgeStatesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BadgeStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BadgeStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BadgeStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> badgeId = const Value.absent(),
            Value<int?> earnedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BadgeStatesCompanion(
            badgeId: badgeId,
            earnedAt: earnedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String badgeId,
            Value<int?> earnedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BadgeStatesCompanion.insert(
            badgeId: badgeId,
            earnedAt: earnedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$BadgeStatesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BadgeStatesTable,
    BadgeStateEntry,
    $$BadgeStatesTableFilterComposer,
    $$BadgeStatesTableOrderingComposer,
    $$BadgeStatesTableAnnotationComposer,
    $$BadgeStatesTableCreateCompanionBuilder,
    $$BadgeStatesTableUpdateCompanionBuilder,
    (
      BadgeStateEntry,
      BaseReferences<_$AppDatabase, $BadgeStatesTable, BadgeStateEntry>
    ),
    BadgeStateEntry,
    PrefetchHooks Function()>;
typedef $$ExoStatesTableCreateCompanionBuilder = ExoStatesCompanion Function({
  Value<int> id,
  Value<int?> deployCompletedAt,
  Value<int?> trialCompletedAt,
});
typedef $$ExoStatesTableUpdateCompanionBuilder = ExoStatesCompanion Function({
  Value<int> id,
  Value<int?> deployCompletedAt,
  Value<int?> trialCompletedAt,
});

class $$ExoStatesTableFilterComposer
    extends Composer<_$AppDatabase, $ExoStatesTable> {
  $$ExoStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deployCompletedAt => $composableBuilder(
      column: $table.deployCompletedAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get trialCompletedAt => $composableBuilder(
      column: $table.trialCompletedAt,
      builder: (column) => ColumnFilters(column));
}

class $$ExoStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExoStatesTable> {
  $$ExoStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deployCompletedAt => $composableBuilder(
      column: $table.deployCompletedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get trialCompletedAt => $composableBuilder(
      column: $table.trialCompletedAt,
      builder: (column) => ColumnOrderings(column));
}

class $$ExoStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExoStatesTable> {
  $$ExoStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get deployCompletedAt => $composableBuilder(
      column: $table.deployCompletedAt, builder: (column) => column);

  GeneratedColumn<int> get trialCompletedAt => $composableBuilder(
      column: $table.trialCompletedAt, builder: (column) => column);
}

class $$ExoStatesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ExoStatesTable,
    ExoStateEntry,
    $$ExoStatesTableFilterComposer,
    $$ExoStatesTableOrderingComposer,
    $$ExoStatesTableAnnotationComposer,
    $$ExoStatesTableCreateCompanionBuilder,
    $$ExoStatesTableUpdateCompanionBuilder,
    (
      ExoStateEntry,
      BaseReferences<_$AppDatabase, $ExoStatesTable, ExoStateEntry>
    ),
    ExoStateEntry,
    PrefetchHooks Function()> {
  $$ExoStatesTableTableManager(_$AppDatabase db, $ExoStatesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExoStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExoStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExoStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> deployCompletedAt = const Value.absent(),
            Value<int?> trialCompletedAt = const Value.absent(),
          }) =>
              ExoStatesCompanion(
            id: id,
            deployCompletedAt: deployCompletedAt,
            trialCompletedAt: trialCompletedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> deployCompletedAt = const Value.absent(),
            Value<int?> trialCompletedAt = const Value.absent(),
          }) =>
              ExoStatesCompanion.insert(
            id: id,
            deployCompletedAt: deployCompletedAt,
            trialCompletedAt: trialCompletedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ExoStatesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ExoStatesTable,
    ExoStateEntry,
    $$ExoStatesTableFilterComposer,
    $$ExoStatesTableOrderingComposer,
    $$ExoStatesTableAnnotationComposer,
    $$ExoStatesTableCreateCompanionBuilder,
    $$ExoStatesTableUpdateCompanionBuilder,
    (
      ExoStateEntry,
      BaseReferences<_$AppDatabase, $ExoStatesTable, ExoStateEntry>
    ),
    ExoStateEntry,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ActivitiesTableTableManager get activities =>
      $$ActivitiesTableTableManager(_db, _db.activities);
  $$ReminderSettingsTableTableManager get reminderSettings =>
      $$ReminderSettingsTableTableManager(_db, _db.reminderSettings);
  $$ConnectedAccountsTableTableManager get connectedAccounts =>
      $$ConnectedAccountsTableTableManager(_db, _db.connectedAccounts);
  $$ScratchpadNotesTableTableManager get scratchpadNotes =>
      $$ScratchpadNotesTableTableManager(_db, _db.scratchpadNotes);
  $$SketchesTableTableManager get sketches =>
      $$SketchesTableTableManager(_db, _db.sketches);
  $$TopicNotesTableTableManager get topicNotes =>
      $$TopicNotesTableTableManager(_db, _db.topicNotes);
  $$UserTemplatesTableTableManager get userTemplates =>
      $$UserTemplatesTableTableManager(_db, _db.userTemplates);
  $$RepoSettingsTableTableManager get repoSettings =>
      $$RepoSettingsTableTableManager(_db, _db.repoSettings);
  $$StoneStatesTableTableManager get stoneStates =>
      $$StoneStatesTableTableManager(_db, _db.stoneStates);
  $$BadgeStatesTableTableManager get badgeStates =>
      $$BadgeStatesTableTableManager(_db, _db.badgeStates);
  $$ExoStatesTableTableManager get exoStates =>
      $$ExoStatesTableTableManager(_db, _db.exoStates);
}
