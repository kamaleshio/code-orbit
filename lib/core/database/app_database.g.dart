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
  static const VerificationMeta _canonicalKeyMeta =
      const VerificationMeta('canonicalKey');
  @override
  late final GeneratedColumn<String> canonicalKey = GeneratedColumn<String>(
      'canonical_key', aliasedName, true,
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
        canonicalKey,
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
    if (data.containsKey('canonical_key')) {
      context.handle(
          _canonicalKeyMeta,
          canonicalKey.isAcceptableOrUnknown(
              data['canonical_key']!, _canonicalKeyMeta));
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
      canonicalKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}canonical_key']),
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
  final String? canonicalKey;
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
      this.canonicalKey,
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
    if (!nullToAbsent || canonicalKey != null) {
      map['canonical_key'] = Variable<String>(canonicalKey);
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
      canonicalKey: canonicalKey == null && nullToAbsent
          ? const Value.absent()
          : Value(canonicalKey),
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
      canonicalKey: serializer.fromJson<String?>(json['canonicalKey']),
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
      'canonicalKey': serializer.toJson<String?>(canonicalKey),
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
          Value<String?> canonicalKey = const Value.absent(),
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
        canonicalKey:
            canonicalKey.present ? canonicalKey.value : this.canonicalKey,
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
      canonicalKey: data.canonicalKey.present
          ? data.canonicalKey.value
          : this.canonicalKey,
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
          ..write('canonicalKey: $canonicalKey, ')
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
        canonicalKey,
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
          other.canonicalKey == this.canonicalKey &&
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
  final Value<String?> canonicalKey;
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
    this.canonicalKey = const Value.absent(),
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
    this.canonicalKey = const Value.absent(),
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
    Expression<String>? canonicalKey,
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
      if (canonicalKey != null) 'canonical_key': canonicalKey,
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
      Value<String?>? canonicalKey,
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
      canonicalKey: canonicalKey ?? this.canonicalKey,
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
    if (canonicalKey.present) {
      map['canonical_key'] = Variable<String>(canonicalKey.value);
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
          ..write('canonicalKey: $canonicalKey, ')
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

class $ProblemsTable extends Problems
    with TableInfo<$ProblemsTable, ProblemEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProblemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _platformProblemIdMeta =
      const VerificationMeta('platformProblemId');
  @override
  late final GeneratedColumn<String> platformProblemId =
      GeneratedColumn<String>('platform_problem_id', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleSlugMeta =
      const VerificationMeta('titleSlug');
  @override
  late final GeneratedColumn<String> titleSlug = GeneratedColumn<String>(
      'title_slug', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _difficultyMeta =
      const VerificationMeta('difficulty');
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
      'difficulty', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Unknown'));
  static const VerificationMeta _topicsMeta = const VerificationMeta('topics');
  @override
  late final GeneratedColumn<String> topics = GeneratedColumn<String>(
      'topics', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
      'url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statementHtmlMeta =
      const VerificationMeta('statementHtml');
  @override
  late final GeneratedColumn<String> statementHtml = GeneratedColumn<String>(
      'statement_html', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _metadataSyncedAtMeta =
      const VerificationMeta('metadataSyncedAt');
  @override
  late final GeneratedColumn<DateTime> metadataSyncedAt =
      GeneratedColumn<DateTime>('metadata_synced_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        platform,
        platformProblemId,
        titleSlug,
        title,
        difficulty,
        topics,
        url,
        statementHtml,
        metadataSyncedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'problems';
  @override
  VerificationContext validateIntegrity(Insertable<ProblemEntry> instance,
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
    if (data.containsKey('platform_problem_id')) {
      context.handle(
          _platformProblemIdMeta,
          platformProblemId.isAcceptableOrUnknown(
              data['platform_problem_id']!, _platformProblemIdMeta));
    } else if (isInserting) {
      context.missing(_platformProblemIdMeta);
    }
    if (data.containsKey('title_slug')) {
      context.handle(_titleSlugMeta,
          titleSlug.isAcceptableOrUnknown(data['title_slug']!, _titleSlugMeta));
    } else if (isInserting) {
      context.missing(_titleSlugMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
          _difficultyMeta,
          difficulty.isAcceptableOrUnknown(
              data['difficulty']!, _difficultyMeta));
    }
    if (data.containsKey('topics')) {
      context.handle(_topicsMeta,
          topics.isAcceptableOrUnknown(data['topics']!, _topicsMeta));
    }
    if (data.containsKey('url')) {
      context.handle(
          _urlMeta, url.isAcceptableOrUnknown(data['url']!, _urlMeta));
    }
    if (data.containsKey('statement_html')) {
      context.handle(
          _statementHtmlMeta,
          statementHtml.isAcceptableOrUnknown(
              data['statement_html']!, _statementHtmlMeta));
    }
    if (data.containsKey('metadata_synced_at')) {
      context.handle(
          _metadataSyncedAtMeta,
          metadataSyncedAt.isAcceptableOrUnknown(
              data['metadata_synced_at']!, _metadataSyncedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProblemEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProblemEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      platform: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}platform'])!,
      platformProblemId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}platform_problem_id'])!,
      titleSlug: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title_slug'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      difficulty: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}difficulty'])!,
      topics: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}topics'])!,
      url: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}url']),
      statementHtml: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}statement_html']),
      metadataSyncedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}metadata_synced_at']),
    );
  }

  @override
  $ProblemsTable createAlias(String alias) {
    return $ProblemsTable(attachedDatabase, alias);
  }
}

class ProblemEntry extends DataClass implements Insertable<ProblemEntry> {
  final String id;
  final String platform;
  final String platformProblemId;
  final String titleSlug;
  final String title;
  final String difficulty;
  final String topics;
  final String? url;
  final String? statementHtml;
  final DateTime? metadataSyncedAt;
  const ProblemEntry(
      {required this.id,
      required this.platform,
      required this.platformProblemId,
      required this.titleSlug,
      required this.title,
      required this.difficulty,
      required this.topics,
      this.url,
      this.statementHtml,
      this.metadataSyncedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['platform'] = Variable<String>(platform);
    map['platform_problem_id'] = Variable<String>(platformProblemId);
    map['title_slug'] = Variable<String>(titleSlug);
    map['title'] = Variable<String>(title);
    map['difficulty'] = Variable<String>(difficulty);
    map['topics'] = Variable<String>(topics);
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    if (!nullToAbsent || statementHtml != null) {
      map['statement_html'] = Variable<String>(statementHtml);
    }
    if (!nullToAbsent || metadataSyncedAt != null) {
      map['metadata_synced_at'] = Variable<DateTime>(metadataSyncedAt);
    }
    return map;
  }

  ProblemsCompanion toCompanion(bool nullToAbsent) {
    return ProblemsCompanion(
      id: Value(id),
      platform: Value(platform),
      platformProblemId: Value(platformProblemId),
      titleSlug: Value(titleSlug),
      title: Value(title),
      difficulty: Value(difficulty),
      topics: Value(topics),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
      statementHtml: statementHtml == null && nullToAbsent
          ? const Value.absent()
          : Value(statementHtml),
      metadataSyncedAt: metadataSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(metadataSyncedAt),
    );
  }

  factory ProblemEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProblemEntry(
      id: serializer.fromJson<String>(json['id']),
      platform: serializer.fromJson<String>(json['platform']),
      platformProblemId: serializer.fromJson<String>(json['platformProblemId']),
      titleSlug: serializer.fromJson<String>(json['titleSlug']),
      title: serializer.fromJson<String>(json['title']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      topics: serializer.fromJson<String>(json['topics']),
      url: serializer.fromJson<String?>(json['url']),
      statementHtml: serializer.fromJson<String?>(json['statementHtml']),
      metadataSyncedAt:
          serializer.fromJson<DateTime?>(json['metadataSyncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'platform': serializer.toJson<String>(platform),
      'platformProblemId': serializer.toJson<String>(platformProblemId),
      'titleSlug': serializer.toJson<String>(titleSlug),
      'title': serializer.toJson<String>(title),
      'difficulty': serializer.toJson<String>(difficulty),
      'topics': serializer.toJson<String>(topics),
      'url': serializer.toJson<String?>(url),
      'statementHtml': serializer.toJson<String?>(statementHtml),
      'metadataSyncedAt': serializer.toJson<DateTime?>(metadataSyncedAt),
    };
  }

  ProblemEntry copyWith(
          {String? id,
          String? platform,
          String? platformProblemId,
          String? titleSlug,
          String? title,
          String? difficulty,
          String? topics,
          Value<String?> url = const Value.absent(),
          Value<String?> statementHtml = const Value.absent(),
          Value<DateTime?> metadataSyncedAt = const Value.absent()}) =>
      ProblemEntry(
        id: id ?? this.id,
        platform: platform ?? this.platform,
        platformProblemId: platformProblemId ?? this.platformProblemId,
        titleSlug: titleSlug ?? this.titleSlug,
        title: title ?? this.title,
        difficulty: difficulty ?? this.difficulty,
        topics: topics ?? this.topics,
        url: url.present ? url.value : this.url,
        statementHtml:
            statementHtml.present ? statementHtml.value : this.statementHtml,
        metadataSyncedAt: metadataSyncedAt.present
            ? metadataSyncedAt.value
            : this.metadataSyncedAt,
      );
  ProblemEntry copyWithCompanion(ProblemsCompanion data) {
    return ProblemEntry(
      id: data.id.present ? data.id.value : this.id,
      platform: data.platform.present ? data.platform.value : this.platform,
      platformProblemId: data.platformProblemId.present
          ? data.platformProblemId.value
          : this.platformProblemId,
      titleSlug: data.titleSlug.present ? data.titleSlug.value : this.titleSlug,
      title: data.title.present ? data.title.value : this.title,
      difficulty:
          data.difficulty.present ? data.difficulty.value : this.difficulty,
      topics: data.topics.present ? data.topics.value : this.topics,
      url: data.url.present ? data.url.value : this.url,
      statementHtml: data.statementHtml.present
          ? data.statementHtml.value
          : this.statementHtml,
      metadataSyncedAt: data.metadataSyncedAt.present
          ? data.metadataSyncedAt.value
          : this.metadataSyncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProblemEntry(')
          ..write('id: $id, ')
          ..write('platform: $platform, ')
          ..write('platformProblemId: $platformProblemId, ')
          ..write('titleSlug: $titleSlug, ')
          ..write('title: $title, ')
          ..write('difficulty: $difficulty, ')
          ..write('topics: $topics, ')
          ..write('url: $url, ')
          ..write('statementHtml: $statementHtml, ')
          ..write('metadataSyncedAt: $metadataSyncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, platform, platformProblemId, titleSlug,
      title, difficulty, topics, url, statementHtml, metadataSyncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProblemEntry &&
          other.id == this.id &&
          other.platform == this.platform &&
          other.platformProblemId == this.platformProblemId &&
          other.titleSlug == this.titleSlug &&
          other.title == this.title &&
          other.difficulty == this.difficulty &&
          other.topics == this.topics &&
          other.url == this.url &&
          other.statementHtml == this.statementHtml &&
          other.metadataSyncedAt == this.metadataSyncedAt);
}

class ProblemsCompanion extends UpdateCompanion<ProblemEntry> {
  final Value<String> id;
  final Value<String> platform;
  final Value<String> platformProblemId;
  final Value<String> titleSlug;
  final Value<String> title;
  final Value<String> difficulty;
  final Value<String> topics;
  final Value<String?> url;
  final Value<String?> statementHtml;
  final Value<DateTime?> metadataSyncedAt;
  final Value<int> rowid;
  const ProblemsCompanion({
    this.id = const Value.absent(),
    this.platform = const Value.absent(),
    this.platformProblemId = const Value.absent(),
    this.titleSlug = const Value.absent(),
    this.title = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.topics = const Value.absent(),
    this.url = const Value.absent(),
    this.statementHtml = const Value.absent(),
    this.metadataSyncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProblemsCompanion.insert({
    required String id,
    required String platform,
    required String platformProblemId,
    required String titleSlug,
    required String title,
    this.difficulty = const Value.absent(),
    this.topics = const Value.absent(),
    this.url = const Value.absent(),
    this.statementHtml = const Value.absent(),
    this.metadataSyncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        platform = Value(platform),
        platformProblemId = Value(platformProblemId),
        titleSlug = Value(titleSlug),
        title = Value(title);
  static Insertable<ProblemEntry> custom({
    Expression<String>? id,
    Expression<String>? platform,
    Expression<String>? platformProblemId,
    Expression<String>? titleSlug,
    Expression<String>? title,
    Expression<String>? difficulty,
    Expression<String>? topics,
    Expression<String>? url,
    Expression<String>? statementHtml,
    Expression<DateTime>? metadataSyncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (platform != null) 'platform': platform,
      if (platformProblemId != null) 'platform_problem_id': platformProblemId,
      if (titleSlug != null) 'title_slug': titleSlug,
      if (title != null) 'title': title,
      if (difficulty != null) 'difficulty': difficulty,
      if (topics != null) 'topics': topics,
      if (url != null) 'url': url,
      if (statementHtml != null) 'statement_html': statementHtml,
      if (metadataSyncedAt != null) 'metadata_synced_at': metadataSyncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProblemsCompanion copyWith(
      {Value<String>? id,
      Value<String>? platform,
      Value<String>? platformProblemId,
      Value<String>? titleSlug,
      Value<String>? title,
      Value<String>? difficulty,
      Value<String>? topics,
      Value<String?>? url,
      Value<String?>? statementHtml,
      Value<DateTime?>? metadataSyncedAt,
      Value<int>? rowid}) {
    return ProblemsCompanion(
      id: id ?? this.id,
      platform: platform ?? this.platform,
      platformProblemId: platformProblemId ?? this.platformProblemId,
      titleSlug: titleSlug ?? this.titleSlug,
      title: title ?? this.title,
      difficulty: difficulty ?? this.difficulty,
      topics: topics ?? this.topics,
      url: url ?? this.url,
      statementHtml: statementHtml ?? this.statementHtml,
      metadataSyncedAt: metadataSyncedAt ?? this.metadataSyncedAt,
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
    if (platformProblemId.present) {
      map['platform_problem_id'] = Variable<String>(platformProblemId.value);
    }
    if (titleSlug.present) {
      map['title_slug'] = Variable<String>(titleSlug.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (topics.present) {
      map['topics'] = Variable<String>(topics.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (statementHtml.present) {
      map['statement_html'] = Variable<String>(statementHtml.value);
    }
    if (metadataSyncedAt.present) {
      map['metadata_synced_at'] = Variable<DateTime>(metadataSyncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProblemsCompanion(')
          ..write('id: $id, ')
          ..write('platform: $platform, ')
          ..write('platformProblemId: $platformProblemId, ')
          ..write('titleSlug: $titleSlug, ')
          ..write('title: $title, ')
          ..write('difficulty: $difficulty, ')
          ..write('topics: $topics, ')
          ..write('url: $url, ')
          ..write('statementHtml: $statementHtml, ')
          ..write('metadataSyncedAt: $metadataSyncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SolveRecordsTable extends SolveRecords
    with TableInfo<$SolveRecordsTable, SolveRecordEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SolveRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _problemIdMeta =
      const VerificationMeta('problemId');
  @override
  late final GeneratedColumn<String> problemId = GeneratedColumn<String>(
      'problem_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _problemKeyMeta =
      const VerificationMeta('problemKey');
  @override
  late final GeneratedColumn<String> problemKey = GeneratedColumn<String>(
      'problem_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _solvedAtMeta =
      const VerificationMeta('solvedAt');
  @override
  late final GeneratedColumn<DateTime> solvedAt = GeneratedColumn<DateTime>(
      'solved_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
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
      'language', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('unknown'));
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
      'code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _codeSourceMeta =
      const VerificationMeta('codeSource');
  @override
  late final GeneratedColumn<String> codeSource = GeneratedColumn<String>(
      'code_source', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('none'));
  static const VerificationMeta _codeLocallyEditedAtMeta =
      const VerificationMeta('codeLocallyEditedAt');
  @override
  late final GeneratedColumn<DateTime> codeLocallyEditedAt =
      GeneratedColumn<DateTime>('code_locally_edited_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sketchMeta = const VerificationMeta('sketch');
  @override
  late final GeneratedColumn<String> sketch = GeneratedColumn<String>(
      'sketch', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _runtimeMsMeta =
      const VerificationMeta('runtimeMs');
  @override
  late final GeneratedColumn<int> runtimeMs = GeneratedColumn<int>(
      'runtime_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _memoryBytesMeta =
      const VerificationMeta('memoryBytes');
  @override
  late final GeneratedColumn<int> memoryBytes = GeneratedColumn<int>(
      'memory_bytes', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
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
        problemId,
        problemKey,
        solvedAt,
        firstAcceptedAt,
        language,
        code,
        codeSource,
        codeLocallyEditedAt,
        notes,
        sketch,
        runtimeMs,
        memoryBytes,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'solve_records';
  @override
  VerificationContext validateIntegrity(Insertable<SolveRecordEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('problem_id')) {
      context.handle(_problemIdMeta,
          problemId.isAcceptableOrUnknown(data['problem_id']!, _problemIdMeta));
    } else if (isInserting) {
      context.missing(_problemIdMeta);
    }
    if (data.containsKey('problem_key')) {
      context.handle(
          _problemKeyMeta,
          problemKey.isAcceptableOrUnknown(
              data['problem_key']!, _problemKeyMeta));
    } else if (isInserting) {
      context.missing(_problemKeyMeta);
    }
    if (data.containsKey('solved_at')) {
      context.handle(_solvedAtMeta,
          solvedAt.isAcceptableOrUnknown(data['solved_at']!, _solvedAtMeta));
    } else if (isInserting) {
      context.missing(_solvedAtMeta);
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
    if (data.containsKey('code')) {
      context.handle(
          _codeMeta, code.isAcceptableOrUnknown(data['code']!, _codeMeta));
    }
    if (data.containsKey('code_source')) {
      context.handle(
          _codeSourceMeta,
          codeSource.isAcceptableOrUnknown(
              data['code_source']!, _codeSourceMeta));
    }
    if (data.containsKey('code_locally_edited_at')) {
      context.handle(
          _codeLocallyEditedAtMeta,
          codeLocallyEditedAt.isAcceptableOrUnknown(
              data['code_locally_edited_at']!, _codeLocallyEditedAtMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('sketch')) {
      context.handle(_sketchMeta,
          sketch.isAcceptableOrUnknown(data['sketch']!, _sketchMeta));
    }
    if (data.containsKey('runtime_ms')) {
      context.handle(_runtimeMsMeta,
          runtimeMs.isAcceptableOrUnknown(data['runtime_ms']!, _runtimeMsMeta));
    }
    if (data.containsKey('memory_bytes')) {
      context.handle(
          _memoryBytesMeta,
          memoryBytes.isAcceptableOrUnknown(
              data['memory_bytes']!, _memoryBytesMeta));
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
  SolveRecordEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SolveRecordEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      problemId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}problem_id'])!,
      problemKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}problem_key'])!,
      solvedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}solved_at'])!,
      firstAcceptedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}first_accepted_at']),
      language: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}language'])!,
      code: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}code']),
      codeSource: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}code_source'])!,
      codeLocallyEditedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}code_locally_edited_at']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      sketch: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sketch']),
      runtimeMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}runtime_ms']),
      memoryBytes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}memory_bytes']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SolveRecordsTable createAlias(String alias) {
    return $SolveRecordsTable(attachedDatabase, alias);
  }
}

class SolveRecordEntry extends DataClass
    implements Insertable<SolveRecordEntry> {
  final String id;
  final String problemId;
  final String problemKey;
  final DateTime solvedAt;
  final DateTime? firstAcceptedAt;
  final String language;
  final String? code;
  final String codeSource;
  final DateTime? codeLocallyEditedAt;
  final String? notes;
  final String? sketch;
  final int? runtimeMs;
  final int? memoryBytes;
  final DateTime updatedAt;
  const SolveRecordEntry(
      {required this.id,
      required this.problemId,
      required this.problemKey,
      required this.solvedAt,
      this.firstAcceptedAt,
      required this.language,
      this.code,
      required this.codeSource,
      this.codeLocallyEditedAt,
      this.notes,
      this.sketch,
      this.runtimeMs,
      this.memoryBytes,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['problem_id'] = Variable<String>(problemId);
    map['problem_key'] = Variable<String>(problemKey);
    map['solved_at'] = Variable<DateTime>(solvedAt);
    if (!nullToAbsent || firstAcceptedAt != null) {
      map['first_accepted_at'] = Variable<DateTime>(firstAcceptedAt);
    }
    map['language'] = Variable<String>(language);
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    map['code_source'] = Variable<String>(codeSource);
    if (!nullToAbsent || codeLocallyEditedAt != null) {
      map['code_locally_edited_at'] = Variable<DateTime>(codeLocallyEditedAt);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || sketch != null) {
      map['sketch'] = Variable<String>(sketch);
    }
    if (!nullToAbsent || runtimeMs != null) {
      map['runtime_ms'] = Variable<int>(runtimeMs);
    }
    if (!nullToAbsent || memoryBytes != null) {
      map['memory_bytes'] = Variable<int>(memoryBytes);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SolveRecordsCompanion toCompanion(bool nullToAbsent) {
    return SolveRecordsCompanion(
      id: Value(id),
      problemId: Value(problemId),
      problemKey: Value(problemKey),
      solvedAt: Value(solvedAt),
      firstAcceptedAt: firstAcceptedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(firstAcceptedAt),
      language: Value(language),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      codeSource: Value(codeSource),
      codeLocallyEditedAt: codeLocallyEditedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(codeLocallyEditedAt),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      sketch:
          sketch == null && nullToAbsent ? const Value.absent() : Value(sketch),
      runtimeMs: runtimeMs == null && nullToAbsent
          ? const Value.absent()
          : Value(runtimeMs),
      memoryBytes: memoryBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(memoryBytes),
      updatedAt: Value(updatedAt),
    );
  }

  factory SolveRecordEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SolveRecordEntry(
      id: serializer.fromJson<String>(json['id']),
      problemId: serializer.fromJson<String>(json['problemId']),
      problemKey: serializer.fromJson<String>(json['problemKey']),
      solvedAt: serializer.fromJson<DateTime>(json['solvedAt']),
      firstAcceptedAt: serializer.fromJson<DateTime?>(json['firstAcceptedAt']),
      language: serializer.fromJson<String>(json['language']),
      code: serializer.fromJson<String?>(json['code']),
      codeSource: serializer.fromJson<String>(json['codeSource']),
      codeLocallyEditedAt:
          serializer.fromJson<DateTime?>(json['codeLocallyEditedAt']),
      notes: serializer.fromJson<String?>(json['notes']),
      sketch: serializer.fromJson<String?>(json['sketch']),
      runtimeMs: serializer.fromJson<int?>(json['runtimeMs']),
      memoryBytes: serializer.fromJson<int?>(json['memoryBytes']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'problemId': serializer.toJson<String>(problemId),
      'problemKey': serializer.toJson<String>(problemKey),
      'solvedAt': serializer.toJson<DateTime>(solvedAt),
      'firstAcceptedAt': serializer.toJson<DateTime?>(firstAcceptedAt),
      'language': serializer.toJson<String>(language),
      'code': serializer.toJson<String?>(code),
      'codeSource': serializer.toJson<String>(codeSource),
      'codeLocallyEditedAt': serializer.toJson<DateTime?>(codeLocallyEditedAt),
      'notes': serializer.toJson<String?>(notes),
      'sketch': serializer.toJson<String?>(sketch),
      'runtimeMs': serializer.toJson<int?>(runtimeMs),
      'memoryBytes': serializer.toJson<int?>(memoryBytes),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SolveRecordEntry copyWith(
          {String? id,
          String? problemId,
          String? problemKey,
          DateTime? solvedAt,
          Value<DateTime?> firstAcceptedAt = const Value.absent(),
          String? language,
          Value<String?> code = const Value.absent(),
          String? codeSource,
          Value<DateTime?> codeLocallyEditedAt = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          Value<String?> sketch = const Value.absent(),
          Value<int?> runtimeMs = const Value.absent(),
          Value<int?> memoryBytes = const Value.absent(),
          DateTime? updatedAt}) =>
      SolveRecordEntry(
        id: id ?? this.id,
        problemId: problemId ?? this.problemId,
        problemKey: problemKey ?? this.problemKey,
        solvedAt: solvedAt ?? this.solvedAt,
        firstAcceptedAt: firstAcceptedAt.present
            ? firstAcceptedAt.value
            : this.firstAcceptedAt,
        language: language ?? this.language,
        code: code.present ? code.value : this.code,
        codeSource: codeSource ?? this.codeSource,
        codeLocallyEditedAt: codeLocallyEditedAt.present
            ? codeLocallyEditedAt.value
            : this.codeLocallyEditedAt,
        notes: notes.present ? notes.value : this.notes,
        sketch: sketch.present ? sketch.value : this.sketch,
        runtimeMs: runtimeMs.present ? runtimeMs.value : this.runtimeMs,
        memoryBytes: memoryBytes.present ? memoryBytes.value : this.memoryBytes,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SolveRecordEntry copyWithCompanion(SolveRecordsCompanion data) {
    return SolveRecordEntry(
      id: data.id.present ? data.id.value : this.id,
      problemId: data.problemId.present ? data.problemId.value : this.problemId,
      problemKey:
          data.problemKey.present ? data.problemKey.value : this.problemKey,
      solvedAt: data.solvedAt.present ? data.solvedAt.value : this.solvedAt,
      firstAcceptedAt: data.firstAcceptedAt.present
          ? data.firstAcceptedAt.value
          : this.firstAcceptedAt,
      language: data.language.present ? data.language.value : this.language,
      code: data.code.present ? data.code.value : this.code,
      codeSource:
          data.codeSource.present ? data.codeSource.value : this.codeSource,
      codeLocallyEditedAt: data.codeLocallyEditedAt.present
          ? data.codeLocallyEditedAt.value
          : this.codeLocallyEditedAt,
      notes: data.notes.present ? data.notes.value : this.notes,
      sketch: data.sketch.present ? data.sketch.value : this.sketch,
      runtimeMs: data.runtimeMs.present ? data.runtimeMs.value : this.runtimeMs,
      memoryBytes:
          data.memoryBytes.present ? data.memoryBytes.value : this.memoryBytes,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SolveRecordEntry(')
          ..write('id: $id, ')
          ..write('problemId: $problemId, ')
          ..write('problemKey: $problemKey, ')
          ..write('solvedAt: $solvedAt, ')
          ..write('firstAcceptedAt: $firstAcceptedAt, ')
          ..write('language: $language, ')
          ..write('code: $code, ')
          ..write('codeSource: $codeSource, ')
          ..write('codeLocallyEditedAt: $codeLocallyEditedAt, ')
          ..write('notes: $notes, ')
          ..write('sketch: $sketch, ')
          ..write('runtimeMs: $runtimeMs, ')
          ..write('memoryBytes: $memoryBytes, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      problemId,
      problemKey,
      solvedAt,
      firstAcceptedAt,
      language,
      code,
      codeSource,
      codeLocallyEditedAt,
      notes,
      sketch,
      runtimeMs,
      memoryBytes,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SolveRecordEntry &&
          other.id == this.id &&
          other.problemId == this.problemId &&
          other.problemKey == this.problemKey &&
          other.solvedAt == this.solvedAt &&
          other.firstAcceptedAt == this.firstAcceptedAt &&
          other.language == this.language &&
          other.code == this.code &&
          other.codeSource == this.codeSource &&
          other.codeLocallyEditedAt == this.codeLocallyEditedAt &&
          other.notes == this.notes &&
          other.sketch == this.sketch &&
          other.runtimeMs == this.runtimeMs &&
          other.memoryBytes == this.memoryBytes &&
          other.updatedAt == this.updatedAt);
}

class SolveRecordsCompanion extends UpdateCompanion<SolveRecordEntry> {
  final Value<String> id;
  final Value<String> problemId;
  final Value<String> problemKey;
  final Value<DateTime> solvedAt;
  final Value<DateTime?> firstAcceptedAt;
  final Value<String> language;
  final Value<String?> code;
  final Value<String> codeSource;
  final Value<DateTime?> codeLocallyEditedAt;
  final Value<String?> notes;
  final Value<String?> sketch;
  final Value<int?> runtimeMs;
  final Value<int?> memoryBytes;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SolveRecordsCompanion({
    this.id = const Value.absent(),
    this.problemId = const Value.absent(),
    this.problemKey = const Value.absent(),
    this.solvedAt = const Value.absent(),
    this.firstAcceptedAt = const Value.absent(),
    this.language = const Value.absent(),
    this.code = const Value.absent(),
    this.codeSource = const Value.absent(),
    this.codeLocallyEditedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.sketch = const Value.absent(),
    this.runtimeMs = const Value.absent(),
    this.memoryBytes = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SolveRecordsCompanion.insert({
    required String id,
    required String problemId,
    required String problemKey,
    required DateTime solvedAt,
    this.firstAcceptedAt = const Value.absent(),
    this.language = const Value.absent(),
    this.code = const Value.absent(),
    this.codeSource = const Value.absent(),
    this.codeLocallyEditedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.sketch = const Value.absent(),
    this.runtimeMs = const Value.absent(),
    this.memoryBytes = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        problemId = Value(problemId),
        problemKey = Value(problemKey),
        solvedAt = Value(solvedAt);
  static Insertable<SolveRecordEntry> custom({
    Expression<String>? id,
    Expression<String>? problemId,
    Expression<String>? problemKey,
    Expression<DateTime>? solvedAt,
    Expression<DateTime>? firstAcceptedAt,
    Expression<String>? language,
    Expression<String>? code,
    Expression<String>? codeSource,
    Expression<DateTime>? codeLocallyEditedAt,
    Expression<String>? notes,
    Expression<String>? sketch,
    Expression<int>? runtimeMs,
    Expression<int>? memoryBytes,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (problemId != null) 'problem_id': problemId,
      if (problemKey != null) 'problem_key': problemKey,
      if (solvedAt != null) 'solved_at': solvedAt,
      if (firstAcceptedAt != null) 'first_accepted_at': firstAcceptedAt,
      if (language != null) 'language': language,
      if (code != null) 'code': code,
      if (codeSource != null) 'code_source': codeSource,
      if (codeLocallyEditedAt != null)
        'code_locally_edited_at': codeLocallyEditedAt,
      if (notes != null) 'notes': notes,
      if (sketch != null) 'sketch': sketch,
      if (runtimeMs != null) 'runtime_ms': runtimeMs,
      if (memoryBytes != null) 'memory_bytes': memoryBytes,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SolveRecordsCompanion copyWith(
      {Value<String>? id,
      Value<String>? problemId,
      Value<String>? problemKey,
      Value<DateTime>? solvedAt,
      Value<DateTime?>? firstAcceptedAt,
      Value<String>? language,
      Value<String?>? code,
      Value<String>? codeSource,
      Value<DateTime?>? codeLocallyEditedAt,
      Value<String?>? notes,
      Value<String?>? sketch,
      Value<int?>? runtimeMs,
      Value<int?>? memoryBytes,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return SolveRecordsCompanion(
      id: id ?? this.id,
      problemId: problemId ?? this.problemId,
      problemKey: problemKey ?? this.problemKey,
      solvedAt: solvedAt ?? this.solvedAt,
      firstAcceptedAt: firstAcceptedAt ?? this.firstAcceptedAt,
      language: language ?? this.language,
      code: code ?? this.code,
      codeSource: codeSource ?? this.codeSource,
      codeLocallyEditedAt: codeLocallyEditedAt ?? this.codeLocallyEditedAt,
      notes: notes ?? this.notes,
      sketch: sketch ?? this.sketch,
      runtimeMs: runtimeMs ?? this.runtimeMs,
      memoryBytes: memoryBytes ?? this.memoryBytes,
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
    if (problemId.present) {
      map['problem_id'] = Variable<String>(problemId.value);
    }
    if (problemKey.present) {
      map['problem_key'] = Variable<String>(problemKey.value);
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
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (codeSource.present) {
      map['code_source'] = Variable<String>(codeSource.value);
    }
    if (codeLocallyEditedAt.present) {
      map['code_locally_edited_at'] =
          Variable<DateTime>(codeLocallyEditedAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (sketch.present) {
      map['sketch'] = Variable<String>(sketch.value);
    }
    if (runtimeMs.present) {
      map['runtime_ms'] = Variable<int>(runtimeMs.value);
    }
    if (memoryBytes.present) {
      map['memory_bytes'] = Variable<int>(memoryBytes.value);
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
    return (StringBuffer('SolveRecordsCompanion(')
          ..write('id: $id, ')
          ..write('problemId: $problemId, ')
          ..write('problemKey: $problemKey, ')
          ..write('solvedAt: $solvedAt, ')
          ..write('firstAcceptedAt: $firstAcceptedAt, ')
          ..write('language: $language, ')
          ..write('code: $code, ')
          ..write('codeSource: $codeSource, ')
          ..write('codeLocallyEditedAt: $codeLocallyEditedAt, ')
          ..write('notes: $notes, ')
          ..write('sketch: $sketch, ')
          ..write('runtimeMs: $runtimeMs, ')
          ..write('memoryBytes: $memoryBytes, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GitHubPushStatesTable extends GitHubPushStates
    with TableInfo<$GitHubPushStatesTable, GitHubPushStateEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GitHubPushStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _solveRecordIdMeta =
      const VerificationMeta('solveRecordId');
  @override
  late final GeneratedColumn<String> solveRecordId = GeneratedColumn<String>(
      'solve_record_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lastPushedShaMeta =
      const VerificationMeta('lastPushedSha');
  @override
  late final GeneratedColumn<String> lastPushedSha = GeneratedColumn<String>(
      'last_pushed_sha', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastPushedContentHashMeta =
      const VerificationMeta('lastPushedContentHash');
  @override
  late final GeneratedColumn<String> lastPushedContentHash =
      GeneratedColumn<String>('last_pushed_content_hash', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastPushedAtMeta =
      const VerificationMeta('lastPushedAt');
  @override
  late final GeneratedColumn<DateTime> lastPushedAt = GeneratedColumn<DateTime>(
      'last_pushed_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        solveRecordId,
        lastPushedSha,
        lastPushedContentHash,
        lastPushedAt,
        status,
        lastError
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'github_push_state';
  @override
  VerificationContext validateIntegrity(
      Insertable<GitHubPushStateEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('solve_record_id')) {
      context.handle(
          _solveRecordIdMeta,
          solveRecordId.isAcceptableOrUnknown(
              data['solve_record_id']!, _solveRecordIdMeta));
    } else if (isInserting) {
      context.missing(_solveRecordIdMeta);
    }
    if (data.containsKey('last_pushed_sha')) {
      context.handle(
          _lastPushedShaMeta,
          lastPushedSha.isAcceptableOrUnknown(
              data['last_pushed_sha']!, _lastPushedShaMeta));
    }
    if (data.containsKey('last_pushed_content_hash')) {
      context.handle(
          _lastPushedContentHashMeta,
          lastPushedContentHash.isAcceptableOrUnknown(
              data['last_pushed_content_hash']!, _lastPushedContentHashMeta));
    }
    if (data.containsKey('last_pushed_at')) {
      context.handle(
          _lastPushedAtMeta,
          lastPushedAt.isAcceptableOrUnknown(
              data['last_pushed_at']!, _lastPushedAtMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {solveRecordId};
  @override
  GitHubPushStateEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GitHubPushStateEntry(
      solveRecordId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}solve_record_id'])!,
      lastPushedSha: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_pushed_sha']),
      lastPushedContentHash: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}last_pushed_content_hash']),
      lastPushedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_pushed_at']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
    );
  }

  @override
  $GitHubPushStatesTable createAlias(String alias) {
    return $GitHubPushStatesTable(attachedDatabase, alias);
  }
}

class GitHubPushStateEntry extends DataClass
    implements Insertable<GitHubPushStateEntry> {
  final String solveRecordId;
  final String? lastPushedSha;
  final String? lastPushedContentHash;
  final DateTime? lastPushedAt;
  final String status;
  final String? lastError;
  const GitHubPushStateEntry(
      {required this.solveRecordId,
      this.lastPushedSha,
      this.lastPushedContentHash,
      this.lastPushedAt,
      required this.status,
      this.lastError});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['solve_record_id'] = Variable<String>(solveRecordId);
    if (!nullToAbsent || lastPushedSha != null) {
      map['last_pushed_sha'] = Variable<String>(lastPushedSha);
    }
    if (!nullToAbsent || lastPushedContentHash != null) {
      map['last_pushed_content_hash'] = Variable<String>(lastPushedContentHash);
    }
    if (!nullToAbsent || lastPushedAt != null) {
      map['last_pushed_at'] = Variable<DateTime>(lastPushedAt);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  GitHubPushStatesCompanion toCompanion(bool nullToAbsent) {
    return GitHubPushStatesCompanion(
      solveRecordId: Value(solveRecordId),
      lastPushedSha: lastPushedSha == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPushedSha),
      lastPushedContentHash: lastPushedContentHash == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPushedContentHash),
      lastPushedAt: lastPushedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPushedAt),
      status: Value(status),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory GitHubPushStateEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GitHubPushStateEntry(
      solveRecordId: serializer.fromJson<String>(json['solveRecordId']),
      lastPushedSha: serializer.fromJson<String?>(json['lastPushedSha']),
      lastPushedContentHash:
          serializer.fromJson<String?>(json['lastPushedContentHash']),
      lastPushedAt: serializer.fromJson<DateTime?>(json['lastPushedAt']),
      status: serializer.fromJson<String>(json['status']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'solveRecordId': serializer.toJson<String>(solveRecordId),
      'lastPushedSha': serializer.toJson<String?>(lastPushedSha),
      'lastPushedContentHash':
          serializer.toJson<String?>(lastPushedContentHash),
      'lastPushedAt': serializer.toJson<DateTime?>(lastPushedAt),
      'status': serializer.toJson<String>(status),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  GitHubPushStateEntry copyWith(
          {String? solveRecordId,
          Value<String?> lastPushedSha = const Value.absent(),
          Value<String?> lastPushedContentHash = const Value.absent(),
          Value<DateTime?> lastPushedAt = const Value.absent(),
          String? status,
          Value<String?> lastError = const Value.absent()}) =>
      GitHubPushStateEntry(
        solveRecordId: solveRecordId ?? this.solveRecordId,
        lastPushedSha:
            lastPushedSha.present ? lastPushedSha.value : this.lastPushedSha,
        lastPushedContentHash: lastPushedContentHash.present
            ? lastPushedContentHash.value
            : this.lastPushedContentHash,
        lastPushedAt:
            lastPushedAt.present ? lastPushedAt.value : this.lastPushedAt,
        status: status ?? this.status,
        lastError: lastError.present ? lastError.value : this.lastError,
      );
  GitHubPushStateEntry copyWithCompanion(GitHubPushStatesCompanion data) {
    return GitHubPushStateEntry(
      solveRecordId: data.solveRecordId.present
          ? data.solveRecordId.value
          : this.solveRecordId,
      lastPushedSha: data.lastPushedSha.present
          ? data.lastPushedSha.value
          : this.lastPushedSha,
      lastPushedContentHash: data.lastPushedContentHash.present
          ? data.lastPushedContentHash.value
          : this.lastPushedContentHash,
      lastPushedAt: data.lastPushedAt.present
          ? data.lastPushedAt.value
          : this.lastPushedAt,
      status: data.status.present ? data.status.value : this.status,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GitHubPushStateEntry(')
          ..write('solveRecordId: $solveRecordId, ')
          ..write('lastPushedSha: $lastPushedSha, ')
          ..write('lastPushedContentHash: $lastPushedContentHash, ')
          ..write('lastPushedAt: $lastPushedAt, ')
          ..write('status: $status, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(solveRecordId, lastPushedSha,
      lastPushedContentHash, lastPushedAt, status, lastError);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GitHubPushStateEntry &&
          other.solveRecordId == this.solveRecordId &&
          other.lastPushedSha == this.lastPushedSha &&
          other.lastPushedContentHash == this.lastPushedContentHash &&
          other.lastPushedAt == this.lastPushedAt &&
          other.status == this.status &&
          other.lastError == this.lastError);
}

class GitHubPushStatesCompanion extends UpdateCompanion<GitHubPushStateEntry> {
  final Value<String> solveRecordId;
  final Value<String?> lastPushedSha;
  final Value<String?> lastPushedContentHash;
  final Value<DateTime?> lastPushedAt;
  final Value<String> status;
  final Value<String?> lastError;
  final Value<int> rowid;
  const GitHubPushStatesCompanion({
    this.solveRecordId = const Value.absent(),
    this.lastPushedSha = const Value.absent(),
    this.lastPushedContentHash = const Value.absent(),
    this.lastPushedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GitHubPushStatesCompanion.insert({
    required String solveRecordId,
    this.lastPushedSha = const Value.absent(),
    this.lastPushedContentHash = const Value.absent(),
    this.lastPushedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : solveRecordId = Value(solveRecordId);
  static Insertable<GitHubPushStateEntry> custom({
    Expression<String>? solveRecordId,
    Expression<String>? lastPushedSha,
    Expression<String>? lastPushedContentHash,
    Expression<DateTime>? lastPushedAt,
    Expression<String>? status,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (solveRecordId != null) 'solve_record_id': solveRecordId,
      if (lastPushedSha != null) 'last_pushed_sha': lastPushedSha,
      if (lastPushedContentHash != null)
        'last_pushed_content_hash': lastPushedContentHash,
      if (lastPushedAt != null) 'last_pushed_at': lastPushedAt,
      if (status != null) 'status': status,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GitHubPushStatesCompanion copyWith(
      {Value<String>? solveRecordId,
      Value<String?>? lastPushedSha,
      Value<String?>? lastPushedContentHash,
      Value<DateTime?>? lastPushedAt,
      Value<String>? status,
      Value<String?>? lastError,
      Value<int>? rowid}) {
    return GitHubPushStatesCompanion(
      solveRecordId: solveRecordId ?? this.solveRecordId,
      lastPushedSha: lastPushedSha ?? this.lastPushedSha,
      lastPushedContentHash:
          lastPushedContentHash ?? this.lastPushedContentHash,
      lastPushedAt: lastPushedAt ?? this.lastPushedAt,
      status: status ?? this.status,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (solveRecordId.present) {
      map['solve_record_id'] = Variable<String>(solveRecordId.value);
    }
    if (lastPushedSha.present) {
      map['last_pushed_sha'] = Variable<String>(lastPushedSha.value);
    }
    if (lastPushedContentHash.present) {
      map['last_pushed_content_hash'] =
          Variable<String>(lastPushedContentHash.value);
    }
    if (lastPushedAt.present) {
      map['last_pushed_at'] = Variable<DateTime>(lastPushedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GitHubPushStatesCompanion(')
          ..write('solveRecordId: $solveRecordId, ')
          ..write('lastPushedSha: $lastPushedSha, ')
          ..write('lastPushedContentHash: $lastPushedContentHash, ')
          ..write('lastPushedAt: $lastPushedAt, ')
          ..write('status: $status, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncStatesTable extends SyncStates
    with TableInfo<$SyncStatesTable, SyncStateEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lastAttemptAtMeta =
      const VerificationMeta('lastAttemptAt');
  @override
  late final GeneratedColumn<DateTime> lastAttemptAt =
      GeneratedColumn<DateTime>('last_attempt_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lastSuccessAtMeta =
      const VerificationMeta('lastSuccessAt');
  @override
  late final GeneratedColumn<DateTime> lastSuccessAt =
      GeneratedColumn<DateTime>('last_success_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _cursorMeta = const VerificationMeta('cursor');
  @override
  late final GeneratedColumn<String> cursor = GeneratedColumn<String>(
      'cursor', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('idle'));
  static const VerificationMeta _lastErrorClassMeta =
      const VerificationMeta('lastErrorClass');
  @override
  late final GeneratedColumn<String> lastErrorClass = GeneratedColumn<String>(
      'last_error_class', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastErrorMessageMeta =
      const VerificationMeta('lastErrorMessage');
  @override
  late final GeneratedColumn<String> lastErrorMessage = GeneratedColumn<String>(
      'last_error_message', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        source,
        lastAttemptAt,
        lastSuccessAt,
        cursor,
        status,
        lastErrorClass,
        lastErrorMessage
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(Insertable<SyncStateEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('last_attempt_at')) {
      context.handle(
          _lastAttemptAtMeta,
          lastAttemptAt.isAcceptableOrUnknown(
              data['last_attempt_at']!, _lastAttemptAtMeta));
    }
    if (data.containsKey('last_success_at')) {
      context.handle(
          _lastSuccessAtMeta,
          lastSuccessAt.isAcceptableOrUnknown(
              data['last_success_at']!, _lastSuccessAtMeta));
    }
    if (data.containsKey('cursor')) {
      context.handle(_cursorMeta,
          cursor.isAcceptableOrUnknown(data['cursor']!, _cursorMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('last_error_class')) {
      context.handle(
          _lastErrorClassMeta,
          lastErrorClass.isAcceptableOrUnknown(
              data['last_error_class']!, _lastErrorClassMeta));
    }
    if (data.containsKey('last_error_message')) {
      context.handle(
          _lastErrorMessageMeta,
          lastErrorMessage.isAcceptableOrUnknown(
              data['last_error_message']!, _lastErrorMessageMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {source};
  @override
  SyncStateEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateEntry(
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      lastAttemptAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_attempt_at']),
      lastSuccessAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_success_at']),
      cursor: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cursor']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      lastErrorClass: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}last_error_class']),
      lastErrorMessage: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}last_error_message']),
    );
  }

  @override
  $SyncStatesTable createAlias(String alias) {
    return $SyncStatesTable(attachedDatabase, alias);
  }
}

class SyncStateEntry extends DataClass implements Insertable<SyncStateEntry> {
  final String source;
  final DateTime? lastAttemptAt;
  final DateTime? lastSuccessAt;
  final String? cursor;
  final String status;
  final String? lastErrorClass;
  final String? lastErrorMessage;
  const SyncStateEntry(
      {required this.source,
      this.lastAttemptAt,
      this.lastSuccessAt,
      this.cursor,
      required this.status,
      this.lastErrorClass,
      this.lastErrorMessage});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || lastAttemptAt != null) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt);
    }
    if (!nullToAbsent || lastSuccessAt != null) {
      map['last_success_at'] = Variable<DateTime>(lastSuccessAt);
    }
    if (!nullToAbsent || cursor != null) {
      map['cursor'] = Variable<String>(cursor);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || lastErrorClass != null) {
      map['last_error_class'] = Variable<String>(lastErrorClass);
    }
    if (!nullToAbsent || lastErrorMessage != null) {
      map['last_error_message'] = Variable<String>(lastErrorMessage);
    }
    return map;
  }

  SyncStatesCompanion toCompanion(bool nullToAbsent) {
    return SyncStatesCompanion(
      source: Value(source),
      lastAttemptAt: lastAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAt),
      lastSuccessAt: lastSuccessAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSuccessAt),
      cursor:
          cursor == null && nullToAbsent ? const Value.absent() : Value(cursor),
      status: Value(status),
      lastErrorClass: lastErrorClass == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorClass),
      lastErrorMessage: lastErrorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorMessage),
    );
  }

  factory SyncStateEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateEntry(
      source: serializer.fromJson<String>(json['source']),
      lastAttemptAt: serializer.fromJson<DateTime?>(json['lastAttemptAt']),
      lastSuccessAt: serializer.fromJson<DateTime?>(json['lastSuccessAt']),
      cursor: serializer.fromJson<String?>(json['cursor']),
      status: serializer.fromJson<String>(json['status']),
      lastErrorClass: serializer.fromJson<String?>(json['lastErrorClass']),
      lastErrorMessage: serializer.fromJson<String?>(json['lastErrorMessage']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'source': serializer.toJson<String>(source),
      'lastAttemptAt': serializer.toJson<DateTime?>(lastAttemptAt),
      'lastSuccessAt': serializer.toJson<DateTime?>(lastSuccessAt),
      'cursor': serializer.toJson<String?>(cursor),
      'status': serializer.toJson<String>(status),
      'lastErrorClass': serializer.toJson<String?>(lastErrorClass),
      'lastErrorMessage': serializer.toJson<String?>(lastErrorMessage),
    };
  }

  SyncStateEntry copyWith(
          {String? source,
          Value<DateTime?> lastAttemptAt = const Value.absent(),
          Value<DateTime?> lastSuccessAt = const Value.absent(),
          Value<String?> cursor = const Value.absent(),
          String? status,
          Value<String?> lastErrorClass = const Value.absent(),
          Value<String?> lastErrorMessage = const Value.absent()}) =>
      SyncStateEntry(
        source: source ?? this.source,
        lastAttemptAt:
            lastAttemptAt.present ? lastAttemptAt.value : this.lastAttemptAt,
        lastSuccessAt:
            lastSuccessAt.present ? lastSuccessAt.value : this.lastSuccessAt,
        cursor: cursor.present ? cursor.value : this.cursor,
        status: status ?? this.status,
        lastErrorClass:
            lastErrorClass.present ? lastErrorClass.value : this.lastErrorClass,
        lastErrorMessage: lastErrorMessage.present
            ? lastErrorMessage.value
            : this.lastErrorMessage,
      );
  SyncStateEntry copyWithCompanion(SyncStatesCompanion data) {
    return SyncStateEntry(
      source: data.source.present ? data.source.value : this.source,
      lastAttemptAt: data.lastAttemptAt.present
          ? data.lastAttemptAt.value
          : this.lastAttemptAt,
      lastSuccessAt: data.lastSuccessAt.present
          ? data.lastSuccessAt.value
          : this.lastSuccessAt,
      cursor: data.cursor.present ? data.cursor.value : this.cursor,
      status: data.status.present ? data.status.value : this.status,
      lastErrorClass: data.lastErrorClass.present
          ? data.lastErrorClass.value
          : this.lastErrorClass,
      lastErrorMessage: data.lastErrorMessage.present
          ? data.lastErrorMessage.value
          : this.lastErrorMessage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateEntry(')
          ..write('source: $source, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('lastSuccessAt: $lastSuccessAt, ')
          ..write('cursor: $cursor, ')
          ..write('status: $status, ')
          ..write('lastErrorClass: $lastErrorClass, ')
          ..write('lastErrorMessage: $lastErrorMessage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(source, lastAttemptAt, lastSuccessAt, cursor,
      status, lastErrorClass, lastErrorMessage);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateEntry &&
          other.source == this.source &&
          other.lastAttemptAt == this.lastAttemptAt &&
          other.lastSuccessAt == this.lastSuccessAt &&
          other.cursor == this.cursor &&
          other.status == this.status &&
          other.lastErrorClass == this.lastErrorClass &&
          other.lastErrorMessage == this.lastErrorMessage);
}

class SyncStatesCompanion extends UpdateCompanion<SyncStateEntry> {
  final Value<String> source;
  final Value<DateTime?> lastAttemptAt;
  final Value<DateTime?> lastSuccessAt;
  final Value<String?> cursor;
  final Value<String> status;
  final Value<String?> lastErrorClass;
  final Value<String?> lastErrorMessage;
  final Value<int> rowid;
  const SyncStatesCompanion({
    this.source = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.lastSuccessAt = const Value.absent(),
    this.cursor = const Value.absent(),
    this.status = const Value.absent(),
    this.lastErrorClass = const Value.absent(),
    this.lastErrorMessage = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStatesCompanion.insert({
    required String source,
    this.lastAttemptAt = const Value.absent(),
    this.lastSuccessAt = const Value.absent(),
    this.cursor = const Value.absent(),
    this.status = const Value.absent(),
    this.lastErrorClass = const Value.absent(),
    this.lastErrorMessage = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : source = Value(source);
  static Insertable<SyncStateEntry> custom({
    Expression<String>? source,
    Expression<DateTime>? lastAttemptAt,
    Expression<DateTime>? lastSuccessAt,
    Expression<String>? cursor,
    Expression<String>? status,
    Expression<String>? lastErrorClass,
    Expression<String>? lastErrorMessage,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (source != null) 'source': source,
      if (lastAttemptAt != null) 'last_attempt_at': lastAttemptAt,
      if (lastSuccessAt != null) 'last_success_at': lastSuccessAt,
      if (cursor != null) 'cursor': cursor,
      if (status != null) 'status': status,
      if (lastErrorClass != null) 'last_error_class': lastErrorClass,
      if (lastErrorMessage != null) 'last_error_message': lastErrorMessage,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStatesCompanion copyWith(
      {Value<String>? source,
      Value<DateTime?>? lastAttemptAt,
      Value<DateTime?>? lastSuccessAt,
      Value<String?>? cursor,
      Value<String>? status,
      Value<String?>? lastErrorClass,
      Value<String?>? lastErrorMessage,
      Value<int>? rowid}) {
    return SyncStatesCompanion(
      source: source ?? this.source,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      lastSuccessAt: lastSuccessAt ?? this.lastSuccessAt,
      cursor: cursor ?? this.cursor,
      status: status ?? this.status,
      lastErrorClass: lastErrorClass ?? this.lastErrorClass,
      lastErrorMessage: lastErrorMessage ?? this.lastErrorMessage,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (lastAttemptAt.present) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt.value);
    }
    if (lastSuccessAt.present) {
      map['last_success_at'] = Variable<DateTime>(lastSuccessAt.value);
    }
    if (cursor.present) {
      map['cursor'] = Variable<String>(cursor.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (lastErrorClass.present) {
      map['last_error_class'] = Variable<String>(lastErrorClass.value);
    }
    if (lastErrorMessage.present) {
      map['last_error_message'] = Variable<String>(lastErrorMessage.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStatesCompanion(')
          ..write('source: $source, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('lastSuccessAt: $lastSuccessAt, ')
          ..write('cursor: $cursor, ')
          ..write('status: $status, ')
          ..write('lastErrorClass: $lastErrorClass, ')
          ..write('lastErrorMessage: $lastErrorMessage, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RetryQueueEntriesTable extends RetryQueueEntries
    with TableInfo<$RetryQueueEntriesTable, RetryQueueEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RetryQueueEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _taskTypeMeta =
      const VerificationMeta('taskType');
  @override
  late final GeneratedColumn<String> taskType = GeneratedColumn<String>(
      'task_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _attemptsMeta =
      const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
      'attempts', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _nextRetryAtMeta =
      const VerificationMeta('nextRetryAt');
  @override
  late final GeneratedColumn<DateTime> nextRetryAt = GeneratedColumn<DateTime>(
      'next_retry_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _lastErrorClassMeta =
      const VerificationMeta('lastErrorClass');
  @override
  late final GeneratedColumn<String> lastErrorClass = GeneratedColumn<String>(
      'last_error_class', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        taskType,
        payloadJson,
        attempts,
        nextRetryAt,
        lastErrorClass,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'retry_queue';
  @override
  VerificationContext validateIntegrity(Insertable<RetryQueueEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('task_type')) {
      context.handle(_taskTypeMeta,
          taskType.isAcceptableOrUnknown(data['task_type']!, _taskTypeMeta));
    } else if (isInserting) {
      context.missing(_taskTypeMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta,
          attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('next_retry_at')) {
      context.handle(
          _nextRetryAtMeta,
          nextRetryAt.isAcceptableOrUnknown(
              data['next_retry_at']!, _nextRetryAtMeta));
    } else if (isInserting) {
      context.missing(_nextRetryAtMeta);
    }
    if (data.containsKey('last_error_class')) {
      context.handle(
          _lastErrorClassMeta,
          lastErrorClass.isAcceptableOrUnknown(
              data['last_error_class']!, _lastErrorClassMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RetryQueueEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RetryQueueEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      taskType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}task_type'])!,
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      attempts: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      nextRetryAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}next_retry_at'])!,
      lastErrorClass: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}last_error_class']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $RetryQueueEntriesTable createAlias(String alias) {
    return $RetryQueueEntriesTable(attachedDatabase, alias);
  }
}

class RetryQueueEntry extends DataClass implements Insertable<RetryQueueEntry> {
  final String id;
  final String taskType;
  final String payloadJson;
  final int attempts;
  final DateTime nextRetryAt;
  final String? lastErrorClass;
  final DateTime createdAt;
  const RetryQueueEntry(
      {required this.id,
      required this.taskType,
      required this.payloadJson,
      required this.attempts,
      required this.nextRetryAt,
      this.lastErrorClass,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['task_type'] = Variable<String>(taskType);
    map['payload_json'] = Variable<String>(payloadJson);
    map['attempts'] = Variable<int>(attempts);
    map['next_retry_at'] = Variable<DateTime>(nextRetryAt);
    if (!nullToAbsent || lastErrorClass != null) {
      map['last_error_class'] = Variable<String>(lastErrorClass);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RetryQueueEntriesCompanion toCompanion(bool nullToAbsent) {
    return RetryQueueEntriesCompanion(
      id: Value(id),
      taskType: Value(taskType),
      payloadJson: Value(payloadJson),
      attempts: Value(attempts),
      nextRetryAt: Value(nextRetryAt),
      lastErrorClass: lastErrorClass == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorClass),
      createdAt: Value(createdAt),
    );
  }

  factory RetryQueueEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RetryQueueEntry(
      id: serializer.fromJson<String>(json['id']),
      taskType: serializer.fromJson<String>(json['taskType']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextRetryAt: serializer.fromJson<DateTime>(json['nextRetryAt']),
      lastErrorClass: serializer.fromJson<String?>(json['lastErrorClass']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'taskType': serializer.toJson<String>(taskType),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'attempts': serializer.toJson<int>(attempts),
      'nextRetryAt': serializer.toJson<DateTime>(nextRetryAt),
      'lastErrorClass': serializer.toJson<String?>(lastErrorClass),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  RetryQueueEntry copyWith(
          {String? id,
          String? taskType,
          String? payloadJson,
          int? attempts,
          DateTime? nextRetryAt,
          Value<String?> lastErrorClass = const Value.absent(),
          DateTime? createdAt}) =>
      RetryQueueEntry(
        id: id ?? this.id,
        taskType: taskType ?? this.taskType,
        payloadJson: payloadJson ?? this.payloadJson,
        attempts: attempts ?? this.attempts,
        nextRetryAt: nextRetryAt ?? this.nextRetryAt,
        lastErrorClass:
            lastErrorClass.present ? lastErrorClass.value : this.lastErrorClass,
        createdAt: createdAt ?? this.createdAt,
      );
  RetryQueueEntry copyWithCompanion(RetryQueueEntriesCompanion data) {
    return RetryQueueEntry(
      id: data.id.present ? data.id.value : this.id,
      taskType: data.taskType.present ? data.taskType.value : this.taskType,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextRetryAt:
          data.nextRetryAt.present ? data.nextRetryAt.value : this.nextRetryAt,
      lastErrorClass: data.lastErrorClass.present
          ? data.lastErrorClass.value
          : this.lastErrorClass,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RetryQueueEntry(')
          ..write('id: $id, ')
          ..write('taskType: $taskType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('attempts: $attempts, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastErrorClass: $lastErrorClass, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, taskType, payloadJson, attempts,
      nextRetryAt, lastErrorClass, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RetryQueueEntry &&
          other.id == this.id &&
          other.taskType == this.taskType &&
          other.payloadJson == this.payloadJson &&
          other.attempts == this.attempts &&
          other.nextRetryAt == this.nextRetryAt &&
          other.lastErrorClass == this.lastErrorClass &&
          other.createdAt == this.createdAt);
}

class RetryQueueEntriesCompanion extends UpdateCompanion<RetryQueueEntry> {
  final Value<String> id;
  final Value<String> taskType;
  final Value<String> payloadJson;
  final Value<int> attempts;
  final Value<DateTime> nextRetryAt;
  final Value<String?> lastErrorClass;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const RetryQueueEntriesCompanion({
    this.id = const Value.absent(),
    this.taskType = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.lastErrorClass = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RetryQueueEntriesCompanion.insert({
    required String id,
    required String taskType,
    required String payloadJson,
    this.attempts = const Value.absent(),
    required DateTime nextRetryAt,
    this.lastErrorClass = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        taskType = Value(taskType),
        payloadJson = Value(payloadJson),
        nextRetryAt = Value(nextRetryAt);
  static Insertable<RetryQueueEntry> custom({
    Expression<String>? id,
    Expression<String>? taskType,
    Expression<String>? payloadJson,
    Expression<int>? attempts,
    Expression<DateTime>? nextRetryAt,
    Expression<String>? lastErrorClass,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (taskType != null) 'task_type': taskType,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (attempts != null) 'attempts': attempts,
      if (nextRetryAt != null) 'next_retry_at': nextRetryAt,
      if (lastErrorClass != null) 'last_error_class': lastErrorClass,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RetryQueueEntriesCompanion copyWith(
      {Value<String>? id,
      Value<String>? taskType,
      Value<String>? payloadJson,
      Value<int>? attempts,
      Value<DateTime>? nextRetryAt,
      Value<String?>? lastErrorClass,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return RetryQueueEntriesCompanion(
      id: id ?? this.id,
      taskType: taskType ?? this.taskType,
      payloadJson: payloadJson ?? this.payloadJson,
      attempts: attempts ?? this.attempts,
      nextRetryAt: nextRetryAt ?? this.nextRetryAt,
      lastErrorClass: lastErrorClass ?? this.lastErrorClass,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (taskType.present) {
      map['task_type'] = Variable<String>(taskType.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextRetryAt.present) {
      map['next_retry_at'] = Variable<DateTime>(nextRetryAt.value);
    }
    if (lastErrorClass.present) {
      map['last_error_class'] = Variable<String>(lastErrorClass.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RetryQueueEntriesCompanion(')
          ..write('id: $id, ')
          ..write('taskType: $taskType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('attempts: $attempts, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastErrorClass: $lastErrorClass, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProblemCatalogItemsTable extends ProblemCatalogItems
    with TableInfo<$ProblemCatalogItemsTable, ProblemCatalogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProblemCatalogItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
      'slug', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _platformMeta =
      const VerificationMeta('platform');
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
      'platform', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('LeetCode'));
  static const VerificationMeta _frontendIdMeta =
      const VerificationMeta('frontendId');
  @override
  late final GeneratedColumn<String> frontendId = GeneratedColumn<String>(
      'frontend_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _difficultyMeta =
      const VerificationMeta('difficulty');
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
      'difficulty', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Medium'));
  static const VerificationMeta _topicsJsonMeta =
      const VerificationMeta('topicsJson');
  @override
  late final GeneratedColumn<String> topicsJson = GeneratedColumn<String>(
      'topics_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
      'url', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cachedAtMeta =
      const VerificationMeta('cachedAt');
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
      'cached_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        slug,
        platform,
        frontendId,
        title,
        difficulty,
        topicsJson,
        url,
        cachedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'problem_catalog';
  @override
  VerificationContext validateIntegrity(
      Insertable<ProblemCatalogEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('slug')) {
      context.handle(
          _slugMeta, slug.isAcceptableOrUnknown(data['slug']!, _slugMeta));
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('platform')) {
      context.handle(_platformMeta,
          platform.isAcceptableOrUnknown(data['platform']!, _platformMeta));
    }
    if (data.containsKey('frontend_id')) {
      context.handle(
          _frontendIdMeta,
          frontendId.isAcceptableOrUnknown(
              data['frontend_id']!, _frontendIdMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
          _difficultyMeta,
          difficulty.isAcceptableOrUnknown(
              data['difficulty']!, _difficultyMeta));
    }
    if (data.containsKey('topics_json')) {
      context.handle(
          _topicsJsonMeta,
          topicsJson.isAcceptableOrUnknown(
              data['topics_json']!, _topicsJsonMeta));
    }
    if (data.containsKey('url')) {
      context.handle(
          _urlMeta, url.isAcceptableOrUnknown(data['url']!, _urlMeta));
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(_cachedAtMeta,
          cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta));
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {slug};
  @override
  ProblemCatalogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProblemCatalogEntry(
      slug: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}slug'])!,
      platform: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}platform'])!,
      frontendId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}frontend_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      difficulty: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}difficulty'])!,
      topicsJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}topics_json'])!,
      url: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}url'])!,
      cachedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}cached_at'])!,
    );
  }

  @override
  $ProblemCatalogItemsTable createAlias(String alias) {
    return $ProblemCatalogItemsTable(attachedDatabase, alias);
  }
}

class ProblemCatalogEntry extends DataClass
    implements Insertable<ProblemCatalogEntry> {
  final String slug;
  final String platform;
  final String frontendId;
  final String title;
  final String difficulty;
  final String topicsJson;
  final String url;
  final DateTime cachedAt;
  const ProblemCatalogEntry(
      {required this.slug,
      required this.platform,
      required this.frontendId,
      required this.title,
      required this.difficulty,
      required this.topicsJson,
      required this.url,
      required this.cachedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['slug'] = Variable<String>(slug);
    map['platform'] = Variable<String>(platform);
    map['frontend_id'] = Variable<String>(frontendId);
    map['title'] = Variable<String>(title);
    map['difficulty'] = Variable<String>(difficulty);
    map['topics_json'] = Variable<String>(topicsJson);
    map['url'] = Variable<String>(url);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  ProblemCatalogItemsCompanion toCompanion(bool nullToAbsent) {
    return ProblemCatalogItemsCompanion(
      slug: Value(slug),
      platform: Value(platform),
      frontendId: Value(frontendId),
      title: Value(title),
      difficulty: Value(difficulty),
      topicsJson: Value(topicsJson),
      url: Value(url),
      cachedAt: Value(cachedAt),
    );
  }

  factory ProblemCatalogEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProblemCatalogEntry(
      slug: serializer.fromJson<String>(json['slug']),
      platform: serializer.fromJson<String>(json['platform']),
      frontendId: serializer.fromJson<String>(json['frontendId']),
      title: serializer.fromJson<String>(json['title']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      topicsJson: serializer.fromJson<String>(json['topicsJson']),
      url: serializer.fromJson<String>(json['url']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'slug': serializer.toJson<String>(slug),
      'platform': serializer.toJson<String>(platform),
      'frontendId': serializer.toJson<String>(frontendId),
      'title': serializer.toJson<String>(title),
      'difficulty': serializer.toJson<String>(difficulty),
      'topicsJson': serializer.toJson<String>(topicsJson),
      'url': serializer.toJson<String>(url),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  ProblemCatalogEntry copyWith(
          {String? slug,
          String? platform,
          String? frontendId,
          String? title,
          String? difficulty,
          String? topicsJson,
          String? url,
          DateTime? cachedAt}) =>
      ProblemCatalogEntry(
        slug: slug ?? this.slug,
        platform: platform ?? this.platform,
        frontendId: frontendId ?? this.frontendId,
        title: title ?? this.title,
        difficulty: difficulty ?? this.difficulty,
        topicsJson: topicsJson ?? this.topicsJson,
        url: url ?? this.url,
        cachedAt: cachedAt ?? this.cachedAt,
      );
  ProblemCatalogEntry copyWithCompanion(ProblemCatalogItemsCompanion data) {
    return ProblemCatalogEntry(
      slug: data.slug.present ? data.slug.value : this.slug,
      platform: data.platform.present ? data.platform.value : this.platform,
      frontendId:
          data.frontendId.present ? data.frontendId.value : this.frontendId,
      title: data.title.present ? data.title.value : this.title,
      difficulty:
          data.difficulty.present ? data.difficulty.value : this.difficulty,
      topicsJson:
          data.topicsJson.present ? data.topicsJson.value : this.topicsJson,
      url: data.url.present ? data.url.value : this.url,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProblemCatalogEntry(')
          ..write('slug: $slug, ')
          ..write('platform: $platform, ')
          ..write('frontendId: $frontendId, ')
          ..write('title: $title, ')
          ..write('difficulty: $difficulty, ')
          ..write('topicsJson: $topicsJson, ')
          ..write('url: $url, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      slug, platform, frontendId, title, difficulty, topicsJson, url, cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProblemCatalogEntry &&
          other.slug == this.slug &&
          other.platform == this.platform &&
          other.frontendId == this.frontendId &&
          other.title == this.title &&
          other.difficulty == this.difficulty &&
          other.topicsJson == this.topicsJson &&
          other.url == this.url &&
          other.cachedAt == this.cachedAt);
}

class ProblemCatalogItemsCompanion
    extends UpdateCompanion<ProblemCatalogEntry> {
  final Value<String> slug;
  final Value<String> platform;
  final Value<String> frontendId;
  final Value<String> title;
  final Value<String> difficulty;
  final Value<String> topicsJson;
  final Value<String> url;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const ProblemCatalogItemsCompanion({
    this.slug = const Value.absent(),
    this.platform = const Value.absent(),
    this.frontendId = const Value.absent(),
    this.title = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.topicsJson = const Value.absent(),
    this.url = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProblemCatalogItemsCompanion.insert({
    required String slug,
    this.platform = const Value.absent(),
    this.frontendId = const Value.absent(),
    required String title,
    this.difficulty = const Value.absent(),
    this.topicsJson = const Value.absent(),
    required String url,
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  })  : slug = Value(slug),
        title = Value(title),
        url = Value(url),
        cachedAt = Value(cachedAt);
  static Insertable<ProblemCatalogEntry> custom({
    Expression<String>? slug,
    Expression<String>? platform,
    Expression<String>? frontendId,
    Expression<String>? title,
    Expression<String>? difficulty,
    Expression<String>? topicsJson,
    Expression<String>? url,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (slug != null) 'slug': slug,
      if (platform != null) 'platform': platform,
      if (frontendId != null) 'frontend_id': frontendId,
      if (title != null) 'title': title,
      if (difficulty != null) 'difficulty': difficulty,
      if (topicsJson != null) 'topics_json': topicsJson,
      if (url != null) 'url': url,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProblemCatalogItemsCompanion copyWith(
      {Value<String>? slug,
      Value<String>? platform,
      Value<String>? frontendId,
      Value<String>? title,
      Value<String>? difficulty,
      Value<String>? topicsJson,
      Value<String>? url,
      Value<DateTime>? cachedAt,
      Value<int>? rowid}) {
    return ProblemCatalogItemsCompanion(
      slug: slug ?? this.slug,
      platform: platform ?? this.platform,
      frontendId: frontendId ?? this.frontendId,
      title: title ?? this.title,
      difficulty: difficulty ?? this.difficulty,
      topicsJson: topicsJson ?? this.topicsJson,
      url: url ?? this.url,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    if (frontendId.present) {
      map['frontend_id'] = Variable<String>(frontendId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (topicsJson.present) {
      map['topics_json'] = Variable<String>(topicsJson.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProblemCatalogItemsCompanion(')
          ..write('slug: $slug, ')
          ..write('platform: $platform, ')
          ..write('frontendId: $frontendId, ')
          ..write('title: $title, ')
          ..write('difficulty: $difficulty, ')
          ..write('topicsJson: $topicsJson, ')
          ..write('url: $url, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecommendationHistoriesTable extends RecommendationHistories
    with TableInfo<$RecommendationHistoriesTable, RecommendationHistoryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecommendationHistoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateKeyMeta =
      const VerificationMeta('dateKey');
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
      'date_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _platformMeta =
      const VerificationMeta('platform');
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
      'platform', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('LeetCode'));
  static const VerificationMeta _problemSlugMeta =
      const VerificationMeta('problemSlug');
  @override
  late final GeneratedColumn<String> problemSlug = GeneratedColumn<String>(
      'problem_slug', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
      'action', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
      'reason', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
      'score', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, dateKey, platform, problemSlug, action, reason, score, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recommendation_history';
  @override
  VerificationContext validateIntegrity(
      Insertable<RecommendationHistoryEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date_key')) {
      context.handle(_dateKeyMeta,
          dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta));
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('platform')) {
      context.handle(_platformMeta,
          platform.isAcceptableOrUnknown(data['platform']!, _platformMeta));
    }
    if (data.containsKey('problem_slug')) {
      context.handle(
          _problemSlugMeta,
          problemSlug.isAcceptableOrUnknown(
              data['problem_slug']!, _problemSlugMeta));
    } else if (isInserting) {
      context.missing(_problemSlugMeta);
    }
    if (data.containsKey('action')) {
      context.handle(_actionMeta,
          action.isAcceptableOrUnknown(data['action']!, _actionMeta));
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(_reasonMeta,
          reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta));
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
          _scoreMeta, score.isAcceptableOrUnknown(data['score']!, _scoreMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecommendationHistoryEntry map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecommendationHistoryEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      dateKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date_key'])!,
      platform: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}platform'])!,
      problemSlug: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}problem_slug'])!,
      action: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}action'])!,
      reason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reason'])!,
      score: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}score'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $RecommendationHistoriesTable createAlias(String alias) {
    return $RecommendationHistoriesTable(attachedDatabase, alias);
  }
}

class RecommendationHistoryEntry extends DataClass
    implements Insertable<RecommendationHistoryEntry> {
  final String id;
  final String dateKey;
  final String platform;
  final String problemSlug;
  final String action;
  final String reason;
  final double score;
  final DateTime createdAt;
  const RecommendationHistoryEntry(
      {required this.id,
      required this.dateKey,
      required this.platform,
      required this.problemSlug,
      required this.action,
      required this.reason,
      required this.score,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date_key'] = Variable<String>(dateKey);
    map['platform'] = Variable<String>(platform);
    map['problem_slug'] = Variable<String>(problemSlug);
    map['action'] = Variable<String>(action);
    map['reason'] = Variable<String>(reason);
    map['score'] = Variable<double>(score);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RecommendationHistoriesCompanion toCompanion(bool nullToAbsent) {
    return RecommendationHistoriesCompanion(
      id: Value(id),
      dateKey: Value(dateKey),
      platform: Value(platform),
      problemSlug: Value(problemSlug),
      action: Value(action),
      reason: Value(reason),
      score: Value(score),
      createdAt: Value(createdAt),
    );
  }

  factory RecommendationHistoryEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecommendationHistoryEntry(
      id: serializer.fromJson<String>(json['id']),
      dateKey: serializer.fromJson<String>(json['dateKey']),
      platform: serializer.fromJson<String>(json['platform']),
      problemSlug: serializer.fromJson<String>(json['problemSlug']),
      action: serializer.fromJson<String>(json['action']),
      reason: serializer.fromJson<String>(json['reason']),
      score: serializer.fromJson<double>(json['score']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dateKey': serializer.toJson<String>(dateKey),
      'platform': serializer.toJson<String>(platform),
      'problemSlug': serializer.toJson<String>(problemSlug),
      'action': serializer.toJson<String>(action),
      'reason': serializer.toJson<String>(reason),
      'score': serializer.toJson<double>(score),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  RecommendationHistoryEntry copyWith(
          {String? id,
          String? dateKey,
          String? platform,
          String? problemSlug,
          String? action,
          String? reason,
          double? score,
          DateTime? createdAt}) =>
      RecommendationHistoryEntry(
        id: id ?? this.id,
        dateKey: dateKey ?? this.dateKey,
        platform: platform ?? this.platform,
        problemSlug: problemSlug ?? this.problemSlug,
        action: action ?? this.action,
        reason: reason ?? this.reason,
        score: score ?? this.score,
        createdAt: createdAt ?? this.createdAt,
      );
  RecommendationHistoryEntry copyWithCompanion(
      RecommendationHistoriesCompanion data) {
    return RecommendationHistoryEntry(
      id: data.id.present ? data.id.value : this.id,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      platform: data.platform.present ? data.platform.value : this.platform,
      problemSlug:
          data.problemSlug.present ? data.problemSlug.value : this.problemSlug,
      action: data.action.present ? data.action.value : this.action,
      reason: data.reason.present ? data.reason.value : this.reason,
      score: data.score.present ? data.score.value : this.score,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecommendationHistoryEntry(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('platform: $platform, ')
          ..write('problemSlug: $problemSlug, ')
          ..write('action: $action, ')
          ..write('reason: $reason, ')
          ..write('score: $score, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, dateKey, platform, problemSlug, action, reason, score, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecommendationHistoryEntry &&
          other.id == this.id &&
          other.dateKey == this.dateKey &&
          other.platform == this.platform &&
          other.problemSlug == this.problemSlug &&
          other.action == this.action &&
          other.reason == this.reason &&
          other.score == this.score &&
          other.createdAt == this.createdAt);
}

class RecommendationHistoriesCompanion
    extends UpdateCompanion<RecommendationHistoryEntry> {
  final Value<String> id;
  final Value<String> dateKey;
  final Value<String> platform;
  final Value<String> problemSlug;
  final Value<String> action;
  final Value<String> reason;
  final Value<double> score;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const RecommendationHistoriesCompanion({
    this.id = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.platform = const Value.absent(),
    this.problemSlug = const Value.absent(),
    this.action = const Value.absent(),
    this.reason = const Value.absent(),
    this.score = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecommendationHistoriesCompanion.insert({
    required String id,
    required String dateKey,
    this.platform = const Value.absent(),
    required String problemSlug,
    required String action,
    required String reason,
    this.score = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        dateKey = Value(dateKey),
        problemSlug = Value(problemSlug),
        action = Value(action),
        reason = Value(reason);
  static Insertable<RecommendationHistoryEntry> custom({
    Expression<String>? id,
    Expression<String>? dateKey,
    Expression<String>? platform,
    Expression<String>? problemSlug,
    Expression<String>? action,
    Expression<String>? reason,
    Expression<double>? score,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dateKey != null) 'date_key': dateKey,
      if (platform != null) 'platform': platform,
      if (problemSlug != null) 'problem_slug': problemSlug,
      if (action != null) 'action': action,
      if (reason != null) 'reason': reason,
      if (score != null) 'score': score,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecommendationHistoriesCompanion copyWith(
      {Value<String>? id,
      Value<String>? dateKey,
      Value<String>? platform,
      Value<String>? problemSlug,
      Value<String>? action,
      Value<String>? reason,
      Value<double>? score,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return RecommendationHistoriesCompanion(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      platform: platform ?? this.platform,
      problemSlug: problemSlug ?? this.problemSlug,
      action: action ?? this.action,
      reason: reason ?? this.reason,
      score: score ?? this.score,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    if (problemSlug.present) {
      map['problem_slug'] = Variable<String>(problemSlug.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecommendationHistoriesCompanion(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('platform: $platform, ')
          ..write('problemSlug: $problemSlug, ')
          ..write('action: $action, ')
          ..write('reason: $reason, ')
          ..write('score: $score, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserPreferencesTable extends UserPreferences
    with TableInfo<$UserPreferencesTable, UserPreferenceEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_preferences';
  @override
  VerificationContext validateIntegrity(
      Insertable<UserPreferenceEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  UserPreferenceEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserPreferenceEntry(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $UserPreferencesTable createAlias(String alias) {
    return $UserPreferencesTable(attachedDatabase, alias);
  }
}

class UserPreferenceEntry extends DataClass
    implements Insertable<UserPreferenceEntry> {
  final String key;
  final String value;
  final DateTime updatedAt;
  const UserPreferenceEntry(
      {required this.key, required this.value, required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserPreferencesCompanion toCompanion(bool nullToAbsent) {
    return UserPreferencesCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserPreferenceEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserPreferenceEntry(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserPreferenceEntry copyWith(
          {String? key, String? value, DateTime? updatedAt}) =>
      UserPreferenceEntry(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  UserPreferenceEntry copyWithCompanion(UserPreferencesCompanion data) {
    return UserPreferenceEntry(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserPreferenceEntry(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserPreferenceEntry &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class UserPreferencesCompanion extends UpdateCompanion<UserPreferenceEntry> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const UserPreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserPreferencesCompanion.insert({
    required String key,
    required String value,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        value = Value(value);
  static Insertable<UserPreferenceEntry> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserPreferencesCompanion copyWith(
      {Value<String>? key,
      Value<String>? value,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return UserPreferencesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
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
    return (StringBuffer('UserPreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StonesOwnedTable extends StonesOwned
    with TableInfo<$StonesOwnedTable, StoneOwnedEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StonesOwnedTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _stoneIdMeta =
      const VerificationMeta('stoneId');
  @override
  late final GeneratedColumn<String> stoneId = GeneratedColumn<String>(
      'stone_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _stageMeta = const VerificationMeta('stage');
  @override
  late final GeneratedColumn<int> stage = GeneratedColumn<int>(
      'stage', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _unlockedAtMeta =
      const VerificationMeta('unlockedAt');
  @override
  late final GeneratedColumn<int> unlockedAt = GeneratedColumn<int>(
      'unlocked_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _animationPlayedMeta =
      const VerificationMeta('animationPlayed');
  @override
  late final GeneratedColumn<int> animationPlayed = GeneratedColumn<int>(
      'animation_played', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns =>
      [stoneId, stage, unlockedAt, animationPlayed];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stones_owned';
  @override
  VerificationContext validateIntegrity(Insertable<StoneOwnedEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('stone_id')) {
      context.handle(_stoneIdMeta,
          stoneId.isAcceptableOrUnknown(data['stone_id']!, _stoneIdMeta));
    } else if (isInserting) {
      context.missing(_stoneIdMeta);
    }
    if (data.containsKey('stage')) {
      context.handle(
          _stageMeta, stage.isAcceptableOrUnknown(data['stage']!, _stageMeta));
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
          _unlockedAtMeta,
          unlockedAt.isAcceptableOrUnknown(
              data['unlocked_at']!, _unlockedAtMeta));
    }
    if (data.containsKey('animation_played')) {
      context.handle(
          _animationPlayedMeta,
          animationPlayed.isAcceptableOrUnknown(
              data['animation_played']!, _animationPlayedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {stoneId};
  @override
  StoneOwnedEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoneOwnedEntry(
      stoneId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}stone_id'])!,
      stage: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}stage'])!,
      unlockedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}unlocked_at']),
      animationPlayed: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}animation_played'])!,
    );
  }

  @override
  $StonesOwnedTable createAlias(String alias) {
    return $StonesOwnedTable(attachedDatabase, alias);
  }
}

class StoneOwnedEntry extends DataClass implements Insertable<StoneOwnedEntry> {
  final String stoneId;
  final int stage;
  final int? unlockedAt;
  final int animationPlayed;
  const StoneOwnedEntry(
      {required this.stoneId,
      required this.stage,
      this.unlockedAt,
      required this.animationPlayed});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['stone_id'] = Variable<String>(stoneId);
    map['stage'] = Variable<int>(stage);
    if (!nullToAbsent || unlockedAt != null) {
      map['unlocked_at'] = Variable<int>(unlockedAt);
    }
    map['animation_played'] = Variable<int>(animationPlayed);
    return map;
  }

  StonesOwnedCompanion toCompanion(bool nullToAbsent) {
    return StonesOwnedCompanion(
      stoneId: Value(stoneId),
      stage: Value(stage),
      unlockedAt: unlockedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(unlockedAt),
      animationPlayed: Value(animationPlayed),
    );
  }

  factory StoneOwnedEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoneOwnedEntry(
      stoneId: serializer.fromJson<String>(json['stoneId']),
      stage: serializer.fromJson<int>(json['stage']),
      unlockedAt: serializer.fromJson<int?>(json['unlockedAt']),
      animationPlayed: serializer.fromJson<int>(json['animationPlayed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'stoneId': serializer.toJson<String>(stoneId),
      'stage': serializer.toJson<int>(stage),
      'unlockedAt': serializer.toJson<int?>(unlockedAt),
      'animationPlayed': serializer.toJson<int>(animationPlayed),
    };
  }

  StoneOwnedEntry copyWith(
          {String? stoneId,
          int? stage,
          Value<int?> unlockedAt = const Value.absent(),
          int? animationPlayed}) =>
      StoneOwnedEntry(
        stoneId: stoneId ?? this.stoneId,
        stage: stage ?? this.stage,
        unlockedAt: unlockedAt.present ? unlockedAt.value : this.unlockedAt,
        animationPlayed: animationPlayed ?? this.animationPlayed,
      );
  StoneOwnedEntry copyWithCompanion(StonesOwnedCompanion data) {
    return StoneOwnedEntry(
      stoneId: data.stoneId.present ? data.stoneId.value : this.stoneId,
      stage: data.stage.present ? data.stage.value : this.stage,
      unlockedAt:
          data.unlockedAt.present ? data.unlockedAt.value : this.unlockedAt,
      animationPlayed: data.animationPlayed.present
          ? data.animationPlayed.value
          : this.animationPlayed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoneOwnedEntry(')
          ..write('stoneId: $stoneId, ')
          ..write('stage: $stage, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('animationPlayed: $animationPlayed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(stoneId, stage, unlockedAt, animationPlayed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoneOwnedEntry &&
          other.stoneId == this.stoneId &&
          other.stage == this.stage &&
          other.unlockedAt == this.unlockedAt &&
          other.animationPlayed == this.animationPlayed);
}

class StonesOwnedCompanion extends UpdateCompanion<StoneOwnedEntry> {
  final Value<String> stoneId;
  final Value<int> stage;
  final Value<int?> unlockedAt;
  final Value<int> animationPlayed;
  final Value<int> rowid;
  const StonesOwnedCompanion({
    this.stoneId = const Value.absent(),
    this.stage = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.animationPlayed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StonesOwnedCompanion.insert({
    required String stoneId,
    this.stage = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.animationPlayed = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : stoneId = Value(stoneId);
  static Insertable<StoneOwnedEntry> custom({
    Expression<String>? stoneId,
    Expression<int>? stage,
    Expression<int>? unlockedAt,
    Expression<int>? animationPlayed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (stoneId != null) 'stone_id': stoneId,
      if (stage != null) 'stage': stage,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (animationPlayed != null) 'animation_played': animationPlayed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StonesOwnedCompanion copyWith(
      {Value<String>? stoneId,
      Value<int>? stage,
      Value<int?>? unlockedAt,
      Value<int>? animationPlayed,
      Value<int>? rowid}) {
    return StonesOwnedCompanion(
      stoneId: stoneId ?? this.stoneId,
      stage: stage ?? this.stage,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      animationPlayed: animationPlayed ?? this.animationPlayed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (stoneId.present) {
      map['stone_id'] = Variable<String>(stoneId.value);
    }
    if (stage.present) {
      map['stage'] = Variable<int>(stage.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<int>(unlockedAt.value);
    }
    if (animationPlayed.present) {
      map['animation_played'] = Variable<int>(animationPlayed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StonesOwnedCompanion(')
          ..write('stoneId: $stoneId, ')
          ..write('stage: $stage, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('animationPlayed: $animationPlayed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StonesEquippedTable extends StonesEquipped
    with TableInfo<$StonesEquippedTable, StoneEquippedEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StonesEquippedTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _slotIdMeta = const VerificationMeta('slotId');
  @override
  late final GeneratedColumn<String> slotId = GeneratedColumn<String>(
      'slot_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _stoneIdMeta =
      const VerificationMeta('stoneId');
  @override
  late final GeneratedColumn<String> stoneId = GeneratedColumn<String>(
      'stone_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _equippedAtMeta =
      const VerificationMeta('equippedAt');
  @override
  late final GeneratedColumn<DateTime> equippedAt = GeneratedColumn<DateTime>(
      'equipped_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [slotId, stoneId, equippedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stones_equipped';
  @override
  VerificationContext validateIntegrity(Insertable<StoneEquippedEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('slot_id')) {
      context.handle(_slotIdMeta,
          slotId.isAcceptableOrUnknown(data['slot_id']!, _slotIdMeta));
    } else if (isInserting) {
      context.missing(_slotIdMeta);
    }
    if (data.containsKey('stone_id')) {
      context.handle(_stoneIdMeta,
          stoneId.isAcceptableOrUnknown(data['stone_id']!, _stoneIdMeta));
    } else if (isInserting) {
      context.missing(_stoneIdMeta);
    }
    if (data.containsKey('equipped_at')) {
      context.handle(
          _equippedAtMeta,
          equippedAt.isAcceptableOrUnknown(
              data['equipped_at']!, _equippedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {slotId};
  @override
  StoneEquippedEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoneEquippedEntry(
      slotId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}slot_id'])!,
      stoneId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}stone_id'])!,
      equippedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}equipped_at'])!,
    );
  }

  @override
  $StonesEquippedTable createAlias(String alias) {
    return $StonesEquippedTable(attachedDatabase, alias);
  }
}

class StoneEquippedEntry extends DataClass
    implements Insertable<StoneEquippedEntry> {
  final String slotId;
  final String stoneId;
  final DateTime equippedAt;
  const StoneEquippedEntry(
      {required this.slotId, required this.stoneId, required this.equippedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['slot_id'] = Variable<String>(slotId);
    map['stone_id'] = Variable<String>(stoneId);
    map['equipped_at'] = Variable<DateTime>(equippedAt);
    return map;
  }

  StonesEquippedCompanion toCompanion(bool nullToAbsent) {
    return StonesEquippedCompanion(
      slotId: Value(slotId),
      stoneId: Value(stoneId),
      equippedAt: Value(equippedAt),
    );
  }

  factory StoneEquippedEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoneEquippedEntry(
      slotId: serializer.fromJson<String>(json['slotId']),
      stoneId: serializer.fromJson<String>(json['stoneId']),
      equippedAt: serializer.fromJson<DateTime>(json['equippedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'slotId': serializer.toJson<String>(slotId),
      'stoneId': serializer.toJson<String>(stoneId),
      'equippedAt': serializer.toJson<DateTime>(equippedAt),
    };
  }

  StoneEquippedEntry copyWith(
          {String? slotId, String? stoneId, DateTime? equippedAt}) =>
      StoneEquippedEntry(
        slotId: slotId ?? this.slotId,
        stoneId: stoneId ?? this.stoneId,
        equippedAt: equippedAt ?? this.equippedAt,
      );
  StoneEquippedEntry copyWithCompanion(StonesEquippedCompanion data) {
    return StoneEquippedEntry(
      slotId: data.slotId.present ? data.slotId.value : this.slotId,
      stoneId: data.stoneId.present ? data.stoneId.value : this.stoneId,
      equippedAt:
          data.equippedAt.present ? data.equippedAt.value : this.equippedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoneEquippedEntry(')
          ..write('slotId: $slotId, ')
          ..write('stoneId: $stoneId, ')
          ..write('equippedAt: $equippedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(slotId, stoneId, equippedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoneEquippedEntry &&
          other.slotId == this.slotId &&
          other.stoneId == this.stoneId &&
          other.equippedAt == this.equippedAt);
}

class StonesEquippedCompanion extends UpdateCompanion<StoneEquippedEntry> {
  final Value<String> slotId;
  final Value<String> stoneId;
  final Value<DateTime> equippedAt;
  final Value<int> rowid;
  const StonesEquippedCompanion({
    this.slotId = const Value.absent(),
    this.stoneId = const Value.absent(),
    this.equippedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StonesEquippedCompanion.insert({
    required String slotId,
    required String stoneId,
    this.equippedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : slotId = Value(slotId),
        stoneId = Value(stoneId);
  static Insertable<StoneEquippedEntry> custom({
    Expression<String>? slotId,
    Expression<String>? stoneId,
    Expression<DateTime>? equippedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (slotId != null) 'slot_id': slotId,
      if (stoneId != null) 'stone_id': stoneId,
      if (equippedAt != null) 'equipped_at': equippedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StonesEquippedCompanion copyWith(
      {Value<String>? slotId,
      Value<String>? stoneId,
      Value<DateTime>? equippedAt,
      Value<int>? rowid}) {
    return StonesEquippedCompanion(
      slotId: slotId ?? this.slotId,
      stoneId: stoneId ?? this.stoneId,
      equippedAt: equippedAt ?? this.equippedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (slotId.present) {
      map['slot_id'] = Variable<String>(slotId.value);
    }
    if (stoneId.present) {
      map['stone_id'] = Variable<String>(stoneId.value);
    }
    if (equippedAt.present) {
      map['equipped_at'] = Variable<DateTime>(equippedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StonesEquippedCompanion(')
          ..write('slotId: $slotId, ')
          ..write('stoneId: $stoneId, ')
          ..write('equippedAt: $equippedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TombstonesTable extends Tombstones
    with TableInfo<$TombstonesTable, TombstoneEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TombstonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
      'entity_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadMeta =
      const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
      'deleted_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _platformMeta =
      const VerificationMeta('platform');
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
      'platform', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _externalIdMeta =
      const VerificationMeta('externalId');
  @override
  late final GeneratedColumn<String> externalId = GeneratedColumn<String>(
      'external_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
      'slug', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
      'reason', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isPermanentMeta =
      const VerificationMeta('isPermanent');
  @override
  late final GeneratedColumn<int> isPermanent = GeneratedColumn<int>(
      'is_permanent', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        entityType,
        entityId,
        title,
        payload,
        deletedAt,
        platform,
        externalId,
        slug,
        reason,
        isPermanent
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tombstones';
  @override
  VerificationContext validateIntegrity(Insertable<TombstoneEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta,
          payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    } else if (isInserting) {
      context.missing(_deletedAtMeta);
    }
    if (data.containsKey('platform')) {
      context.handle(_platformMeta,
          platform.isAcceptableOrUnknown(data['platform']!, _platformMeta));
    }
    if (data.containsKey('external_id')) {
      context.handle(
          _externalIdMeta,
          externalId.isAcceptableOrUnknown(
              data['external_id']!, _externalIdMeta));
    }
    if (data.containsKey('slug')) {
      context.handle(
          _slugMeta, slug.isAcceptableOrUnknown(data['slug']!, _slugMeta));
    }
    if (data.containsKey('reason')) {
      context.handle(_reasonMeta,
          reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta));
    }
    if (data.containsKey('is_permanent')) {
      context.handle(
          _isPermanentMeta,
          isPermanent.isAcceptableOrUnknown(
              data['is_permanent']!, _isPermanentMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TombstoneEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TombstoneEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}deleted_at'])!,
      platform: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}platform']),
      externalId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}external_id']),
      slug: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}slug']),
      reason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reason']),
      isPermanent: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}is_permanent'])!,
    );
  }

  @override
  $TombstonesTable createAlias(String alias) {
    return $TombstonesTable(attachedDatabase, alias);
  }
}

class TombstoneEntry extends DataClass implements Insertable<TombstoneEntry> {
  final String id;
  final String entityType;
  final String entityId;
  final String title;
  final String payload;
  final int deletedAt;
  final String? platform;
  final String? externalId;
  final String? slug;
  final String? reason;
  final int isPermanent;
  const TombstoneEntry(
      {required this.id,
      required this.entityType,
      required this.entityId,
      required this.title,
      required this.payload,
      required this.deletedAt,
      this.platform,
      this.externalId,
      this.slug,
      this.reason,
      required this.isPermanent});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['title'] = Variable<String>(title);
    map['payload'] = Variable<String>(payload);
    map['deleted_at'] = Variable<int>(deletedAt);
    if (!nullToAbsent || platform != null) {
      map['platform'] = Variable<String>(platform);
    }
    if (!nullToAbsent || externalId != null) {
      map['external_id'] = Variable<String>(externalId);
    }
    if (!nullToAbsent || slug != null) {
      map['slug'] = Variable<String>(slug);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    map['is_permanent'] = Variable<int>(isPermanent);
    return map;
  }

  TombstonesCompanion toCompanion(bool nullToAbsent) {
    return TombstonesCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      title: Value(title),
      payload: Value(payload),
      deletedAt: Value(deletedAt),
      platform: platform == null && nullToAbsent
          ? const Value.absent()
          : Value(platform),
      externalId: externalId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalId),
      slug: slug == null && nullToAbsent ? const Value.absent() : Value(slug),
      reason:
          reason == null && nullToAbsent ? const Value.absent() : Value(reason),
      isPermanent: Value(isPermanent),
    );
  }

  factory TombstoneEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TombstoneEntry(
      id: serializer.fromJson<String>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      title: serializer.fromJson<String>(json['title']),
      payload: serializer.fromJson<String>(json['payload']),
      deletedAt: serializer.fromJson<int>(json['deletedAt']),
      platform: serializer.fromJson<String?>(json['platform']),
      externalId: serializer.fromJson<String?>(json['externalId']),
      slug: serializer.fromJson<String?>(json['slug']),
      reason: serializer.fromJson<String?>(json['reason']),
      isPermanent: serializer.fromJson<int>(json['isPermanent']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'title': serializer.toJson<String>(title),
      'payload': serializer.toJson<String>(payload),
      'deletedAt': serializer.toJson<int>(deletedAt),
      'platform': serializer.toJson<String?>(platform),
      'externalId': serializer.toJson<String?>(externalId),
      'slug': serializer.toJson<String?>(slug),
      'reason': serializer.toJson<String?>(reason),
      'isPermanent': serializer.toJson<int>(isPermanent),
    };
  }

  TombstoneEntry copyWith(
          {String? id,
          String? entityType,
          String? entityId,
          String? title,
          String? payload,
          int? deletedAt,
          Value<String?> platform = const Value.absent(),
          Value<String?> externalId = const Value.absent(),
          Value<String?> slug = const Value.absent(),
          Value<String?> reason = const Value.absent(),
          int? isPermanent}) =>
      TombstoneEntry(
        id: id ?? this.id,
        entityType: entityType ?? this.entityType,
        entityId: entityId ?? this.entityId,
        title: title ?? this.title,
        payload: payload ?? this.payload,
        deletedAt: deletedAt ?? this.deletedAt,
        platform: platform.present ? platform.value : this.platform,
        externalId: externalId.present ? externalId.value : this.externalId,
        slug: slug.present ? slug.value : this.slug,
        reason: reason.present ? reason.value : this.reason,
        isPermanent: isPermanent ?? this.isPermanent,
      );
  TombstoneEntry copyWithCompanion(TombstonesCompanion data) {
    return TombstoneEntry(
      id: data.id.present ? data.id.value : this.id,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      title: data.title.present ? data.title.value : this.title,
      payload: data.payload.present ? data.payload.value : this.payload,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      platform: data.platform.present ? data.platform.value : this.platform,
      externalId:
          data.externalId.present ? data.externalId.value : this.externalId,
      slug: data.slug.present ? data.slug.value : this.slug,
      reason: data.reason.present ? data.reason.value : this.reason,
      isPermanent:
          data.isPermanent.present ? data.isPermanent.value : this.isPermanent,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TombstoneEntry(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('title: $title, ')
          ..write('payload: $payload, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('platform: $platform, ')
          ..write('externalId: $externalId, ')
          ..write('slug: $slug, ')
          ..write('reason: $reason, ')
          ..write('isPermanent: $isPermanent')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, entityType, entityId, title, payload,
      deletedAt, platform, externalId, slug, reason, isPermanent);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TombstoneEntry &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.title == this.title &&
          other.payload == this.payload &&
          other.deletedAt == this.deletedAt &&
          other.platform == this.platform &&
          other.externalId == this.externalId &&
          other.slug == this.slug &&
          other.reason == this.reason &&
          other.isPermanent == this.isPermanent);
}

class TombstonesCompanion extends UpdateCompanion<TombstoneEntry> {
  final Value<String> id;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> title;
  final Value<String> payload;
  final Value<int> deletedAt;
  final Value<String?> platform;
  final Value<String?> externalId;
  final Value<String?> slug;
  final Value<String?> reason;
  final Value<int> isPermanent;
  final Value<int> rowid;
  const TombstonesCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.title = const Value.absent(),
    this.payload = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.platform = const Value.absent(),
    this.externalId = const Value.absent(),
    this.slug = const Value.absent(),
    this.reason = const Value.absent(),
    this.isPermanent = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TombstonesCompanion.insert({
    required String id,
    required String entityType,
    required String entityId,
    required String title,
    required String payload,
    required int deletedAt,
    this.platform = const Value.absent(),
    this.externalId = const Value.absent(),
    this.slug = const Value.absent(),
    this.reason = const Value.absent(),
    this.isPermanent = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        entityType = Value(entityType),
        entityId = Value(entityId),
        title = Value(title),
        payload = Value(payload),
        deletedAt = Value(deletedAt);
  static Insertable<TombstoneEntry> custom({
    Expression<String>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? title,
    Expression<String>? payload,
    Expression<int>? deletedAt,
    Expression<String>? platform,
    Expression<String>? externalId,
    Expression<String>? slug,
    Expression<String>? reason,
    Expression<int>? isPermanent,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (title != null) 'title': title,
      if (payload != null) 'payload': payload,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (platform != null) 'platform': platform,
      if (externalId != null) 'external_id': externalId,
      if (slug != null) 'slug': slug,
      if (reason != null) 'reason': reason,
      if (isPermanent != null) 'is_permanent': isPermanent,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TombstonesCompanion copyWith(
      {Value<String>? id,
      Value<String>? entityType,
      Value<String>? entityId,
      Value<String>? title,
      Value<String>? payload,
      Value<int>? deletedAt,
      Value<String?>? platform,
      Value<String?>? externalId,
      Value<String?>? slug,
      Value<String?>? reason,
      Value<int>? isPermanent,
      Value<int>? rowid}) {
    return TombstonesCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      title: title ?? this.title,
      payload: payload ?? this.payload,
      deletedAt: deletedAt ?? this.deletedAt,
      platform: platform ?? this.platform,
      externalId: externalId ?? this.externalId,
      slug: slug ?? this.slug,
      reason: reason ?? this.reason,
      isPermanent: isPermanent ?? this.isPermanent,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    if (externalId.present) {
      map['external_id'] = Variable<String>(externalId.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (isPermanent.present) {
      map['is_permanent'] = Variable<int>(isPermanent.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TombstonesCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('title: $title, ')
          ..write('payload: $payload, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('platform: $platform, ')
          ..write('externalId: $externalId, ')
          ..write('slug: $slug, ')
          ..write('reason: $reason, ')
          ..write('isPermanent: $isPermanent, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PracticeEventsTable extends PracticeEvents
    with TableInfo<$PracticeEventsTable, PracticeEventEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PracticeEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _canonicalKeyMeta =
      const VerificationMeta('canonicalKey');
  @override
  late final GeneratedColumn<String> canonicalKey = GeneratedColumn<String>(
      'canonical_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _platformMeta =
      const VerificationMeta('platform');
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
      'platform', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _externalSubmissionIdMeta =
      const VerificationMeta('externalSubmissionId');
  @override
  late final GeneratedColumn<String> externalSubmissionId =
      GeneratedColumn<String>('external_submission_id', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _occurredAtMeta =
      const VerificationMeta('occurredAt');
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
      'occurred_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _languageMeta =
      const VerificationMeta('language');
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
      'language', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('unknown'));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('accepted'));
  static const VerificationMeta _runtimeMsMeta =
      const VerificationMeta('runtimeMs');
  @override
  late final GeneratedColumn<int> runtimeMs = GeneratedColumn<int>(
      'runtime_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _memoryBytesMeta =
      const VerificationMeta('memoryBytes');
  @override
  late final GeneratedColumn<int> memoryBytes = GeneratedColumn<int>(
      'memory_bytes', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('manual'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        canonicalKey,
        platform,
        externalSubmissionId,
        occurredAt,
        language,
        status,
        runtimeMs,
        memoryBytes,
        source,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'practice_events';
  @override
  VerificationContext validateIntegrity(Insertable<PracticeEventEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('canonical_key')) {
      context.handle(
          _canonicalKeyMeta,
          canonicalKey.isAcceptableOrUnknown(
              data['canonical_key']!, _canonicalKeyMeta));
    } else if (isInserting) {
      context.missing(_canonicalKeyMeta);
    }
    if (data.containsKey('platform')) {
      context.handle(_platformMeta,
          platform.isAcceptableOrUnknown(data['platform']!, _platformMeta));
    } else if (isInserting) {
      context.missing(_platformMeta);
    }
    if (data.containsKey('external_submission_id')) {
      context.handle(
          _externalSubmissionIdMeta,
          externalSubmissionId.isAcceptableOrUnknown(
              data['external_submission_id']!, _externalSubmissionIdMeta));
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
          _occurredAtMeta,
          occurredAt.isAcceptableOrUnknown(
              data['occurred_at']!, _occurredAtMeta));
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('language')) {
      context.handle(_languageMeta,
          language.isAcceptableOrUnknown(data['language']!, _languageMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('runtime_ms')) {
      context.handle(_runtimeMsMeta,
          runtimeMs.isAcceptableOrUnknown(data['runtime_ms']!, _runtimeMsMeta));
    }
    if (data.containsKey('memory_bytes')) {
      context.handle(
          _memoryBytesMeta,
          memoryBytes.isAcceptableOrUnknown(
              data['memory_bytes']!, _memoryBytesMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PracticeEventEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PracticeEventEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      canonicalKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}canonical_key'])!,
      platform: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}platform'])!,
      externalSubmissionId: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}external_submission_id']),
      occurredAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}occurred_at'])!,
      language: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}language'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      runtimeMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}runtime_ms']),
      memoryBytes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}memory_bytes']),
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $PracticeEventsTable createAlias(String alias) {
    return $PracticeEventsTable(attachedDatabase, alias);
  }
}

class PracticeEventEntry extends DataClass
    implements Insertable<PracticeEventEntry> {
  final String id;
  final String canonicalKey;
  final String platform;
  final String? externalSubmissionId;
  final DateTime occurredAt;
  final String language;
  final String status;
  final int? runtimeMs;
  final int? memoryBytes;
  final String source;
  final DateTime createdAt;
  const PracticeEventEntry(
      {required this.id,
      required this.canonicalKey,
      required this.platform,
      this.externalSubmissionId,
      required this.occurredAt,
      required this.language,
      required this.status,
      this.runtimeMs,
      this.memoryBytes,
      required this.source,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['canonical_key'] = Variable<String>(canonicalKey);
    map['platform'] = Variable<String>(platform);
    if (!nullToAbsent || externalSubmissionId != null) {
      map['external_submission_id'] = Variable<String>(externalSubmissionId);
    }
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['language'] = Variable<String>(language);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || runtimeMs != null) {
      map['runtime_ms'] = Variable<int>(runtimeMs);
    }
    if (!nullToAbsent || memoryBytes != null) {
      map['memory_bytes'] = Variable<int>(memoryBytes);
    }
    map['source'] = Variable<String>(source);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PracticeEventsCompanion toCompanion(bool nullToAbsent) {
    return PracticeEventsCompanion(
      id: Value(id),
      canonicalKey: Value(canonicalKey),
      platform: Value(platform),
      externalSubmissionId: externalSubmissionId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalSubmissionId),
      occurredAt: Value(occurredAt),
      language: Value(language),
      status: Value(status),
      runtimeMs: runtimeMs == null && nullToAbsent
          ? const Value.absent()
          : Value(runtimeMs),
      memoryBytes: memoryBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(memoryBytes),
      source: Value(source),
      createdAt: Value(createdAt),
    );
  }

  factory PracticeEventEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PracticeEventEntry(
      id: serializer.fromJson<String>(json['id']),
      canonicalKey: serializer.fromJson<String>(json['canonicalKey']),
      platform: serializer.fromJson<String>(json['platform']),
      externalSubmissionId:
          serializer.fromJson<String?>(json['externalSubmissionId']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      language: serializer.fromJson<String>(json['language']),
      status: serializer.fromJson<String>(json['status']),
      runtimeMs: serializer.fromJson<int?>(json['runtimeMs']),
      memoryBytes: serializer.fromJson<int?>(json['memoryBytes']),
      source: serializer.fromJson<String>(json['source']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'canonicalKey': serializer.toJson<String>(canonicalKey),
      'platform': serializer.toJson<String>(platform),
      'externalSubmissionId': serializer.toJson<String?>(externalSubmissionId),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'language': serializer.toJson<String>(language),
      'status': serializer.toJson<String>(status),
      'runtimeMs': serializer.toJson<int?>(runtimeMs),
      'memoryBytes': serializer.toJson<int?>(memoryBytes),
      'source': serializer.toJson<String>(source),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PracticeEventEntry copyWith(
          {String? id,
          String? canonicalKey,
          String? platform,
          Value<String?> externalSubmissionId = const Value.absent(),
          DateTime? occurredAt,
          String? language,
          String? status,
          Value<int?> runtimeMs = const Value.absent(),
          Value<int?> memoryBytes = const Value.absent(),
          String? source,
          DateTime? createdAt}) =>
      PracticeEventEntry(
        id: id ?? this.id,
        canonicalKey: canonicalKey ?? this.canonicalKey,
        platform: platform ?? this.platform,
        externalSubmissionId: externalSubmissionId.present
            ? externalSubmissionId.value
            : this.externalSubmissionId,
        occurredAt: occurredAt ?? this.occurredAt,
        language: language ?? this.language,
        status: status ?? this.status,
        runtimeMs: runtimeMs.present ? runtimeMs.value : this.runtimeMs,
        memoryBytes: memoryBytes.present ? memoryBytes.value : this.memoryBytes,
        source: source ?? this.source,
        createdAt: createdAt ?? this.createdAt,
      );
  PracticeEventEntry copyWithCompanion(PracticeEventsCompanion data) {
    return PracticeEventEntry(
      id: data.id.present ? data.id.value : this.id,
      canonicalKey: data.canonicalKey.present
          ? data.canonicalKey.value
          : this.canonicalKey,
      platform: data.platform.present ? data.platform.value : this.platform,
      externalSubmissionId: data.externalSubmissionId.present
          ? data.externalSubmissionId.value
          : this.externalSubmissionId,
      occurredAt:
          data.occurredAt.present ? data.occurredAt.value : this.occurredAt,
      language: data.language.present ? data.language.value : this.language,
      status: data.status.present ? data.status.value : this.status,
      runtimeMs: data.runtimeMs.present ? data.runtimeMs.value : this.runtimeMs,
      memoryBytes:
          data.memoryBytes.present ? data.memoryBytes.value : this.memoryBytes,
      source: data.source.present ? data.source.value : this.source,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PracticeEventEntry(')
          ..write('id: $id, ')
          ..write('canonicalKey: $canonicalKey, ')
          ..write('platform: $platform, ')
          ..write('externalSubmissionId: $externalSubmissionId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('language: $language, ')
          ..write('status: $status, ')
          ..write('runtimeMs: $runtimeMs, ')
          ..write('memoryBytes: $memoryBytes, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      canonicalKey,
      platform,
      externalSubmissionId,
      occurredAt,
      language,
      status,
      runtimeMs,
      memoryBytes,
      source,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PracticeEventEntry &&
          other.id == this.id &&
          other.canonicalKey == this.canonicalKey &&
          other.platform == this.platform &&
          other.externalSubmissionId == this.externalSubmissionId &&
          other.occurredAt == this.occurredAt &&
          other.language == this.language &&
          other.status == this.status &&
          other.runtimeMs == this.runtimeMs &&
          other.memoryBytes == this.memoryBytes &&
          other.source == this.source &&
          other.createdAt == this.createdAt);
}

class PracticeEventsCompanion extends UpdateCompanion<PracticeEventEntry> {
  final Value<String> id;
  final Value<String> canonicalKey;
  final Value<String> platform;
  final Value<String?> externalSubmissionId;
  final Value<DateTime> occurredAt;
  final Value<String> language;
  final Value<String> status;
  final Value<int?> runtimeMs;
  final Value<int?> memoryBytes;
  final Value<String> source;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PracticeEventsCompanion({
    this.id = const Value.absent(),
    this.canonicalKey = const Value.absent(),
    this.platform = const Value.absent(),
    this.externalSubmissionId = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.language = const Value.absent(),
    this.status = const Value.absent(),
    this.runtimeMs = const Value.absent(),
    this.memoryBytes = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PracticeEventsCompanion.insert({
    required String id,
    required String canonicalKey,
    required String platform,
    this.externalSubmissionId = const Value.absent(),
    required DateTime occurredAt,
    this.language = const Value.absent(),
    this.status = const Value.absent(),
    this.runtimeMs = const Value.absent(),
    this.memoryBytes = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        canonicalKey = Value(canonicalKey),
        platform = Value(platform),
        occurredAt = Value(occurredAt);
  static Insertable<PracticeEventEntry> custom({
    Expression<String>? id,
    Expression<String>? canonicalKey,
    Expression<String>? platform,
    Expression<String>? externalSubmissionId,
    Expression<DateTime>? occurredAt,
    Expression<String>? language,
    Expression<String>? status,
    Expression<int>? runtimeMs,
    Expression<int>? memoryBytes,
    Expression<String>? source,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (canonicalKey != null) 'canonical_key': canonicalKey,
      if (platform != null) 'platform': platform,
      if (externalSubmissionId != null)
        'external_submission_id': externalSubmissionId,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (language != null) 'language': language,
      if (status != null) 'status': status,
      if (runtimeMs != null) 'runtime_ms': runtimeMs,
      if (memoryBytes != null) 'memory_bytes': memoryBytes,
      if (source != null) 'source': source,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PracticeEventsCompanion copyWith(
      {Value<String>? id,
      Value<String>? canonicalKey,
      Value<String>? platform,
      Value<String?>? externalSubmissionId,
      Value<DateTime>? occurredAt,
      Value<String>? language,
      Value<String>? status,
      Value<int?>? runtimeMs,
      Value<int?>? memoryBytes,
      Value<String>? source,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return PracticeEventsCompanion(
      id: id ?? this.id,
      canonicalKey: canonicalKey ?? this.canonicalKey,
      platform: platform ?? this.platform,
      externalSubmissionId: externalSubmissionId ?? this.externalSubmissionId,
      occurredAt: occurredAt ?? this.occurredAt,
      language: language ?? this.language,
      status: status ?? this.status,
      runtimeMs: runtimeMs ?? this.runtimeMs,
      memoryBytes: memoryBytes ?? this.memoryBytes,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (canonicalKey.present) {
      map['canonical_key'] = Variable<String>(canonicalKey.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    if (externalSubmissionId.present) {
      map['external_submission_id'] =
          Variable<String>(externalSubmissionId.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (runtimeMs.present) {
      map['runtime_ms'] = Variable<int>(runtimeMs.value);
    }
    if (memoryBytes.present) {
      map['memory_bytes'] = Variable<int>(memoryBytes.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PracticeEventsCompanion(')
          ..write('id: $id, ')
          ..write('canonicalKey: $canonicalKey, ')
          ..write('platform: $platform, ')
          ..write('externalSubmissionId: $externalSubmissionId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('language: $language, ')
          ..write('status: $status, ')
          ..write('runtimeMs: $runtimeMs, ')
          ..write('memoryBytes: $memoryBytes, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PolicyVersionsTable extends PolicyVersions
    with TableInfo<$PolicyVersionsTable, PolicyVersionEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PolicyVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _documentTypeMeta =
      const VerificationMeta('documentType');
  @override
  late final GeneratedColumn<String> documentType = GeneratedColumn<String>(
      'document_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
      'version', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _policyRevisionIdMeta =
      const VerificationMeta('policyRevisionId');
  @override
  late final GeneratedColumn<String> policyRevisionId = GeneratedColumn<String>(
      'policy_revision_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _effectiveDateMeta =
      const VerificationMeta('effectiveDate');
  @override
  late final GeneratedColumn<String> effectiveDate = GeneratedColumn<String>(
      'effective_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _summaryMeta =
      const VerificationMeta('summary');
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
      'summary', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contentMarkdownMeta =
      const VerificationMeta('contentMarkdown');
  @override
  late final GeneratedColumn<String> contentMarkdown = GeneratedColumn<String>(
      'content_markdown', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _requiresReacceptanceMeta =
      const VerificationMeta('requiresReacceptance');
  @override
  late final GeneratedColumn<bool> requiresReacceptance = GeneratedColumn<bool>(
      'requires_reacceptance', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("requires_reacceptance" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        documentType,
        version,
        policyRevisionId,
        title,
        effectiveDate,
        summary,
        contentMarkdown,
        requiresReacceptance,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'policy_versions';
  @override
  VerificationContext validateIntegrity(Insertable<PolicyVersionEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('document_type')) {
      context.handle(
          _documentTypeMeta,
          documentType.isAcceptableOrUnknown(
              data['document_type']!, _documentTypeMeta));
    } else if (isInserting) {
      context.missing(_documentTypeMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('policy_revision_id')) {
      context.handle(
          _policyRevisionIdMeta,
          policyRevisionId.isAcceptableOrUnknown(
              data['policy_revision_id']!, _policyRevisionIdMeta));
    } else if (isInserting) {
      context.missing(_policyRevisionIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('effective_date')) {
      context.handle(
          _effectiveDateMeta,
          effectiveDate.isAcceptableOrUnknown(
              data['effective_date']!, _effectiveDateMeta));
    } else if (isInserting) {
      context.missing(_effectiveDateMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(_summaryMeta,
          summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta));
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('content_markdown')) {
      context.handle(
          _contentMarkdownMeta,
          contentMarkdown.isAcceptableOrUnknown(
              data['content_markdown']!, _contentMarkdownMeta));
    } else if (isInserting) {
      context.missing(_contentMarkdownMeta);
    }
    if (data.containsKey('requires_reacceptance')) {
      context.handle(
          _requiresReacceptanceMeta,
          requiresReacceptance.isAcceptableOrUnknown(
              data['requires_reacceptance']!, _requiresReacceptanceMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PolicyVersionEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PolicyVersionEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      documentType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}document_type'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}version'])!,
      policyRevisionId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}policy_revision_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      effectiveDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}effective_date'])!,
      summary: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}summary'])!,
      contentMarkdown: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}content_markdown'])!,
      requiresReacceptance: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}requires_reacceptance'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $PolicyVersionsTable createAlias(String alias) {
    return $PolicyVersionsTable(attachedDatabase, alias);
  }
}

class PolicyVersionEntry extends DataClass
    implements Insertable<PolicyVersionEntry> {
  final String id;
  final String documentType;
  final String version;
  final String policyRevisionId;
  final String title;
  final String effectiveDate;
  final String summary;
  final String contentMarkdown;
  final bool requiresReacceptance;
  final DateTime createdAt;
  const PolicyVersionEntry(
      {required this.id,
      required this.documentType,
      required this.version,
      required this.policyRevisionId,
      required this.title,
      required this.effectiveDate,
      required this.summary,
      required this.contentMarkdown,
      required this.requiresReacceptance,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['document_type'] = Variable<String>(documentType);
    map['version'] = Variable<String>(version);
    map['policy_revision_id'] = Variable<String>(policyRevisionId);
    map['title'] = Variable<String>(title);
    map['effective_date'] = Variable<String>(effectiveDate);
    map['summary'] = Variable<String>(summary);
    map['content_markdown'] = Variable<String>(contentMarkdown);
    map['requires_reacceptance'] = Variable<bool>(requiresReacceptance);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PolicyVersionsCompanion toCompanion(bool nullToAbsent) {
    return PolicyVersionsCompanion(
      id: Value(id),
      documentType: Value(documentType),
      version: Value(version),
      policyRevisionId: Value(policyRevisionId),
      title: Value(title),
      effectiveDate: Value(effectiveDate),
      summary: Value(summary),
      contentMarkdown: Value(contentMarkdown),
      requiresReacceptance: Value(requiresReacceptance),
      createdAt: Value(createdAt),
    );
  }

  factory PolicyVersionEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PolicyVersionEntry(
      id: serializer.fromJson<String>(json['id']),
      documentType: serializer.fromJson<String>(json['documentType']),
      version: serializer.fromJson<String>(json['version']),
      policyRevisionId: serializer.fromJson<String>(json['policyRevisionId']),
      title: serializer.fromJson<String>(json['title']),
      effectiveDate: serializer.fromJson<String>(json['effectiveDate']),
      summary: serializer.fromJson<String>(json['summary']),
      contentMarkdown: serializer.fromJson<String>(json['contentMarkdown']),
      requiresReacceptance:
          serializer.fromJson<bool>(json['requiresReacceptance']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'documentType': serializer.toJson<String>(documentType),
      'version': serializer.toJson<String>(version),
      'policyRevisionId': serializer.toJson<String>(policyRevisionId),
      'title': serializer.toJson<String>(title),
      'effectiveDate': serializer.toJson<String>(effectiveDate),
      'summary': serializer.toJson<String>(summary),
      'contentMarkdown': serializer.toJson<String>(contentMarkdown),
      'requiresReacceptance': serializer.toJson<bool>(requiresReacceptance),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PolicyVersionEntry copyWith(
          {String? id,
          String? documentType,
          String? version,
          String? policyRevisionId,
          String? title,
          String? effectiveDate,
          String? summary,
          String? contentMarkdown,
          bool? requiresReacceptance,
          DateTime? createdAt}) =>
      PolicyVersionEntry(
        id: id ?? this.id,
        documentType: documentType ?? this.documentType,
        version: version ?? this.version,
        policyRevisionId: policyRevisionId ?? this.policyRevisionId,
        title: title ?? this.title,
        effectiveDate: effectiveDate ?? this.effectiveDate,
        summary: summary ?? this.summary,
        contentMarkdown: contentMarkdown ?? this.contentMarkdown,
        requiresReacceptance: requiresReacceptance ?? this.requiresReacceptance,
        createdAt: createdAt ?? this.createdAt,
      );
  PolicyVersionEntry copyWithCompanion(PolicyVersionsCompanion data) {
    return PolicyVersionEntry(
      id: data.id.present ? data.id.value : this.id,
      documentType: data.documentType.present
          ? data.documentType.value
          : this.documentType,
      version: data.version.present ? data.version.value : this.version,
      policyRevisionId: data.policyRevisionId.present
          ? data.policyRevisionId.value
          : this.policyRevisionId,
      title: data.title.present ? data.title.value : this.title,
      effectiveDate: data.effectiveDate.present
          ? data.effectiveDate.value
          : this.effectiveDate,
      summary: data.summary.present ? data.summary.value : this.summary,
      contentMarkdown: data.contentMarkdown.present
          ? data.contentMarkdown.value
          : this.contentMarkdown,
      requiresReacceptance: data.requiresReacceptance.present
          ? data.requiresReacceptance.value
          : this.requiresReacceptance,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PolicyVersionEntry(')
          ..write('id: $id, ')
          ..write('documentType: $documentType, ')
          ..write('version: $version, ')
          ..write('policyRevisionId: $policyRevisionId, ')
          ..write('title: $title, ')
          ..write('effectiveDate: $effectiveDate, ')
          ..write('summary: $summary, ')
          ..write('contentMarkdown: $contentMarkdown, ')
          ..write('requiresReacceptance: $requiresReacceptance, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      documentType,
      version,
      policyRevisionId,
      title,
      effectiveDate,
      summary,
      contentMarkdown,
      requiresReacceptance,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PolicyVersionEntry &&
          other.id == this.id &&
          other.documentType == this.documentType &&
          other.version == this.version &&
          other.policyRevisionId == this.policyRevisionId &&
          other.title == this.title &&
          other.effectiveDate == this.effectiveDate &&
          other.summary == this.summary &&
          other.contentMarkdown == this.contentMarkdown &&
          other.requiresReacceptance == this.requiresReacceptance &&
          other.createdAt == this.createdAt);
}

class PolicyVersionsCompanion extends UpdateCompanion<PolicyVersionEntry> {
  final Value<String> id;
  final Value<String> documentType;
  final Value<String> version;
  final Value<String> policyRevisionId;
  final Value<String> title;
  final Value<String> effectiveDate;
  final Value<String> summary;
  final Value<String> contentMarkdown;
  final Value<bool> requiresReacceptance;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PolicyVersionsCompanion({
    this.id = const Value.absent(),
    this.documentType = const Value.absent(),
    this.version = const Value.absent(),
    this.policyRevisionId = const Value.absent(),
    this.title = const Value.absent(),
    this.effectiveDate = const Value.absent(),
    this.summary = const Value.absent(),
    this.contentMarkdown = const Value.absent(),
    this.requiresReacceptance = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PolicyVersionsCompanion.insert({
    required String id,
    required String documentType,
    required String version,
    required String policyRevisionId,
    required String title,
    required String effectiveDate,
    required String summary,
    required String contentMarkdown,
    this.requiresReacceptance = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        documentType = Value(documentType),
        version = Value(version),
        policyRevisionId = Value(policyRevisionId),
        title = Value(title),
        effectiveDate = Value(effectiveDate),
        summary = Value(summary),
        contentMarkdown = Value(contentMarkdown);
  static Insertable<PolicyVersionEntry> custom({
    Expression<String>? id,
    Expression<String>? documentType,
    Expression<String>? version,
    Expression<String>? policyRevisionId,
    Expression<String>? title,
    Expression<String>? effectiveDate,
    Expression<String>? summary,
    Expression<String>? contentMarkdown,
    Expression<bool>? requiresReacceptance,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (documentType != null) 'document_type': documentType,
      if (version != null) 'version': version,
      if (policyRevisionId != null) 'policy_revision_id': policyRevisionId,
      if (title != null) 'title': title,
      if (effectiveDate != null) 'effective_date': effectiveDate,
      if (summary != null) 'summary': summary,
      if (contentMarkdown != null) 'content_markdown': contentMarkdown,
      if (requiresReacceptance != null)
        'requires_reacceptance': requiresReacceptance,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PolicyVersionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? documentType,
      Value<String>? version,
      Value<String>? policyRevisionId,
      Value<String>? title,
      Value<String>? effectiveDate,
      Value<String>? summary,
      Value<String>? contentMarkdown,
      Value<bool>? requiresReacceptance,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return PolicyVersionsCompanion(
      id: id ?? this.id,
      documentType: documentType ?? this.documentType,
      version: version ?? this.version,
      policyRevisionId: policyRevisionId ?? this.policyRevisionId,
      title: title ?? this.title,
      effectiveDate: effectiveDate ?? this.effectiveDate,
      summary: summary ?? this.summary,
      contentMarkdown: contentMarkdown ?? this.contentMarkdown,
      requiresReacceptance: requiresReacceptance ?? this.requiresReacceptance,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (documentType.present) {
      map['document_type'] = Variable<String>(documentType.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (policyRevisionId.present) {
      map['policy_revision_id'] = Variable<String>(policyRevisionId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (effectiveDate.present) {
      map['effective_date'] = Variable<String>(effectiveDate.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (contentMarkdown.present) {
      map['content_markdown'] = Variable<String>(contentMarkdown.value);
    }
    if (requiresReacceptance.present) {
      map['requires_reacceptance'] = Variable<bool>(requiresReacceptance.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PolicyVersionsCompanion(')
          ..write('id: $id, ')
          ..write('documentType: $documentType, ')
          ..write('version: $version, ')
          ..write('policyRevisionId: $policyRevisionId, ')
          ..write('title: $title, ')
          ..write('effectiveDate: $effectiveDate, ')
          ..write('summary: $summary, ')
          ..write('contentMarkdown: $contentMarkdown, ')
          ..write('requiresReacceptance: $requiresReacceptance, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConsentRecordsTable extends ConsentRecords
    with TableInfo<$ConsentRecordsTable, ConsentRecordEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConsentRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _installationIdMeta =
      const VerificationMeta('installationId');
  @override
  late final GeneratedColumn<String> installationId = GeneratedColumn<String>(
      'installation_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userLabelMeta =
      const VerificationMeta('userLabel');
  @override
  late final GeneratedColumn<String> userLabel = GeneratedColumn<String>(
      'user_label', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _documentTypeMeta =
      const VerificationMeta('documentType');
  @override
  late final GeneratedColumn<String> documentType = GeneratedColumn<String>(
      'document_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _documentVersionMeta =
      const VerificationMeta('documentVersion');
  @override
  late final GeneratedColumn<String> documentVersion = GeneratedColumn<String>(
      'document_version', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _termsVersionMeta =
      const VerificationMeta('termsVersion');
  @override
  late final GeneratedColumn<String> termsVersion = GeneratedColumn<String>(
      'terms_version', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _privacyVersionMeta =
      const VerificationMeta('privacyVersion');
  @override
  late final GeneratedColumn<String> privacyVersion = GeneratedColumn<String>(
      'privacy_version', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _policyRevisionIdMeta =
      const VerificationMeta('policyRevisionId');
  @override
  late final GeneratedColumn<String> policyRevisionId = GeneratedColumn<String>(
      'policy_revision_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _consentStatusMeta =
      const VerificationMeta('consentStatus');
  @override
  late final GeneratedColumn<String> consentStatus = GeneratedColumn<String>(
      'consent_status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _acceptanceMethodMeta =
      const VerificationMeta('acceptanceMethod');
  @override
  late final GeneratedColumn<String> acceptanceMethod = GeneratedColumn<String>(
      'acceptance_method', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isMandatoryMeta =
      const VerificationMeta('isMandatory');
  @override
  late final GeneratedColumn<bool> isMandatory = GeneratedColumn<bool>(
      'is_mandatory', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_mandatory" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _storageScopeMeta =
      const VerificationMeta('storageScope');
  @override
  late final GeneratedColumn<String> storageScope = GeneratedColumn<String>(
      'storage_scope', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('local_sqlite'));
  static const VerificationMeta _acceptedAtUtcMeta =
      const VerificationMeta('acceptedAtUtc');
  @override
  late final GeneratedColumn<DateTime> acceptedAtUtc =
      GeneratedColumn<DateTime>('accepted_at_utc', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        installationId,
        userLabel,
        documentType,
        documentVersion,
        termsVersion,
        privacyVersion,
        policyRevisionId,
        consentStatus,
        acceptanceMethod,
        isMandatory,
        storageScope,
        acceptedAtUtc,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'consent_records';
  @override
  VerificationContext validateIntegrity(Insertable<ConsentRecordEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('installation_id')) {
      context.handle(
          _installationIdMeta,
          installationId.isAcceptableOrUnknown(
              data['installation_id']!, _installationIdMeta));
    } else if (isInserting) {
      context.missing(_installationIdMeta);
    }
    if (data.containsKey('user_label')) {
      context.handle(_userLabelMeta,
          userLabel.isAcceptableOrUnknown(data['user_label']!, _userLabelMeta));
    }
    if (data.containsKey('document_type')) {
      context.handle(
          _documentTypeMeta,
          documentType.isAcceptableOrUnknown(
              data['document_type']!, _documentTypeMeta));
    } else if (isInserting) {
      context.missing(_documentTypeMeta);
    }
    if (data.containsKey('document_version')) {
      context.handle(
          _documentVersionMeta,
          documentVersion.isAcceptableOrUnknown(
              data['document_version']!, _documentVersionMeta));
    } else if (isInserting) {
      context.missing(_documentVersionMeta);
    }
    if (data.containsKey('terms_version')) {
      context.handle(
          _termsVersionMeta,
          termsVersion.isAcceptableOrUnknown(
              data['terms_version']!, _termsVersionMeta));
    } else if (isInserting) {
      context.missing(_termsVersionMeta);
    }
    if (data.containsKey('privacy_version')) {
      context.handle(
          _privacyVersionMeta,
          privacyVersion.isAcceptableOrUnknown(
              data['privacy_version']!, _privacyVersionMeta));
    } else if (isInserting) {
      context.missing(_privacyVersionMeta);
    }
    if (data.containsKey('policy_revision_id')) {
      context.handle(
          _policyRevisionIdMeta,
          policyRevisionId.isAcceptableOrUnknown(
              data['policy_revision_id']!, _policyRevisionIdMeta));
    } else if (isInserting) {
      context.missing(_policyRevisionIdMeta);
    }
    if (data.containsKey('consent_status')) {
      context.handle(
          _consentStatusMeta,
          consentStatus.isAcceptableOrUnknown(
              data['consent_status']!, _consentStatusMeta));
    } else if (isInserting) {
      context.missing(_consentStatusMeta);
    }
    if (data.containsKey('acceptance_method')) {
      context.handle(
          _acceptanceMethodMeta,
          acceptanceMethod.isAcceptableOrUnknown(
              data['acceptance_method']!, _acceptanceMethodMeta));
    } else if (isInserting) {
      context.missing(_acceptanceMethodMeta);
    }
    if (data.containsKey('is_mandatory')) {
      context.handle(
          _isMandatoryMeta,
          isMandatory.isAcceptableOrUnknown(
              data['is_mandatory']!, _isMandatoryMeta));
    }
    if (data.containsKey('storage_scope')) {
      context.handle(
          _storageScopeMeta,
          storageScope.isAcceptableOrUnknown(
              data['storage_scope']!, _storageScopeMeta));
    }
    if (data.containsKey('accepted_at_utc')) {
      context.handle(
          _acceptedAtUtcMeta,
          acceptedAtUtc.isAcceptableOrUnknown(
              data['accepted_at_utc']!, _acceptedAtUtcMeta));
    } else if (isInserting) {
      context.missing(_acceptedAtUtcMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConsentRecordEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConsentRecordEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      installationId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}installation_id'])!,
      userLabel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_label']),
      documentType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}document_type'])!,
      documentVersion: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}document_version'])!,
      termsVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}terms_version'])!,
      privacyVersion: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}privacy_version'])!,
      policyRevisionId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}policy_revision_id'])!,
      consentStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}consent_status'])!,
      acceptanceMethod: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}acceptance_method'])!,
      isMandatory: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_mandatory'])!,
      storageScope: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}storage_scope'])!,
      acceptedAtUtc: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}accepted_at_utc'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $ConsentRecordsTable createAlias(String alias) {
    return $ConsentRecordsTable(attachedDatabase, alias);
  }
}

class ConsentRecordEntry extends DataClass
    implements Insertable<ConsentRecordEntry> {
  final String id;
  final String installationId;
  final String? userLabel;
  final String documentType;
  final String documentVersion;
  final String termsVersion;
  final String privacyVersion;
  final String policyRevisionId;
  final String consentStatus;
  final String acceptanceMethod;
  final bool isMandatory;
  final String storageScope;
  final DateTime acceptedAtUtc;
  final DateTime createdAt;
  const ConsentRecordEntry(
      {required this.id,
      required this.installationId,
      this.userLabel,
      required this.documentType,
      required this.documentVersion,
      required this.termsVersion,
      required this.privacyVersion,
      required this.policyRevisionId,
      required this.consentStatus,
      required this.acceptanceMethod,
      required this.isMandatory,
      required this.storageScope,
      required this.acceptedAtUtc,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['installation_id'] = Variable<String>(installationId);
    if (!nullToAbsent || userLabel != null) {
      map['user_label'] = Variable<String>(userLabel);
    }
    map['document_type'] = Variable<String>(documentType);
    map['document_version'] = Variable<String>(documentVersion);
    map['terms_version'] = Variable<String>(termsVersion);
    map['privacy_version'] = Variable<String>(privacyVersion);
    map['policy_revision_id'] = Variable<String>(policyRevisionId);
    map['consent_status'] = Variable<String>(consentStatus);
    map['acceptance_method'] = Variable<String>(acceptanceMethod);
    map['is_mandatory'] = Variable<bool>(isMandatory);
    map['storage_scope'] = Variable<String>(storageScope);
    map['accepted_at_utc'] = Variable<DateTime>(acceptedAtUtc);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ConsentRecordsCompanion toCompanion(bool nullToAbsent) {
    return ConsentRecordsCompanion(
      id: Value(id),
      installationId: Value(installationId),
      userLabel: userLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(userLabel),
      documentType: Value(documentType),
      documentVersion: Value(documentVersion),
      termsVersion: Value(termsVersion),
      privacyVersion: Value(privacyVersion),
      policyRevisionId: Value(policyRevisionId),
      consentStatus: Value(consentStatus),
      acceptanceMethod: Value(acceptanceMethod),
      isMandatory: Value(isMandatory),
      storageScope: Value(storageScope),
      acceptedAtUtc: Value(acceptedAtUtc),
      createdAt: Value(createdAt),
    );
  }

  factory ConsentRecordEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConsentRecordEntry(
      id: serializer.fromJson<String>(json['id']),
      installationId: serializer.fromJson<String>(json['installationId']),
      userLabel: serializer.fromJson<String?>(json['userLabel']),
      documentType: serializer.fromJson<String>(json['documentType']),
      documentVersion: serializer.fromJson<String>(json['documentVersion']),
      termsVersion: serializer.fromJson<String>(json['termsVersion']),
      privacyVersion: serializer.fromJson<String>(json['privacyVersion']),
      policyRevisionId: serializer.fromJson<String>(json['policyRevisionId']),
      consentStatus: serializer.fromJson<String>(json['consentStatus']),
      acceptanceMethod: serializer.fromJson<String>(json['acceptanceMethod']),
      isMandatory: serializer.fromJson<bool>(json['isMandatory']),
      storageScope: serializer.fromJson<String>(json['storageScope']),
      acceptedAtUtc: serializer.fromJson<DateTime>(json['acceptedAtUtc']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'installationId': serializer.toJson<String>(installationId),
      'userLabel': serializer.toJson<String?>(userLabel),
      'documentType': serializer.toJson<String>(documentType),
      'documentVersion': serializer.toJson<String>(documentVersion),
      'termsVersion': serializer.toJson<String>(termsVersion),
      'privacyVersion': serializer.toJson<String>(privacyVersion),
      'policyRevisionId': serializer.toJson<String>(policyRevisionId),
      'consentStatus': serializer.toJson<String>(consentStatus),
      'acceptanceMethod': serializer.toJson<String>(acceptanceMethod),
      'isMandatory': serializer.toJson<bool>(isMandatory),
      'storageScope': serializer.toJson<String>(storageScope),
      'acceptedAtUtc': serializer.toJson<DateTime>(acceptedAtUtc),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ConsentRecordEntry copyWith(
          {String? id,
          String? installationId,
          Value<String?> userLabel = const Value.absent(),
          String? documentType,
          String? documentVersion,
          String? termsVersion,
          String? privacyVersion,
          String? policyRevisionId,
          String? consentStatus,
          String? acceptanceMethod,
          bool? isMandatory,
          String? storageScope,
          DateTime? acceptedAtUtc,
          DateTime? createdAt}) =>
      ConsentRecordEntry(
        id: id ?? this.id,
        installationId: installationId ?? this.installationId,
        userLabel: userLabel.present ? userLabel.value : this.userLabel,
        documentType: documentType ?? this.documentType,
        documentVersion: documentVersion ?? this.documentVersion,
        termsVersion: termsVersion ?? this.termsVersion,
        privacyVersion: privacyVersion ?? this.privacyVersion,
        policyRevisionId: policyRevisionId ?? this.policyRevisionId,
        consentStatus: consentStatus ?? this.consentStatus,
        acceptanceMethod: acceptanceMethod ?? this.acceptanceMethod,
        isMandatory: isMandatory ?? this.isMandatory,
        storageScope: storageScope ?? this.storageScope,
        acceptedAtUtc: acceptedAtUtc ?? this.acceptedAtUtc,
        createdAt: createdAt ?? this.createdAt,
      );
  ConsentRecordEntry copyWithCompanion(ConsentRecordsCompanion data) {
    return ConsentRecordEntry(
      id: data.id.present ? data.id.value : this.id,
      installationId: data.installationId.present
          ? data.installationId.value
          : this.installationId,
      userLabel: data.userLabel.present ? data.userLabel.value : this.userLabel,
      documentType: data.documentType.present
          ? data.documentType.value
          : this.documentType,
      documentVersion: data.documentVersion.present
          ? data.documentVersion.value
          : this.documentVersion,
      termsVersion: data.termsVersion.present
          ? data.termsVersion.value
          : this.termsVersion,
      privacyVersion: data.privacyVersion.present
          ? data.privacyVersion.value
          : this.privacyVersion,
      policyRevisionId: data.policyRevisionId.present
          ? data.policyRevisionId.value
          : this.policyRevisionId,
      consentStatus: data.consentStatus.present
          ? data.consentStatus.value
          : this.consentStatus,
      acceptanceMethod: data.acceptanceMethod.present
          ? data.acceptanceMethod.value
          : this.acceptanceMethod,
      isMandatory:
          data.isMandatory.present ? data.isMandatory.value : this.isMandatory,
      storageScope: data.storageScope.present
          ? data.storageScope.value
          : this.storageScope,
      acceptedAtUtc: data.acceptedAtUtc.present
          ? data.acceptedAtUtc.value
          : this.acceptedAtUtc,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConsentRecordEntry(')
          ..write('id: $id, ')
          ..write('installationId: $installationId, ')
          ..write('userLabel: $userLabel, ')
          ..write('documentType: $documentType, ')
          ..write('documentVersion: $documentVersion, ')
          ..write('termsVersion: $termsVersion, ')
          ..write('privacyVersion: $privacyVersion, ')
          ..write('policyRevisionId: $policyRevisionId, ')
          ..write('consentStatus: $consentStatus, ')
          ..write('acceptanceMethod: $acceptanceMethod, ')
          ..write('isMandatory: $isMandatory, ')
          ..write('storageScope: $storageScope, ')
          ..write('acceptedAtUtc: $acceptedAtUtc, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      installationId,
      userLabel,
      documentType,
      documentVersion,
      termsVersion,
      privacyVersion,
      policyRevisionId,
      consentStatus,
      acceptanceMethod,
      isMandatory,
      storageScope,
      acceptedAtUtc,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConsentRecordEntry &&
          other.id == this.id &&
          other.installationId == this.installationId &&
          other.userLabel == this.userLabel &&
          other.documentType == this.documentType &&
          other.documentVersion == this.documentVersion &&
          other.termsVersion == this.termsVersion &&
          other.privacyVersion == this.privacyVersion &&
          other.policyRevisionId == this.policyRevisionId &&
          other.consentStatus == this.consentStatus &&
          other.acceptanceMethod == this.acceptanceMethod &&
          other.isMandatory == this.isMandatory &&
          other.storageScope == this.storageScope &&
          other.acceptedAtUtc == this.acceptedAtUtc &&
          other.createdAt == this.createdAt);
}

class ConsentRecordsCompanion extends UpdateCompanion<ConsentRecordEntry> {
  final Value<String> id;
  final Value<String> installationId;
  final Value<String?> userLabel;
  final Value<String> documentType;
  final Value<String> documentVersion;
  final Value<String> termsVersion;
  final Value<String> privacyVersion;
  final Value<String> policyRevisionId;
  final Value<String> consentStatus;
  final Value<String> acceptanceMethod;
  final Value<bool> isMandatory;
  final Value<String> storageScope;
  final Value<DateTime> acceptedAtUtc;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ConsentRecordsCompanion({
    this.id = const Value.absent(),
    this.installationId = const Value.absent(),
    this.userLabel = const Value.absent(),
    this.documentType = const Value.absent(),
    this.documentVersion = const Value.absent(),
    this.termsVersion = const Value.absent(),
    this.privacyVersion = const Value.absent(),
    this.policyRevisionId = const Value.absent(),
    this.consentStatus = const Value.absent(),
    this.acceptanceMethod = const Value.absent(),
    this.isMandatory = const Value.absent(),
    this.storageScope = const Value.absent(),
    this.acceptedAtUtc = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConsentRecordsCompanion.insert({
    required String id,
    required String installationId,
    this.userLabel = const Value.absent(),
    required String documentType,
    required String documentVersion,
    required String termsVersion,
    required String privacyVersion,
    required String policyRevisionId,
    required String consentStatus,
    required String acceptanceMethod,
    this.isMandatory = const Value.absent(),
    this.storageScope = const Value.absent(),
    required DateTime acceptedAtUtc,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        installationId = Value(installationId),
        documentType = Value(documentType),
        documentVersion = Value(documentVersion),
        termsVersion = Value(termsVersion),
        privacyVersion = Value(privacyVersion),
        policyRevisionId = Value(policyRevisionId),
        consentStatus = Value(consentStatus),
        acceptanceMethod = Value(acceptanceMethod),
        acceptedAtUtc = Value(acceptedAtUtc);
  static Insertable<ConsentRecordEntry> custom({
    Expression<String>? id,
    Expression<String>? installationId,
    Expression<String>? userLabel,
    Expression<String>? documentType,
    Expression<String>? documentVersion,
    Expression<String>? termsVersion,
    Expression<String>? privacyVersion,
    Expression<String>? policyRevisionId,
    Expression<String>? consentStatus,
    Expression<String>? acceptanceMethod,
    Expression<bool>? isMandatory,
    Expression<String>? storageScope,
    Expression<DateTime>? acceptedAtUtc,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (installationId != null) 'installation_id': installationId,
      if (userLabel != null) 'user_label': userLabel,
      if (documentType != null) 'document_type': documentType,
      if (documentVersion != null) 'document_version': documentVersion,
      if (termsVersion != null) 'terms_version': termsVersion,
      if (privacyVersion != null) 'privacy_version': privacyVersion,
      if (policyRevisionId != null) 'policy_revision_id': policyRevisionId,
      if (consentStatus != null) 'consent_status': consentStatus,
      if (acceptanceMethod != null) 'acceptance_method': acceptanceMethod,
      if (isMandatory != null) 'is_mandatory': isMandatory,
      if (storageScope != null) 'storage_scope': storageScope,
      if (acceptedAtUtc != null) 'accepted_at_utc': acceptedAtUtc,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConsentRecordsCompanion copyWith(
      {Value<String>? id,
      Value<String>? installationId,
      Value<String?>? userLabel,
      Value<String>? documentType,
      Value<String>? documentVersion,
      Value<String>? termsVersion,
      Value<String>? privacyVersion,
      Value<String>? policyRevisionId,
      Value<String>? consentStatus,
      Value<String>? acceptanceMethod,
      Value<bool>? isMandatory,
      Value<String>? storageScope,
      Value<DateTime>? acceptedAtUtc,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return ConsentRecordsCompanion(
      id: id ?? this.id,
      installationId: installationId ?? this.installationId,
      userLabel: userLabel ?? this.userLabel,
      documentType: documentType ?? this.documentType,
      documentVersion: documentVersion ?? this.documentVersion,
      termsVersion: termsVersion ?? this.termsVersion,
      privacyVersion: privacyVersion ?? this.privacyVersion,
      policyRevisionId: policyRevisionId ?? this.policyRevisionId,
      consentStatus: consentStatus ?? this.consentStatus,
      acceptanceMethod: acceptanceMethod ?? this.acceptanceMethod,
      isMandatory: isMandatory ?? this.isMandatory,
      storageScope: storageScope ?? this.storageScope,
      acceptedAtUtc: acceptedAtUtc ?? this.acceptedAtUtc,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (installationId.present) {
      map['installation_id'] = Variable<String>(installationId.value);
    }
    if (userLabel.present) {
      map['user_label'] = Variable<String>(userLabel.value);
    }
    if (documentType.present) {
      map['document_type'] = Variable<String>(documentType.value);
    }
    if (documentVersion.present) {
      map['document_version'] = Variable<String>(documentVersion.value);
    }
    if (termsVersion.present) {
      map['terms_version'] = Variable<String>(termsVersion.value);
    }
    if (privacyVersion.present) {
      map['privacy_version'] = Variable<String>(privacyVersion.value);
    }
    if (policyRevisionId.present) {
      map['policy_revision_id'] = Variable<String>(policyRevisionId.value);
    }
    if (consentStatus.present) {
      map['consent_status'] = Variable<String>(consentStatus.value);
    }
    if (acceptanceMethod.present) {
      map['acceptance_method'] = Variable<String>(acceptanceMethod.value);
    }
    if (isMandatory.present) {
      map['is_mandatory'] = Variable<bool>(isMandatory.value);
    }
    if (storageScope.present) {
      map['storage_scope'] = Variable<String>(storageScope.value);
    }
    if (acceptedAtUtc.present) {
      map['accepted_at_utc'] = Variable<DateTime>(acceptedAtUtc.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConsentRecordsCompanion(')
          ..write('id: $id, ')
          ..write('installationId: $installationId, ')
          ..write('userLabel: $userLabel, ')
          ..write('documentType: $documentType, ')
          ..write('documentVersion: $documentVersion, ')
          ..write('termsVersion: $termsVersion, ')
          ..write('privacyVersion: $privacyVersion, ')
          ..write('policyRevisionId: $policyRevisionId, ')
          ..write('consentStatus: $consentStatus, ')
          ..write('acceptanceMethod: $acceptanceMethod, ')
          ..write('isMandatory: $isMandatory, ')
          ..write('storageScope: $storageScope, ')
          ..write('acceptedAtUtc: $acceptedAtUtc, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RemindersTable extends Reminders
    with TableInfo<$RemindersTable, ReminderEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _notificationIdMeta =
      const VerificationMeta('notificationId');
  @override
  late final GeneratedColumn<int> notificationId = GeneratedColumn<int>(
      'notification_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _reminderTypeMeta =
      const VerificationMeta('reminderType');
  @override
  late final GeneratedColumn<String> reminderType = GeneratedColumn<String>(
      'reminder_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('daily_practice'));
  static const VerificationMeta _customMessageMeta =
      const VerificationMeta('customMessage');
  @override
  late final GeneratedColumn<String> customMessage = GeneratedColumn<String>(
      'custom_message', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isEnabledMeta =
      const VerificationMeta('isEnabled');
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
      'is_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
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
  static const VerificationMeta _weekdaysJsonMeta =
      const VerificationMeta('weekdaysJson');
  @override
  late final GeneratedColumn<String> weekdaysJson = GeneratedColumn<String>(
      'weekdays_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[1,2,3,4,5,6,7]'));
  static const VerificationMeta _frequencyMeta =
      const VerificationMeta('frequency');
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
      'frequency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('daily'));
  static const VerificationMeta _timezoneNameMeta =
      const VerificationMeta('timezoneName');
  @override
  late final GeneratedColumn<String> timezoneName = GeneratedColumn<String>(
      'timezone_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('UTC'));
  static const VerificationMeta _quietHoursEnabledMeta =
      const VerificationMeta('quietHoursEnabled');
  @override
  late final GeneratedColumn<bool> quietHoursEnabled = GeneratedColumn<bool>(
      'quiet_hours_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("quiet_hours_enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _quietStartHourMeta =
      const VerificationMeta('quietStartHour');
  @override
  late final GeneratedColumn<int> quietStartHour = GeneratedColumn<int>(
      'quiet_start_hour', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(22));
  static const VerificationMeta _quietStartMinuteMeta =
      const VerificationMeta('quietStartMinute');
  @override
  late final GeneratedColumn<int> quietStartMinute = GeneratedColumn<int>(
      'quiet_start_minute', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _quietEndHourMeta =
      const VerificationMeta('quietEndHour');
  @override
  late final GeneratedColumn<int> quietEndHour = GeneratedColumn<int>(
      'quiet_end_hour', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(7));
  static const VerificationMeta _quietEndMinuteMeta =
      const VerificationMeta('quietEndMinute');
  @override
  late final GeneratedColumn<int> quietEndMinute = GeneratedColumn<int>(
      'quiet_end_minute', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastScheduledAtMeta =
      const VerificationMeta('lastScheduledAt');
  @override
  late final GeneratedColumn<DateTime> lastScheduledAt =
      GeneratedColumn<DateTime>('last_scheduled_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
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
        notificationId,
        title,
        reminderType,
        customMessage,
        isEnabled,
        hour,
        minute,
        weekdaysJson,
        frequency,
        timezoneName,
        quietHoursEnabled,
        quietStartHour,
        quietStartMinute,
        quietEndHour,
        quietEndMinute,
        lastScheduledAt,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminders';
  @override
  VerificationContext validateIntegrity(Insertable<ReminderEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('notification_id')) {
      context.handle(
          _notificationIdMeta,
          notificationId.isAcceptableOrUnknown(
              data['notification_id']!, _notificationIdMeta));
    } else if (isInserting) {
      context.missing(_notificationIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('reminder_type')) {
      context.handle(
          _reminderTypeMeta,
          reminderType.isAcceptableOrUnknown(
              data['reminder_type']!, _reminderTypeMeta));
    }
    if (data.containsKey('custom_message')) {
      context.handle(
          _customMessageMeta,
          customMessage.isAcceptableOrUnknown(
              data['custom_message']!, _customMessageMeta));
    } else if (isInserting) {
      context.missing(_customMessageMeta);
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
    if (data.containsKey('weekdays_json')) {
      context.handle(
          _weekdaysJsonMeta,
          weekdaysJson.isAcceptableOrUnknown(
              data['weekdays_json']!, _weekdaysJsonMeta));
    }
    if (data.containsKey('frequency')) {
      context.handle(_frequencyMeta,
          frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta));
    }
    if (data.containsKey('timezone_name')) {
      context.handle(
          _timezoneNameMeta,
          timezoneName.isAcceptableOrUnknown(
              data['timezone_name']!, _timezoneNameMeta));
    }
    if (data.containsKey('quiet_hours_enabled')) {
      context.handle(
          _quietHoursEnabledMeta,
          quietHoursEnabled.isAcceptableOrUnknown(
              data['quiet_hours_enabled']!, _quietHoursEnabledMeta));
    }
    if (data.containsKey('quiet_start_hour')) {
      context.handle(
          _quietStartHourMeta,
          quietStartHour.isAcceptableOrUnknown(
              data['quiet_start_hour']!, _quietStartHourMeta));
    }
    if (data.containsKey('quiet_start_minute')) {
      context.handle(
          _quietStartMinuteMeta,
          quietStartMinute.isAcceptableOrUnknown(
              data['quiet_start_minute']!, _quietStartMinuteMeta));
    }
    if (data.containsKey('quiet_end_hour')) {
      context.handle(
          _quietEndHourMeta,
          quietEndHour.isAcceptableOrUnknown(
              data['quiet_end_hour']!, _quietEndHourMeta));
    }
    if (data.containsKey('quiet_end_minute')) {
      context.handle(
          _quietEndMinuteMeta,
          quietEndMinute.isAcceptableOrUnknown(
              data['quiet_end_minute']!, _quietEndMinuteMeta));
    }
    if (data.containsKey('last_scheduled_at')) {
      context.handle(
          _lastScheduledAtMeta,
          lastScheduledAt.isAcceptableOrUnknown(
              data['last_scheduled_at']!, _lastScheduledAtMeta));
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
  ReminderEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      notificationId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}notification_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      reminderType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reminder_type'])!,
      customMessage: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}custom_message'])!,
      isEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_enabled'])!,
      hour: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}hour'])!,
      minute: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}minute'])!,
      weekdaysJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}weekdays_json'])!,
      frequency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}frequency'])!,
      timezoneName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}timezone_name'])!,
      quietHoursEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}quiet_hours_enabled'])!,
      quietStartHour: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quiet_start_hour'])!,
      quietStartMinute: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}quiet_start_minute'])!,
      quietEndHour: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quiet_end_hour'])!,
      quietEndMinute: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quiet_end_minute'])!,
      lastScheduledAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_scheduled_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $RemindersTable createAlias(String alias) {
    return $RemindersTable(attachedDatabase, alias);
  }
}

class ReminderEntry extends DataClass implements Insertable<ReminderEntry> {
  final String id;
  final int notificationId;
  final String title;
  final String reminderType;
  final String customMessage;
  final bool isEnabled;
  final int hour;
  final int minute;
  final String weekdaysJson;
  final String frequency;
  final String timezoneName;
  final bool quietHoursEnabled;
  final int quietStartHour;
  final int quietStartMinute;
  final int quietEndHour;
  final int quietEndMinute;
  final DateTime? lastScheduledAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ReminderEntry(
      {required this.id,
      required this.notificationId,
      required this.title,
      required this.reminderType,
      required this.customMessage,
      required this.isEnabled,
      required this.hour,
      required this.minute,
      required this.weekdaysJson,
      required this.frequency,
      required this.timezoneName,
      required this.quietHoursEnabled,
      required this.quietStartHour,
      required this.quietStartMinute,
      required this.quietEndHour,
      required this.quietEndMinute,
      this.lastScheduledAt,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['notification_id'] = Variable<int>(notificationId);
    map['title'] = Variable<String>(title);
    map['reminder_type'] = Variable<String>(reminderType);
    map['custom_message'] = Variable<String>(customMessage);
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['hour'] = Variable<int>(hour);
    map['minute'] = Variable<int>(minute);
    map['weekdays_json'] = Variable<String>(weekdaysJson);
    map['frequency'] = Variable<String>(frequency);
    map['timezone_name'] = Variable<String>(timezoneName);
    map['quiet_hours_enabled'] = Variable<bool>(quietHoursEnabled);
    map['quiet_start_hour'] = Variable<int>(quietStartHour);
    map['quiet_start_minute'] = Variable<int>(quietStartMinute);
    map['quiet_end_hour'] = Variable<int>(quietEndHour);
    map['quiet_end_minute'] = Variable<int>(quietEndMinute);
    if (!nullToAbsent || lastScheduledAt != null) {
      map['last_scheduled_at'] = Variable<DateTime>(lastScheduledAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RemindersCompanion toCompanion(bool nullToAbsent) {
    return RemindersCompanion(
      id: Value(id),
      notificationId: Value(notificationId),
      title: Value(title),
      reminderType: Value(reminderType),
      customMessage: Value(customMessage),
      isEnabled: Value(isEnabled),
      hour: Value(hour),
      minute: Value(minute),
      weekdaysJson: Value(weekdaysJson),
      frequency: Value(frequency),
      timezoneName: Value(timezoneName),
      quietHoursEnabled: Value(quietHoursEnabled),
      quietStartHour: Value(quietStartHour),
      quietStartMinute: Value(quietStartMinute),
      quietEndHour: Value(quietEndHour),
      quietEndMinute: Value(quietEndMinute),
      lastScheduledAt: lastScheduledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastScheduledAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReminderEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderEntry(
      id: serializer.fromJson<String>(json['id']),
      notificationId: serializer.fromJson<int>(json['notificationId']),
      title: serializer.fromJson<String>(json['title']),
      reminderType: serializer.fromJson<String>(json['reminderType']),
      customMessage: serializer.fromJson<String>(json['customMessage']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      hour: serializer.fromJson<int>(json['hour']),
      minute: serializer.fromJson<int>(json['minute']),
      weekdaysJson: serializer.fromJson<String>(json['weekdaysJson']),
      frequency: serializer.fromJson<String>(json['frequency']),
      timezoneName: serializer.fromJson<String>(json['timezoneName']),
      quietHoursEnabled: serializer.fromJson<bool>(json['quietHoursEnabled']),
      quietStartHour: serializer.fromJson<int>(json['quietStartHour']),
      quietStartMinute: serializer.fromJson<int>(json['quietStartMinute']),
      quietEndHour: serializer.fromJson<int>(json['quietEndHour']),
      quietEndMinute: serializer.fromJson<int>(json['quietEndMinute']),
      lastScheduledAt: serializer.fromJson<DateTime?>(json['lastScheduledAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'notificationId': serializer.toJson<int>(notificationId),
      'title': serializer.toJson<String>(title),
      'reminderType': serializer.toJson<String>(reminderType),
      'customMessage': serializer.toJson<String>(customMessage),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'hour': serializer.toJson<int>(hour),
      'minute': serializer.toJson<int>(minute),
      'weekdaysJson': serializer.toJson<String>(weekdaysJson),
      'frequency': serializer.toJson<String>(frequency),
      'timezoneName': serializer.toJson<String>(timezoneName),
      'quietHoursEnabled': serializer.toJson<bool>(quietHoursEnabled),
      'quietStartHour': serializer.toJson<int>(quietStartHour),
      'quietStartMinute': serializer.toJson<int>(quietStartMinute),
      'quietEndHour': serializer.toJson<int>(quietEndHour),
      'quietEndMinute': serializer.toJson<int>(quietEndMinute),
      'lastScheduledAt': serializer.toJson<DateTime?>(lastScheduledAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ReminderEntry copyWith(
          {String? id,
          int? notificationId,
          String? title,
          String? reminderType,
          String? customMessage,
          bool? isEnabled,
          int? hour,
          int? minute,
          String? weekdaysJson,
          String? frequency,
          String? timezoneName,
          bool? quietHoursEnabled,
          int? quietStartHour,
          int? quietStartMinute,
          int? quietEndHour,
          int? quietEndMinute,
          Value<DateTime?> lastScheduledAt = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      ReminderEntry(
        id: id ?? this.id,
        notificationId: notificationId ?? this.notificationId,
        title: title ?? this.title,
        reminderType: reminderType ?? this.reminderType,
        customMessage: customMessage ?? this.customMessage,
        isEnabled: isEnabled ?? this.isEnabled,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        weekdaysJson: weekdaysJson ?? this.weekdaysJson,
        frequency: frequency ?? this.frequency,
        timezoneName: timezoneName ?? this.timezoneName,
        quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
        quietStartHour: quietStartHour ?? this.quietStartHour,
        quietStartMinute: quietStartMinute ?? this.quietStartMinute,
        quietEndHour: quietEndHour ?? this.quietEndHour,
        quietEndMinute: quietEndMinute ?? this.quietEndMinute,
        lastScheduledAt: lastScheduledAt.present
            ? lastScheduledAt.value
            : this.lastScheduledAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  ReminderEntry copyWithCompanion(RemindersCompanion data) {
    return ReminderEntry(
      id: data.id.present ? data.id.value : this.id,
      notificationId: data.notificationId.present
          ? data.notificationId.value
          : this.notificationId,
      title: data.title.present ? data.title.value : this.title,
      reminderType: data.reminderType.present
          ? data.reminderType.value
          : this.reminderType,
      customMessage: data.customMessage.present
          ? data.customMessage.value
          : this.customMessage,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      hour: data.hour.present ? data.hour.value : this.hour,
      minute: data.minute.present ? data.minute.value : this.minute,
      weekdaysJson: data.weekdaysJson.present
          ? data.weekdaysJson.value
          : this.weekdaysJson,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      timezoneName: data.timezoneName.present
          ? data.timezoneName.value
          : this.timezoneName,
      quietHoursEnabled: data.quietHoursEnabled.present
          ? data.quietHoursEnabled.value
          : this.quietHoursEnabled,
      quietStartHour: data.quietStartHour.present
          ? data.quietStartHour.value
          : this.quietStartHour,
      quietStartMinute: data.quietStartMinute.present
          ? data.quietStartMinute.value
          : this.quietStartMinute,
      quietEndHour: data.quietEndHour.present
          ? data.quietEndHour.value
          : this.quietEndHour,
      quietEndMinute: data.quietEndMinute.present
          ? data.quietEndMinute.value
          : this.quietEndMinute,
      lastScheduledAt: data.lastScheduledAt.present
          ? data.lastScheduledAt.value
          : this.lastScheduledAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderEntry(')
          ..write('id: $id, ')
          ..write('notificationId: $notificationId, ')
          ..write('title: $title, ')
          ..write('reminderType: $reminderType, ')
          ..write('customMessage: $customMessage, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('weekdaysJson: $weekdaysJson, ')
          ..write('frequency: $frequency, ')
          ..write('timezoneName: $timezoneName, ')
          ..write('quietHoursEnabled: $quietHoursEnabled, ')
          ..write('quietStartHour: $quietStartHour, ')
          ..write('quietStartMinute: $quietStartMinute, ')
          ..write('quietEndHour: $quietEndHour, ')
          ..write('quietEndMinute: $quietEndMinute, ')
          ..write('lastScheduledAt: $lastScheduledAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      notificationId,
      title,
      reminderType,
      customMessage,
      isEnabled,
      hour,
      minute,
      weekdaysJson,
      frequency,
      timezoneName,
      quietHoursEnabled,
      quietStartHour,
      quietStartMinute,
      quietEndHour,
      quietEndMinute,
      lastScheduledAt,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderEntry &&
          other.id == this.id &&
          other.notificationId == this.notificationId &&
          other.title == this.title &&
          other.reminderType == this.reminderType &&
          other.customMessage == this.customMessage &&
          other.isEnabled == this.isEnabled &&
          other.hour == this.hour &&
          other.minute == this.minute &&
          other.weekdaysJson == this.weekdaysJson &&
          other.frequency == this.frequency &&
          other.timezoneName == this.timezoneName &&
          other.quietHoursEnabled == this.quietHoursEnabled &&
          other.quietStartHour == this.quietStartHour &&
          other.quietStartMinute == this.quietStartMinute &&
          other.quietEndHour == this.quietEndHour &&
          other.quietEndMinute == this.quietEndMinute &&
          other.lastScheduledAt == this.lastScheduledAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class RemindersCompanion extends UpdateCompanion<ReminderEntry> {
  final Value<String> id;
  final Value<int> notificationId;
  final Value<String> title;
  final Value<String> reminderType;
  final Value<String> customMessage;
  final Value<bool> isEnabled;
  final Value<int> hour;
  final Value<int> minute;
  final Value<String> weekdaysJson;
  final Value<String> frequency;
  final Value<String> timezoneName;
  final Value<bool> quietHoursEnabled;
  final Value<int> quietStartHour;
  final Value<int> quietStartMinute;
  final Value<int> quietEndHour;
  final Value<int> quietEndMinute;
  final Value<DateTime?> lastScheduledAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const RemindersCompanion({
    this.id = const Value.absent(),
    this.notificationId = const Value.absent(),
    this.title = const Value.absent(),
    this.reminderType = const Value.absent(),
    this.customMessage = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.hour = const Value.absent(),
    this.minute = const Value.absent(),
    this.weekdaysJson = const Value.absent(),
    this.frequency = const Value.absent(),
    this.timezoneName = const Value.absent(),
    this.quietHoursEnabled = const Value.absent(),
    this.quietStartHour = const Value.absent(),
    this.quietStartMinute = const Value.absent(),
    this.quietEndHour = const Value.absent(),
    this.quietEndMinute = const Value.absent(),
    this.lastScheduledAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RemindersCompanion.insert({
    required String id,
    required int notificationId,
    required String title,
    this.reminderType = const Value.absent(),
    required String customMessage,
    this.isEnabled = const Value.absent(),
    this.hour = const Value.absent(),
    this.minute = const Value.absent(),
    this.weekdaysJson = const Value.absent(),
    this.frequency = const Value.absent(),
    this.timezoneName = const Value.absent(),
    this.quietHoursEnabled = const Value.absent(),
    this.quietStartHour = const Value.absent(),
    this.quietStartMinute = const Value.absent(),
    this.quietEndHour = const Value.absent(),
    this.quietEndMinute = const Value.absent(),
    this.lastScheduledAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        notificationId = Value(notificationId),
        title = Value(title),
        customMessage = Value(customMessage);
  static Insertable<ReminderEntry> custom({
    Expression<String>? id,
    Expression<int>? notificationId,
    Expression<String>? title,
    Expression<String>? reminderType,
    Expression<String>? customMessage,
    Expression<bool>? isEnabled,
    Expression<int>? hour,
    Expression<int>? minute,
    Expression<String>? weekdaysJson,
    Expression<String>? frequency,
    Expression<String>? timezoneName,
    Expression<bool>? quietHoursEnabled,
    Expression<int>? quietStartHour,
    Expression<int>? quietStartMinute,
    Expression<int>? quietEndHour,
    Expression<int>? quietEndMinute,
    Expression<DateTime>? lastScheduledAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (notificationId != null) 'notification_id': notificationId,
      if (title != null) 'title': title,
      if (reminderType != null) 'reminder_type': reminderType,
      if (customMessage != null) 'custom_message': customMessage,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (hour != null) 'hour': hour,
      if (minute != null) 'minute': minute,
      if (weekdaysJson != null) 'weekdays_json': weekdaysJson,
      if (frequency != null) 'frequency': frequency,
      if (timezoneName != null) 'timezone_name': timezoneName,
      if (quietHoursEnabled != null) 'quiet_hours_enabled': quietHoursEnabled,
      if (quietStartHour != null) 'quiet_start_hour': quietStartHour,
      if (quietStartMinute != null) 'quiet_start_minute': quietStartMinute,
      if (quietEndHour != null) 'quiet_end_hour': quietEndHour,
      if (quietEndMinute != null) 'quiet_end_minute': quietEndMinute,
      if (lastScheduledAt != null) 'last_scheduled_at': lastScheduledAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RemindersCompanion copyWith(
      {Value<String>? id,
      Value<int>? notificationId,
      Value<String>? title,
      Value<String>? reminderType,
      Value<String>? customMessage,
      Value<bool>? isEnabled,
      Value<int>? hour,
      Value<int>? minute,
      Value<String>? weekdaysJson,
      Value<String>? frequency,
      Value<String>? timezoneName,
      Value<bool>? quietHoursEnabled,
      Value<int>? quietStartHour,
      Value<int>? quietStartMinute,
      Value<int>? quietEndHour,
      Value<int>? quietEndMinute,
      Value<DateTime?>? lastScheduledAt,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return RemindersCompanion(
      id: id ?? this.id,
      notificationId: notificationId ?? this.notificationId,
      title: title ?? this.title,
      reminderType: reminderType ?? this.reminderType,
      customMessage: customMessage ?? this.customMessage,
      isEnabled: isEnabled ?? this.isEnabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      weekdaysJson: weekdaysJson ?? this.weekdaysJson,
      frequency: frequency ?? this.frequency,
      timezoneName: timezoneName ?? this.timezoneName,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietStartHour: quietStartHour ?? this.quietStartHour,
      quietStartMinute: quietStartMinute ?? this.quietStartMinute,
      quietEndHour: quietEndHour ?? this.quietEndHour,
      quietEndMinute: quietEndMinute ?? this.quietEndMinute,
      lastScheduledAt: lastScheduledAt ?? this.lastScheduledAt,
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
    if (notificationId.present) {
      map['notification_id'] = Variable<int>(notificationId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (reminderType.present) {
      map['reminder_type'] = Variable<String>(reminderType.value);
    }
    if (customMessage.present) {
      map['custom_message'] = Variable<String>(customMessage.value);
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
    if (weekdaysJson.present) {
      map['weekdays_json'] = Variable<String>(weekdaysJson.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (timezoneName.present) {
      map['timezone_name'] = Variable<String>(timezoneName.value);
    }
    if (quietHoursEnabled.present) {
      map['quiet_hours_enabled'] = Variable<bool>(quietHoursEnabled.value);
    }
    if (quietStartHour.present) {
      map['quiet_start_hour'] = Variable<int>(quietStartHour.value);
    }
    if (quietStartMinute.present) {
      map['quiet_start_minute'] = Variable<int>(quietStartMinute.value);
    }
    if (quietEndHour.present) {
      map['quiet_end_hour'] = Variable<int>(quietEndHour.value);
    }
    if (quietEndMinute.present) {
      map['quiet_end_minute'] = Variable<int>(quietEndMinute.value);
    }
    if (lastScheduledAt.present) {
      map['last_scheduled_at'] = Variable<DateTime>(lastScheduledAt.value);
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
    return (StringBuffer('RemindersCompanion(')
          ..write('id: $id, ')
          ..write('notificationId: $notificationId, ')
          ..write('title: $title, ')
          ..write('reminderType: $reminderType, ')
          ..write('customMessage: $customMessage, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('weekdaysJson: $weekdaysJson, ')
          ..write('frequency: $frequency, ')
          ..write('timezoneName: $timezoneName, ')
          ..write('quietHoursEnabled: $quietHoursEnabled, ')
          ..write('quietStartHour: $quietStartHour, ')
          ..write('quietStartMinute: $quietStartMinute, ')
          ..write('quietEndHour: $quietEndHour, ')
          ..write('quietEndMinute: $quietEndMinute, ')
          ..write('lastScheduledAt: $lastScheduledAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReminderPreferencesTable extends ReminderPreferences
    with TableInfo<$ReminderPreferencesTable, ReminderPreferenceEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReminderPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('default'));
  static const VerificationMeta _dailyFocusEnabledMeta =
      const VerificationMeta('dailyFocusEnabled');
  @override
  late final GeneratedColumn<bool> dailyFocusEnabled = GeneratedColumn<bool>(
      'daily_focus_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("daily_focus_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _dailyFocusHourMeta =
      const VerificationMeta('dailyFocusHour');
  @override
  late final GeneratedColumn<int> dailyFocusHour = GeneratedColumn<int>(
      'daily_focus_hour', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(9));
  static const VerificationMeta _dailyFocusMinuteMeta =
      const VerificationMeta('dailyFocusMinute');
  @override
  late final GeneratedColumn<int> dailyFocusMinute = GeneratedColumn<int>(
      'daily_focus_minute', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _motivationEnabledMeta =
      const VerificationMeta('motivationEnabled');
  @override
  late final GeneratedColumn<bool> motivationEnabled = GeneratedColumn<bool>(
      'motivation_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("motivation_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _motivationFrequencyMeta =
      const VerificationMeta('motivationFrequency');
  @override
  late final GeneratedColumn<String> motivationFrequency =
      GeneratedColumn<String>('motivation_frequency', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('every_2_hours'));
  static const VerificationMeta _quietHoursEnabledMeta =
      const VerificationMeta('quietHoursEnabled');
  @override
  late final GeneratedColumn<bool> quietHoursEnabled = GeneratedColumn<bool>(
      'quiet_hours_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("quiet_hours_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _quietStartHourMeta =
      const VerificationMeta('quietStartHour');
  @override
  late final GeneratedColumn<int> quietStartHour = GeneratedColumn<int>(
      'quiet_start_hour', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(22));
  static const VerificationMeta _quietStartMinuteMeta =
      const VerificationMeta('quietStartMinute');
  @override
  late final GeneratedColumn<int> quietStartMinute = GeneratedColumn<int>(
      'quiet_start_minute', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _quietEndHourMeta =
      const VerificationMeta('quietEndHour');
  @override
  late final GeneratedColumn<int> quietEndHour = GeneratedColumn<int>(
      'quiet_end_hour', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(7));
  static const VerificationMeta _quietEndMinuteMeta =
      const VerificationMeta('quietEndMinute');
  @override
  late final GeneratedColumn<int> quietEndMinute = GeneratedColumn<int>(
      'quiet_end_minute', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _smsEnabledMeta =
      const VerificationMeta('smsEnabled');
  @override
  late final GeneratedColumn<bool> smsEnabled = GeneratedColumn<bool>(
      'sms_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("sms_enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _smsConsentGrantedMeta =
      const VerificationMeta('smsConsentGranted');
  @override
  late final GeneratedColumn<bool> smsConsentGranted = GeneratedColumn<bool>(
      'sms_consent_granted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("sms_consent_granted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _smsPhoneNumberMeta =
      const VerificationMeta('smsPhoneNumber');
  @override
  late final GeneratedColumn<String> smsPhoneNumber = GeneratedColumn<String>(
      'sms_phone_number', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _timezoneNameMeta =
      const VerificationMeta('timezoneName');
  @override
  late final GeneratedColumn<String> timezoneName = GeneratedColumn<String>(
      'timezone_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('UTC'));
  static const VerificationMeta _lastMotivationIndexMeta =
      const VerificationMeta('lastMotivationIndex');
  @override
  late final GeneratedColumn<int> lastMotivationIndex = GeneratedColumn<int>(
      'last_motivation_index', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastDailyScheduledAtMeta =
      const VerificationMeta('lastDailyScheduledAt');
  @override
  late final GeneratedColumn<DateTime> lastDailyScheduledAt =
      GeneratedColumn<DateTime>('last_daily_scheduled_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lastMotivationScheduledAtMeta =
      const VerificationMeta('lastMotivationScheduledAt');
  @override
  late final GeneratedColumn<DateTime> lastMotivationScheduledAt =
      GeneratedColumn<DateTime>(
          'last_motivation_scheduled_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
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
        dailyFocusEnabled,
        dailyFocusHour,
        dailyFocusMinute,
        motivationEnabled,
        motivationFrequency,
        quietHoursEnabled,
        quietStartHour,
        quietStartMinute,
        quietEndHour,
        quietEndMinute,
        smsEnabled,
        smsConsentGranted,
        smsPhoneNumber,
        timezoneName,
        lastMotivationIndex,
        lastDailyScheduledAt,
        lastMotivationScheduledAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminder_preferences';
  @override
  VerificationContext validateIntegrity(
      Insertable<ReminderPreferenceEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('daily_focus_enabled')) {
      context.handle(
          _dailyFocusEnabledMeta,
          dailyFocusEnabled.isAcceptableOrUnknown(
              data['daily_focus_enabled']!, _dailyFocusEnabledMeta));
    }
    if (data.containsKey('daily_focus_hour')) {
      context.handle(
          _dailyFocusHourMeta,
          dailyFocusHour.isAcceptableOrUnknown(
              data['daily_focus_hour']!, _dailyFocusHourMeta));
    }
    if (data.containsKey('daily_focus_minute')) {
      context.handle(
          _dailyFocusMinuteMeta,
          dailyFocusMinute.isAcceptableOrUnknown(
              data['daily_focus_minute']!, _dailyFocusMinuteMeta));
    }
    if (data.containsKey('motivation_enabled')) {
      context.handle(
          _motivationEnabledMeta,
          motivationEnabled.isAcceptableOrUnknown(
              data['motivation_enabled']!, _motivationEnabledMeta));
    }
    if (data.containsKey('motivation_frequency')) {
      context.handle(
          _motivationFrequencyMeta,
          motivationFrequency.isAcceptableOrUnknown(
              data['motivation_frequency']!, _motivationFrequencyMeta));
    }
    if (data.containsKey('quiet_hours_enabled')) {
      context.handle(
          _quietHoursEnabledMeta,
          quietHoursEnabled.isAcceptableOrUnknown(
              data['quiet_hours_enabled']!, _quietHoursEnabledMeta));
    }
    if (data.containsKey('quiet_start_hour')) {
      context.handle(
          _quietStartHourMeta,
          quietStartHour.isAcceptableOrUnknown(
              data['quiet_start_hour']!, _quietStartHourMeta));
    }
    if (data.containsKey('quiet_start_minute')) {
      context.handle(
          _quietStartMinuteMeta,
          quietStartMinute.isAcceptableOrUnknown(
              data['quiet_start_minute']!, _quietStartMinuteMeta));
    }
    if (data.containsKey('quiet_end_hour')) {
      context.handle(
          _quietEndHourMeta,
          quietEndHour.isAcceptableOrUnknown(
              data['quiet_end_hour']!, _quietEndHourMeta));
    }
    if (data.containsKey('quiet_end_minute')) {
      context.handle(
          _quietEndMinuteMeta,
          quietEndMinute.isAcceptableOrUnknown(
              data['quiet_end_minute']!, _quietEndMinuteMeta));
    }
    if (data.containsKey('sms_enabled')) {
      context.handle(
          _smsEnabledMeta,
          smsEnabled.isAcceptableOrUnknown(
              data['sms_enabled']!, _smsEnabledMeta));
    }
    if (data.containsKey('sms_consent_granted')) {
      context.handle(
          _smsConsentGrantedMeta,
          smsConsentGranted.isAcceptableOrUnknown(
              data['sms_consent_granted']!, _smsConsentGrantedMeta));
    }
    if (data.containsKey('sms_phone_number')) {
      context.handle(
          _smsPhoneNumberMeta,
          smsPhoneNumber.isAcceptableOrUnknown(
              data['sms_phone_number']!, _smsPhoneNumberMeta));
    }
    if (data.containsKey('timezone_name')) {
      context.handle(
          _timezoneNameMeta,
          timezoneName.isAcceptableOrUnknown(
              data['timezone_name']!, _timezoneNameMeta));
    }
    if (data.containsKey('last_motivation_index')) {
      context.handle(
          _lastMotivationIndexMeta,
          lastMotivationIndex.isAcceptableOrUnknown(
              data['last_motivation_index']!, _lastMotivationIndexMeta));
    }
    if (data.containsKey('last_daily_scheduled_at')) {
      context.handle(
          _lastDailyScheduledAtMeta,
          lastDailyScheduledAt.isAcceptableOrUnknown(
              data['last_daily_scheduled_at']!, _lastDailyScheduledAtMeta));
    }
    if (data.containsKey('last_motivation_scheduled_at')) {
      context.handle(
          _lastMotivationScheduledAtMeta,
          lastMotivationScheduledAt.isAcceptableOrUnknown(
              data['last_motivation_scheduled_at']!,
              _lastMotivationScheduledAtMeta));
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
  ReminderPreferenceEntry map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderPreferenceEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      dailyFocusEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}daily_focus_enabled'])!,
      dailyFocusHour: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}daily_focus_hour'])!,
      dailyFocusMinute: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}daily_focus_minute'])!,
      motivationEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}motivation_enabled'])!,
      motivationFrequency: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}motivation_frequency'])!,
      quietHoursEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}quiet_hours_enabled'])!,
      quietStartHour: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quiet_start_hour'])!,
      quietStartMinute: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}quiet_start_minute'])!,
      quietEndHour: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quiet_end_hour'])!,
      quietEndMinute: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quiet_end_minute'])!,
      smsEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}sms_enabled'])!,
      smsConsentGranted: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}sms_consent_granted'])!,
      smsPhoneNumber: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}sms_phone_number']),
      timezoneName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}timezone_name'])!,
      lastMotivationIndex: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}last_motivation_index'])!,
      lastDailyScheduledAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}last_daily_scheduled_at']),
      lastMotivationScheduledAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}last_motivation_scheduled_at']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $ReminderPreferencesTable createAlias(String alias) {
    return $ReminderPreferencesTable(attachedDatabase, alias);
  }
}

class ReminderPreferenceEntry extends DataClass
    implements Insertable<ReminderPreferenceEntry> {
  final String id;
  final bool dailyFocusEnabled;
  final int dailyFocusHour;
  final int dailyFocusMinute;
  final bool motivationEnabled;
  final String motivationFrequency;
  final bool quietHoursEnabled;
  final int quietStartHour;
  final int quietStartMinute;
  final int quietEndHour;
  final int quietEndMinute;
  final bool smsEnabled;
  final bool smsConsentGranted;
  final String? smsPhoneNumber;
  final String timezoneName;
  final int lastMotivationIndex;
  final DateTime? lastDailyScheduledAt;
  final DateTime? lastMotivationScheduledAt;
  final DateTime updatedAt;
  const ReminderPreferenceEntry(
      {required this.id,
      required this.dailyFocusEnabled,
      required this.dailyFocusHour,
      required this.dailyFocusMinute,
      required this.motivationEnabled,
      required this.motivationFrequency,
      required this.quietHoursEnabled,
      required this.quietStartHour,
      required this.quietStartMinute,
      required this.quietEndHour,
      required this.quietEndMinute,
      required this.smsEnabled,
      required this.smsConsentGranted,
      this.smsPhoneNumber,
      required this.timezoneName,
      required this.lastMotivationIndex,
      this.lastDailyScheduledAt,
      this.lastMotivationScheduledAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['daily_focus_enabled'] = Variable<bool>(dailyFocusEnabled);
    map['daily_focus_hour'] = Variable<int>(dailyFocusHour);
    map['daily_focus_minute'] = Variable<int>(dailyFocusMinute);
    map['motivation_enabled'] = Variable<bool>(motivationEnabled);
    map['motivation_frequency'] = Variable<String>(motivationFrequency);
    map['quiet_hours_enabled'] = Variable<bool>(quietHoursEnabled);
    map['quiet_start_hour'] = Variable<int>(quietStartHour);
    map['quiet_start_minute'] = Variable<int>(quietStartMinute);
    map['quiet_end_hour'] = Variable<int>(quietEndHour);
    map['quiet_end_minute'] = Variable<int>(quietEndMinute);
    map['sms_enabled'] = Variable<bool>(smsEnabled);
    map['sms_consent_granted'] = Variable<bool>(smsConsentGranted);
    if (!nullToAbsent || smsPhoneNumber != null) {
      map['sms_phone_number'] = Variable<String>(smsPhoneNumber);
    }
    map['timezone_name'] = Variable<String>(timezoneName);
    map['last_motivation_index'] = Variable<int>(lastMotivationIndex);
    if (!nullToAbsent || lastDailyScheduledAt != null) {
      map['last_daily_scheduled_at'] = Variable<DateTime>(lastDailyScheduledAt);
    }
    if (!nullToAbsent || lastMotivationScheduledAt != null) {
      map['last_motivation_scheduled_at'] =
          Variable<DateTime>(lastMotivationScheduledAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ReminderPreferencesCompanion toCompanion(bool nullToAbsent) {
    return ReminderPreferencesCompanion(
      id: Value(id),
      dailyFocusEnabled: Value(dailyFocusEnabled),
      dailyFocusHour: Value(dailyFocusHour),
      dailyFocusMinute: Value(dailyFocusMinute),
      motivationEnabled: Value(motivationEnabled),
      motivationFrequency: Value(motivationFrequency),
      quietHoursEnabled: Value(quietHoursEnabled),
      quietStartHour: Value(quietStartHour),
      quietStartMinute: Value(quietStartMinute),
      quietEndHour: Value(quietEndHour),
      quietEndMinute: Value(quietEndMinute),
      smsEnabled: Value(smsEnabled),
      smsConsentGranted: Value(smsConsentGranted),
      smsPhoneNumber: smsPhoneNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(smsPhoneNumber),
      timezoneName: Value(timezoneName),
      lastMotivationIndex: Value(lastMotivationIndex),
      lastDailyScheduledAt: lastDailyScheduledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastDailyScheduledAt),
      lastMotivationScheduledAt:
          lastMotivationScheduledAt == null && nullToAbsent
              ? const Value.absent()
              : Value(lastMotivationScheduledAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReminderPreferenceEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderPreferenceEntry(
      id: serializer.fromJson<String>(json['id']),
      dailyFocusEnabled: serializer.fromJson<bool>(json['dailyFocusEnabled']),
      dailyFocusHour: serializer.fromJson<int>(json['dailyFocusHour']),
      dailyFocusMinute: serializer.fromJson<int>(json['dailyFocusMinute']),
      motivationEnabled: serializer.fromJson<bool>(json['motivationEnabled']),
      motivationFrequency:
          serializer.fromJson<String>(json['motivationFrequency']),
      quietHoursEnabled: serializer.fromJson<bool>(json['quietHoursEnabled']),
      quietStartHour: serializer.fromJson<int>(json['quietStartHour']),
      quietStartMinute: serializer.fromJson<int>(json['quietStartMinute']),
      quietEndHour: serializer.fromJson<int>(json['quietEndHour']),
      quietEndMinute: serializer.fromJson<int>(json['quietEndMinute']),
      smsEnabled: serializer.fromJson<bool>(json['smsEnabled']),
      smsConsentGranted: serializer.fromJson<bool>(json['smsConsentGranted']),
      smsPhoneNumber: serializer.fromJson<String?>(json['smsPhoneNumber']),
      timezoneName: serializer.fromJson<String>(json['timezoneName']),
      lastMotivationIndex:
          serializer.fromJson<int>(json['lastMotivationIndex']),
      lastDailyScheduledAt:
          serializer.fromJson<DateTime?>(json['lastDailyScheduledAt']),
      lastMotivationScheduledAt:
          serializer.fromJson<DateTime?>(json['lastMotivationScheduledAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dailyFocusEnabled': serializer.toJson<bool>(dailyFocusEnabled),
      'dailyFocusHour': serializer.toJson<int>(dailyFocusHour),
      'dailyFocusMinute': serializer.toJson<int>(dailyFocusMinute),
      'motivationEnabled': serializer.toJson<bool>(motivationEnabled),
      'motivationFrequency': serializer.toJson<String>(motivationFrequency),
      'quietHoursEnabled': serializer.toJson<bool>(quietHoursEnabled),
      'quietStartHour': serializer.toJson<int>(quietStartHour),
      'quietStartMinute': serializer.toJson<int>(quietStartMinute),
      'quietEndHour': serializer.toJson<int>(quietEndHour),
      'quietEndMinute': serializer.toJson<int>(quietEndMinute),
      'smsEnabled': serializer.toJson<bool>(smsEnabled),
      'smsConsentGranted': serializer.toJson<bool>(smsConsentGranted),
      'smsPhoneNumber': serializer.toJson<String?>(smsPhoneNumber),
      'timezoneName': serializer.toJson<String>(timezoneName),
      'lastMotivationIndex': serializer.toJson<int>(lastMotivationIndex),
      'lastDailyScheduledAt':
          serializer.toJson<DateTime?>(lastDailyScheduledAt),
      'lastMotivationScheduledAt':
          serializer.toJson<DateTime?>(lastMotivationScheduledAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ReminderPreferenceEntry copyWith(
          {String? id,
          bool? dailyFocusEnabled,
          int? dailyFocusHour,
          int? dailyFocusMinute,
          bool? motivationEnabled,
          String? motivationFrequency,
          bool? quietHoursEnabled,
          int? quietStartHour,
          int? quietStartMinute,
          int? quietEndHour,
          int? quietEndMinute,
          bool? smsEnabled,
          bool? smsConsentGranted,
          Value<String?> smsPhoneNumber = const Value.absent(),
          String? timezoneName,
          int? lastMotivationIndex,
          Value<DateTime?> lastDailyScheduledAt = const Value.absent(),
          Value<DateTime?> lastMotivationScheduledAt = const Value.absent(),
          DateTime? updatedAt}) =>
      ReminderPreferenceEntry(
        id: id ?? this.id,
        dailyFocusEnabled: dailyFocusEnabled ?? this.dailyFocusEnabled,
        dailyFocusHour: dailyFocusHour ?? this.dailyFocusHour,
        dailyFocusMinute: dailyFocusMinute ?? this.dailyFocusMinute,
        motivationEnabled: motivationEnabled ?? this.motivationEnabled,
        motivationFrequency: motivationFrequency ?? this.motivationFrequency,
        quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
        quietStartHour: quietStartHour ?? this.quietStartHour,
        quietStartMinute: quietStartMinute ?? this.quietStartMinute,
        quietEndHour: quietEndHour ?? this.quietEndHour,
        quietEndMinute: quietEndMinute ?? this.quietEndMinute,
        smsEnabled: smsEnabled ?? this.smsEnabled,
        smsConsentGranted: smsConsentGranted ?? this.smsConsentGranted,
        smsPhoneNumber:
            smsPhoneNumber.present ? smsPhoneNumber.value : this.smsPhoneNumber,
        timezoneName: timezoneName ?? this.timezoneName,
        lastMotivationIndex: lastMotivationIndex ?? this.lastMotivationIndex,
        lastDailyScheduledAt: lastDailyScheduledAt.present
            ? lastDailyScheduledAt.value
            : this.lastDailyScheduledAt,
        lastMotivationScheduledAt: lastMotivationScheduledAt.present
            ? lastMotivationScheduledAt.value
            : this.lastMotivationScheduledAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  ReminderPreferenceEntry copyWithCompanion(ReminderPreferencesCompanion data) {
    return ReminderPreferenceEntry(
      id: data.id.present ? data.id.value : this.id,
      dailyFocusEnabled: data.dailyFocusEnabled.present
          ? data.dailyFocusEnabled.value
          : this.dailyFocusEnabled,
      dailyFocusHour: data.dailyFocusHour.present
          ? data.dailyFocusHour.value
          : this.dailyFocusHour,
      dailyFocusMinute: data.dailyFocusMinute.present
          ? data.dailyFocusMinute.value
          : this.dailyFocusMinute,
      motivationEnabled: data.motivationEnabled.present
          ? data.motivationEnabled.value
          : this.motivationEnabled,
      motivationFrequency: data.motivationFrequency.present
          ? data.motivationFrequency.value
          : this.motivationFrequency,
      quietHoursEnabled: data.quietHoursEnabled.present
          ? data.quietHoursEnabled.value
          : this.quietHoursEnabled,
      quietStartHour: data.quietStartHour.present
          ? data.quietStartHour.value
          : this.quietStartHour,
      quietStartMinute: data.quietStartMinute.present
          ? data.quietStartMinute.value
          : this.quietStartMinute,
      quietEndHour: data.quietEndHour.present
          ? data.quietEndHour.value
          : this.quietEndHour,
      quietEndMinute: data.quietEndMinute.present
          ? data.quietEndMinute.value
          : this.quietEndMinute,
      smsEnabled:
          data.smsEnabled.present ? data.smsEnabled.value : this.smsEnabled,
      smsConsentGranted: data.smsConsentGranted.present
          ? data.smsConsentGranted.value
          : this.smsConsentGranted,
      smsPhoneNumber: data.smsPhoneNumber.present
          ? data.smsPhoneNumber.value
          : this.smsPhoneNumber,
      timezoneName: data.timezoneName.present
          ? data.timezoneName.value
          : this.timezoneName,
      lastMotivationIndex: data.lastMotivationIndex.present
          ? data.lastMotivationIndex.value
          : this.lastMotivationIndex,
      lastDailyScheduledAt: data.lastDailyScheduledAt.present
          ? data.lastDailyScheduledAt.value
          : this.lastDailyScheduledAt,
      lastMotivationScheduledAt: data.lastMotivationScheduledAt.present
          ? data.lastMotivationScheduledAt.value
          : this.lastMotivationScheduledAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderPreferenceEntry(')
          ..write('id: $id, ')
          ..write('dailyFocusEnabled: $dailyFocusEnabled, ')
          ..write('dailyFocusHour: $dailyFocusHour, ')
          ..write('dailyFocusMinute: $dailyFocusMinute, ')
          ..write('motivationEnabled: $motivationEnabled, ')
          ..write('motivationFrequency: $motivationFrequency, ')
          ..write('quietHoursEnabled: $quietHoursEnabled, ')
          ..write('quietStartHour: $quietStartHour, ')
          ..write('quietStartMinute: $quietStartMinute, ')
          ..write('quietEndHour: $quietEndHour, ')
          ..write('quietEndMinute: $quietEndMinute, ')
          ..write('smsEnabled: $smsEnabled, ')
          ..write('smsConsentGranted: $smsConsentGranted, ')
          ..write('smsPhoneNumber: $smsPhoneNumber, ')
          ..write('timezoneName: $timezoneName, ')
          ..write('lastMotivationIndex: $lastMotivationIndex, ')
          ..write('lastDailyScheduledAt: $lastDailyScheduledAt, ')
          ..write('lastMotivationScheduledAt: $lastMotivationScheduledAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      dailyFocusEnabled,
      dailyFocusHour,
      dailyFocusMinute,
      motivationEnabled,
      motivationFrequency,
      quietHoursEnabled,
      quietStartHour,
      quietStartMinute,
      quietEndHour,
      quietEndMinute,
      smsEnabled,
      smsConsentGranted,
      smsPhoneNumber,
      timezoneName,
      lastMotivationIndex,
      lastDailyScheduledAt,
      lastMotivationScheduledAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderPreferenceEntry &&
          other.id == this.id &&
          other.dailyFocusEnabled == this.dailyFocusEnabled &&
          other.dailyFocusHour == this.dailyFocusHour &&
          other.dailyFocusMinute == this.dailyFocusMinute &&
          other.motivationEnabled == this.motivationEnabled &&
          other.motivationFrequency == this.motivationFrequency &&
          other.quietHoursEnabled == this.quietHoursEnabled &&
          other.quietStartHour == this.quietStartHour &&
          other.quietStartMinute == this.quietStartMinute &&
          other.quietEndHour == this.quietEndHour &&
          other.quietEndMinute == this.quietEndMinute &&
          other.smsEnabled == this.smsEnabled &&
          other.smsConsentGranted == this.smsConsentGranted &&
          other.smsPhoneNumber == this.smsPhoneNumber &&
          other.timezoneName == this.timezoneName &&
          other.lastMotivationIndex == this.lastMotivationIndex &&
          other.lastDailyScheduledAt == this.lastDailyScheduledAt &&
          other.lastMotivationScheduledAt == this.lastMotivationScheduledAt &&
          other.updatedAt == this.updatedAt);
}

class ReminderPreferencesCompanion
    extends UpdateCompanion<ReminderPreferenceEntry> {
  final Value<String> id;
  final Value<bool> dailyFocusEnabled;
  final Value<int> dailyFocusHour;
  final Value<int> dailyFocusMinute;
  final Value<bool> motivationEnabled;
  final Value<String> motivationFrequency;
  final Value<bool> quietHoursEnabled;
  final Value<int> quietStartHour;
  final Value<int> quietStartMinute;
  final Value<int> quietEndHour;
  final Value<int> quietEndMinute;
  final Value<bool> smsEnabled;
  final Value<bool> smsConsentGranted;
  final Value<String?> smsPhoneNumber;
  final Value<String> timezoneName;
  final Value<int> lastMotivationIndex;
  final Value<DateTime?> lastDailyScheduledAt;
  final Value<DateTime?> lastMotivationScheduledAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ReminderPreferencesCompanion({
    this.id = const Value.absent(),
    this.dailyFocusEnabled = const Value.absent(),
    this.dailyFocusHour = const Value.absent(),
    this.dailyFocusMinute = const Value.absent(),
    this.motivationEnabled = const Value.absent(),
    this.motivationFrequency = const Value.absent(),
    this.quietHoursEnabled = const Value.absent(),
    this.quietStartHour = const Value.absent(),
    this.quietStartMinute = const Value.absent(),
    this.quietEndHour = const Value.absent(),
    this.quietEndMinute = const Value.absent(),
    this.smsEnabled = const Value.absent(),
    this.smsConsentGranted = const Value.absent(),
    this.smsPhoneNumber = const Value.absent(),
    this.timezoneName = const Value.absent(),
    this.lastMotivationIndex = const Value.absent(),
    this.lastDailyScheduledAt = const Value.absent(),
    this.lastMotivationScheduledAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReminderPreferencesCompanion.insert({
    this.id = const Value.absent(),
    this.dailyFocusEnabled = const Value.absent(),
    this.dailyFocusHour = const Value.absent(),
    this.dailyFocusMinute = const Value.absent(),
    this.motivationEnabled = const Value.absent(),
    this.motivationFrequency = const Value.absent(),
    this.quietHoursEnabled = const Value.absent(),
    this.quietStartHour = const Value.absent(),
    this.quietStartMinute = const Value.absent(),
    this.quietEndHour = const Value.absent(),
    this.quietEndMinute = const Value.absent(),
    this.smsEnabled = const Value.absent(),
    this.smsConsentGranted = const Value.absent(),
    this.smsPhoneNumber = const Value.absent(),
    this.timezoneName = const Value.absent(),
    this.lastMotivationIndex = const Value.absent(),
    this.lastDailyScheduledAt = const Value.absent(),
    this.lastMotivationScheduledAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  static Insertable<ReminderPreferenceEntry> custom({
    Expression<String>? id,
    Expression<bool>? dailyFocusEnabled,
    Expression<int>? dailyFocusHour,
    Expression<int>? dailyFocusMinute,
    Expression<bool>? motivationEnabled,
    Expression<String>? motivationFrequency,
    Expression<bool>? quietHoursEnabled,
    Expression<int>? quietStartHour,
    Expression<int>? quietStartMinute,
    Expression<int>? quietEndHour,
    Expression<int>? quietEndMinute,
    Expression<bool>? smsEnabled,
    Expression<bool>? smsConsentGranted,
    Expression<String>? smsPhoneNumber,
    Expression<String>? timezoneName,
    Expression<int>? lastMotivationIndex,
    Expression<DateTime>? lastDailyScheduledAt,
    Expression<DateTime>? lastMotivationScheduledAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dailyFocusEnabled != null) 'daily_focus_enabled': dailyFocusEnabled,
      if (dailyFocusHour != null) 'daily_focus_hour': dailyFocusHour,
      if (dailyFocusMinute != null) 'daily_focus_minute': dailyFocusMinute,
      if (motivationEnabled != null) 'motivation_enabled': motivationEnabled,
      if (motivationFrequency != null)
        'motivation_frequency': motivationFrequency,
      if (quietHoursEnabled != null) 'quiet_hours_enabled': quietHoursEnabled,
      if (quietStartHour != null) 'quiet_start_hour': quietStartHour,
      if (quietStartMinute != null) 'quiet_start_minute': quietStartMinute,
      if (quietEndHour != null) 'quiet_end_hour': quietEndHour,
      if (quietEndMinute != null) 'quiet_end_minute': quietEndMinute,
      if (smsEnabled != null) 'sms_enabled': smsEnabled,
      if (smsConsentGranted != null) 'sms_consent_granted': smsConsentGranted,
      if (smsPhoneNumber != null) 'sms_phone_number': smsPhoneNumber,
      if (timezoneName != null) 'timezone_name': timezoneName,
      if (lastMotivationIndex != null)
        'last_motivation_index': lastMotivationIndex,
      if (lastDailyScheduledAt != null)
        'last_daily_scheduled_at': lastDailyScheduledAt,
      if (lastMotivationScheduledAt != null)
        'last_motivation_scheduled_at': lastMotivationScheduledAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReminderPreferencesCompanion copyWith(
      {Value<String>? id,
      Value<bool>? dailyFocusEnabled,
      Value<int>? dailyFocusHour,
      Value<int>? dailyFocusMinute,
      Value<bool>? motivationEnabled,
      Value<String>? motivationFrequency,
      Value<bool>? quietHoursEnabled,
      Value<int>? quietStartHour,
      Value<int>? quietStartMinute,
      Value<int>? quietEndHour,
      Value<int>? quietEndMinute,
      Value<bool>? smsEnabled,
      Value<bool>? smsConsentGranted,
      Value<String?>? smsPhoneNumber,
      Value<String>? timezoneName,
      Value<int>? lastMotivationIndex,
      Value<DateTime?>? lastDailyScheduledAt,
      Value<DateTime?>? lastMotivationScheduledAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return ReminderPreferencesCompanion(
      id: id ?? this.id,
      dailyFocusEnabled: dailyFocusEnabled ?? this.dailyFocusEnabled,
      dailyFocusHour: dailyFocusHour ?? this.dailyFocusHour,
      dailyFocusMinute: dailyFocusMinute ?? this.dailyFocusMinute,
      motivationEnabled: motivationEnabled ?? this.motivationEnabled,
      motivationFrequency: motivationFrequency ?? this.motivationFrequency,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietStartHour: quietStartHour ?? this.quietStartHour,
      quietStartMinute: quietStartMinute ?? this.quietStartMinute,
      quietEndHour: quietEndHour ?? this.quietEndHour,
      quietEndMinute: quietEndMinute ?? this.quietEndMinute,
      smsEnabled: smsEnabled ?? this.smsEnabled,
      smsConsentGranted: smsConsentGranted ?? this.smsConsentGranted,
      smsPhoneNumber: smsPhoneNumber ?? this.smsPhoneNumber,
      timezoneName: timezoneName ?? this.timezoneName,
      lastMotivationIndex: lastMotivationIndex ?? this.lastMotivationIndex,
      lastDailyScheduledAt: lastDailyScheduledAt ?? this.lastDailyScheduledAt,
      lastMotivationScheduledAt:
          lastMotivationScheduledAt ?? this.lastMotivationScheduledAt,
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
    if (dailyFocusEnabled.present) {
      map['daily_focus_enabled'] = Variable<bool>(dailyFocusEnabled.value);
    }
    if (dailyFocusHour.present) {
      map['daily_focus_hour'] = Variable<int>(dailyFocusHour.value);
    }
    if (dailyFocusMinute.present) {
      map['daily_focus_minute'] = Variable<int>(dailyFocusMinute.value);
    }
    if (motivationEnabled.present) {
      map['motivation_enabled'] = Variable<bool>(motivationEnabled.value);
    }
    if (motivationFrequency.present) {
      map['motivation_frequency'] = Variable<String>(motivationFrequency.value);
    }
    if (quietHoursEnabled.present) {
      map['quiet_hours_enabled'] = Variable<bool>(quietHoursEnabled.value);
    }
    if (quietStartHour.present) {
      map['quiet_start_hour'] = Variable<int>(quietStartHour.value);
    }
    if (quietStartMinute.present) {
      map['quiet_start_minute'] = Variable<int>(quietStartMinute.value);
    }
    if (quietEndHour.present) {
      map['quiet_end_hour'] = Variable<int>(quietEndHour.value);
    }
    if (quietEndMinute.present) {
      map['quiet_end_minute'] = Variable<int>(quietEndMinute.value);
    }
    if (smsEnabled.present) {
      map['sms_enabled'] = Variable<bool>(smsEnabled.value);
    }
    if (smsConsentGranted.present) {
      map['sms_consent_granted'] = Variable<bool>(smsConsentGranted.value);
    }
    if (smsPhoneNumber.present) {
      map['sms_phone_number'] = Variable<String>(smsPhoneNumber.value);
    }
    if (timezoneName.present) {
      map['timezone_name'] = Variable<String>(timezoneName.value);
    }
    if (lastMotivationIndex.present) {
      map['last_motivation_index'] = Variable<int>(lastMotivationIndex.value);
    }
    if (lastDailyScheduledAt.present) {
      map['last_daily_scheduled_at'] =
          Variable<DateTime>(lastDailyScheduledAt.value);
    }
    if (lastMotivationScheduledAt.present) {
      map['last_motivation_scheduled_at'] =
          Variable<DateTime>(lastMotivationScheduledAt.value);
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
    return (StringBuffer('ReminderPreferencesCompanion(')
          ..write('id: $id, ')
          ..write('dailyFocusEnabled: $dailyFocusEnabled, ')
          ..write('dailyFocusHour: $dailyFocusHour, ')
          ..write('dailyFocusMinute: $dailyFocusMinute, ')
          ..write('motivationEnabled: $motivationEnabled, ')
          ..write('motivationFrequency: $motivationFrequency, ')
          ..write('quietHoursEnabled: $quietHoursEnabled, ')
          ..write('quietStartHour: $quietStartHour, ')
          ..write('quietStartMinute: $quietStartMinute, ')
          ..write('quietEndHour: $quietEndHour, ')
          ..write('quietEndMinute: $quietEndMinute, ')
          ..write('smsEnabled: $smsEnabled, ')
          ..write('smsConsentGranted: $smsConsentGranted, ')
          ..write('smsPhoneNumber: $smsPhoneNumber, ')
          ..write('timezoneName: $timezoneName, ')
          ..write('lastMotivationIndex: $lastMotivationIndex, ')
          ..write('lastDailyScheduledAt: $lastDailyScheduledAt, ')
          ..write('lastMotivationScheduledAt: $lastMotivationScheduledAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SecurityAuditLogsTable extends SecurityAuditLogs
    with TableInfo<$SecurityAuditLogsTable, SecurityAuditLogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SecurityAuditLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _eventTypeMeta =
      const VerificationMeta('eventType');
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
      'event_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _featureMeta =
      const VerificationMeta('feature');
  @override
  late final GeneratedColumn<String> feature = GeneratedColumn<String>(
      'feature', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actorScopeMeta =
      const VerificationMeta('actorScope');
  @override
  late final GeneratedColumn<String> actorScope = GeneratedColumn<String>(
      'actor_scope', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('local_device'));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _metadataJsonMeta =
      const VerificationMeta('metadataJson');
  @override
  late final GeneratedColumn<String> metadataJson = GeneratedColumn<String>(
      'metadata_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('{}'));
  static const VerificationMeta _occurredAtUtcMeta =
      const VerificationMeta('occurredAtUtc');
  @override
  late final GeneratedColumn<DateTime> occurredAtUtc =
      GeneratedColumn<DateTime>('occurred_at_utc', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, eventType, feature, actorScope, status, metadataJson, occurredAtUtc];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'security_audit_logs';
  @override
  VerificationContext validateIntegrity(
      Insertable<SecurityAuditLogEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(_eventTypeMeta,
          eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta));
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('feature')) {
      context.handle(_featureMeta,
          feature.isAcceptableOrUnknown(data['feature']!, _featureMeta));
    } else if (isInserting) {
      context.missing(_featureMeta);
    }
    if (data.containsKey('actor_scope')) {
      context.handle(
          _actorScopeMeta,
          actorScope.isAcceptableOrUnknown(
              data['actor_scope']!, _actorScopeMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('metadata_json')) {
      context.handle(
          _metadataJsonMeta,
          metadataJson.isAcceptableOrUnknown(
              data['metadata_json']!, _metadataJsonMeta));
    }
    if (data.containsKey('occurred_at_utc')) {
      context.handle(
          _occurredAtUtcMeta,
          occurredAtUtc.isAcceptableOrUnknown(
              data['occurred_at_utc']!, _occurredAtUtcMeta));
    } else if (isInserting) {
      context.missing(_occurredAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SecurityAuditLogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SecurityAuditLogEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      eventType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}event_type'])!,
      feature: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}feature'])!,
      actorScope: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}actor_scope'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      metadataJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}metadata_json'])!,
      occurredAtUtc: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}occurred_at_utc'])!,
    );
  }

  @override
  $SecurityAuditLogsTable createAlias(String alias) {
    return $SecurityAuditLogsTable(attachedDatabase, alias);
  }
}

class SecurityAuditLogEntry extends DataClass
    implements Insertable<SecurityAuditLogEntry> {
  final String id;
  final String eventType;
  final String feature;
  final String actorScope;
  final String status;
  final String metadataJson;
  final DateTime occurredAtUtc;
  const SecurityAuditLogEntry(
      {required this.id,
      required this.eventType,
      required this.feature,
      required this.actorScope,
      required this.status,
      required this.metadataJson,
      required this.occurredAtUtc});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['event_type'] = Variable<String>(eventType);
    map['feature'] = Variable<String>(feature);
    map['actor_scope'] = Variable<String>(actorScope);
    map['status'] = Variable<String>(status);
    map['metadata_json'] = Variable<String>(metadataJson);
    map['occurred_at_utc'] = Variable<DateTime>(occurredAtUtc);
    return map;
  }

  SecurityAuditLogsCompanion toCompanion(bool nullToAbsent) {
    return SecurityAuditLogsCompanion(
      id: Value(id),
      eventType: Value(eventType),
      feature: Value(feature),
      actorScope: Value(actorScope),
      status: Value(status),
      metadataJson: Value(metadataJson),
      occurredAtUtc: Value(occurredAtUtc),
    );
  }

  factory SecurityAuditLogEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SecurityAuditLogEntry(
      id: serializer.fromJson<String>(json['id']),
      eventType: serializer.fromJson<String>(json['eventType']),
      feature: serializer.fromJson<String>(json['feature']),
      actorScope: serializer.fromJson<String>(json['actorScope']),
      status: serializer.fromJson<String>(json['status']),
      metadataJson: serializer.fromJson<String>(json['metadataJson']),
      occurredAtUtc: serializer.fromJson<DateTime>(json['occurredAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'eventType': serializer.toJson<String>(eventType),
      'feature': serializer.toJson<String>(feature),
      'actorScope': serializer.toJson<String>(actorScope),
      'status': serializer.toJson<String>(status),
      'metadataJson': serializer.toJson<String>(metadataJson),
      'occurredAtUtc': serializer.toJson<DateTime>(occurredAtUtc),
    };
  }

  SecurityAuditLogEntry copyWith(
          {String? id,
          String? eventType,
          String? feature,
          String? actorScope,
          String? status,
          String? metadataJson,
          DateTime? occurredAtUtc}) =>
      SecurityAuditLogEntry(
        id: id ?? this.id,
        eventType: eventType ?? this.eventType,
        feature: feature ?? this.feature,
        actorScope: actorScope ?? this.actorScope,
        status: status ?? this.status,
        metadataJson: metadataJson ?? this.metadataJson,
        occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      );
  SecurityAuditLogEntry copyWithCompanion(SecurityAuditLogsCompanion data) {
    return SecurityAuditLogEntry(
      id: data.id.present ? data.id.value : this.id,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      feature: data.feature.present ? data.feature.value : this.feature,
      actorScope:
          data.actorScope.present ? data.actorScope.value : this.actorScope,
      status: data.status.present ? data.status.value : this.status,
      metadataJson: data.metadataJson.present
          ? data.metadataJson.value
          : this.metadataJson,
      occurredAtUtc: data.occurredAtUtc.present
          ? data.occurredAtUtc.value
          : this.occurredAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SecurityAuditLogEntry(')
          ..write('id: $id, ')
          ..write('eventType: $eventType, ')
          ..write('feature: $feature, ')
          ..write('actorScope: $actorScope, ')
          ..write('status: $status, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('occurredAtUtc: $occurredAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, eventType, feature, actorScope, status, metadataJson, occurredAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SecurityAuditLogEntry &&
          other.id == this.id &&
          other.eventType == this.eventType &&
          other.feature == this.feature &&
          other.actorScope == this.actorScope &&
          other.status == this.status &&
          other.metadataJson == this.metadataJson &&
          other.occurredAtUtc == this.occurredAtUtc);
}

class SecurityAuditLogsCompanion
    extends UpdateCompanion<SecurityAuditLogEntry> {
  final Value<String> id;
  final Value<String> eventType;
  final Value<String> feature;
  final Value<String> actorScope;
  final Value<String> status;
  final Value<String> metadataJson;
  final Value<DateTime> occurredAtUtc;
  final Value<int> rowid;
  const SecurityAuditLogsCompanion({
    this.id = const Value.absent(),
    this.eventType = const Value.absent(),
    this.feature = const Value.absent(),
    this.actorScope = const Value.absent(),
    this.status = const Value.absent(),
    this.metadataJson = const Value.absent(),
    this.occurredAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SecurityAuditLogsCompanion.insert({
    required String id,
    required String eventType,
    required String feature,
    this.actorScope = const Value.absent(),
    required String status,
    this.metadataJson = const Value.absent(),
    required DateTime occurredAtUtc,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        eventType = Value(eventType),
        feature = Value(feature),
        status = Value(status),
        occurredAtUtc = Value(occurredAtUtc);
  static Insertable<SecurityAuditLogEntry> custom({
    Expression<String>? id,
    Expression<String>? eventType,
    Expression<String>? feature,
    Expression<String>? actorScope,
    Expression<String>? status,
    Expression<String>? metadataJson,
    Expression<DateTime>? occurredAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventType != null) 'event_type': eventType,
      if (feature != null) 'feature': feature,
      if (actorScope != null) 'actor_scope': actorScope,
      if (status != null) 'status': status,
      if (metadataJson != null) 'metadata_json': metadataJson,
      if (occurredAtUtc != null) 'occurred_at_utc': occurredAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SecurityAuditLogsCompanion copyWith(
      {Value<String>? id,
      Value<String>? eventType,
      Value<String>? feature,
      Value<String>? actorScope,
      Value<String>? status,
      Value<String>? metadataJson,
      Value<DateTime>? occurredAtUtc,
      Value<int>? rowid}) {
    return SecurityAuditLogsCompanion(
      id: id ?? this.id,
      eventType: eventType ?? this.eventType,
      feature: feature ?? this.feature,
      actorScope: actorScope ?? this.actorScope,
      status: status ?? this.status,
      metadataJson: metadataJson ?? this.metadataJson,
      occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (feature.present) {
      map['feature'] = Variable<String>(feature.value);
    }
    if (actorScope.present) {
      map['actor_scope'] = Variable<String>(actorScope.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (metadataJson.present) {
      map['metadata_json'] = Variable<String>(metadataJson.value);
    }
    if (occurredAtUtc.present) {
      map['occurred_at_utc'] = Variable<DateTime>(occurredAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SecurityAuditLogsCompanion(')
          ..write('id: $id, ')
          ..write('eventType: $eventType, ')
          ..write('feature: $feature, ')
          ..write('actorScope: $actorScope, ')
          ..write('status: $status, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('rowid: $rowid')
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
  late final $ProblemsTable problems = $ProblemsTable(this);
  late final $SolveRecordsTable solveRecords = $SolveRecordsTable(this);
  late final $GitHubPushStatesTable gitHubPushStates =
      $GitHubPushStatesTable(this);
  late final $SyncStatesTable syncStates = $SyncStatesTable(this);
  late final $RetryQueueEntriesTable retryQueueEntries =
      $RetryQueueEntriesTable(this);
  late final $ProblemCatalogItemsTable problemCatalogItems =
      $ProblemCatalogItemsTable(this);
  late final $RecommendationHistoriesTable recommendationHistories =
      $RecommendationHistoriesTable(this);
  late final $UserPreferencesTable userPreferences =
      $UserPreferencesTable(this);
  late final $StonesOwnedTable stonesOwned = $StonesOwnedTable(this);
  late final $StonesEquippedTable stonesEquipped = $StonesEquippedTable(this);
  late final $TombstonesTable tombstones = $TombstonesTable(this);
  late final $PracticeEventsTable practiceEvents = $PracticeEventsTable(this);
  late final $PolicyVersionsTable policyVersions = $PolicyVersionsTable(this);
  late final $ConsentRecordsTable consentRecords = $ConsentRecordsTable(this);
  late final $RemindersTable reminders = $RemindersTable(this);
  late final $ReminderPreferencesTable reminderPreferences =
      $ReminderPreferencesTable(this);
  late final $SecurityAuditLogsTable securityAuditLogs =
      $SecurityAuditLogsTable(this);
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
  late final Index idxProblemsPlatformPid = Index('idx_problems_platform_pid',
      'CREATE UNIQUE INDEX idx_problems_platform_pid ON problems (platform, platform_problem_id)');
  late final Index idxSolveRecordsKeyLang = Index('idx_solve_records_key_lang',
      'CREATE UNIQUE INDEX idx_solve_records_key_lang ON solve_records (problem_key, language)');
  late final Index idxRecHistoryDateSlug = Index('idx_rec_history_date_slug',
      'CREATE INDEX idx_rec_history_date_slug ON recommendation_history (date_key, problem_slug)');
  late final Index idxTombstonesLookup = Index('idx_tombstones_lookup',
      'CREATE INDEX idx_tombstones_lookup ON tombstones (platform, external_id, slug)');
  late final Index idxPracticeEventsCanonical = Index(
      'idx_practice_events_canonical',
      'CREATE INDEX idx_practice_events_canonical ON practice_events (canonical_key, occurred_at)');
  late final Index idxPolicyVersionsDocVer = Index(
      'idx_policy_versions_doc_ver',
      'CREATE UNIQUE INDEX idx_policy_versions_doc_ver ON policy_versions (document_type, version)');
  late final Index idxConsentRecordsDoc = Index('idx_consent_records_doc',
      'CREATE INDEX idx_consent_records_doc ON consent_records (document_type, document_version, accepted_at_utc)');
  late final Index idxRemindersNotifId = Index('idx_reminders_notif_id',
      'CREATE UNIQUE INDEX idx_reminders_notif_id ON reminders (notification_id)');
  late final Index idxSecurityAuditOccurred = Index(
      'idx_security_audit_occurred',
      'CREATE INDEX idx_security_audit_occurred ON security_audit_logs (occurred_at_utc, event_type)');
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
  late final FoundationDao foundationDao = FoundationDao(this as AppDatabase);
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
        problems,
        solveRecords,
        gitHubPushStates,
        syncStates,
        retryQueueEntries,
        problemCatalogItems,
        recommendationHistories,
        userPreferences,
        stonesOwned,
        stonesEquipped,
        tombstones,
        practiceEvents,
        policyVersions,
        consentRecords,
        reminders,
        reminderPreferences,
        securityAuditLogs,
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
        idxTemplatesTopicLang,
        idxProblemsPlatformPid,
        idxSolveRecordsKeyLang,
        idxRecHistoryDateSlug,
        idxTombstonesLookup,
        idxPracticeEventsCanonical,
        idxPolicyVersionsDocVer,
        idxConsentRecordsDoc,
        idxRemindersNotifId,
        idxSecurityAuditOccurred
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
  Value<String?> canonicalKey,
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
  Value<String?> canonicalKey,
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

  ColumnFilters<String> get canonicalKey => $composableBuilder(
      column: $table.canonicalKey, builder: (column) => ColumnFilters(column));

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

  ColumnOrderings<String> get canonicalKey => $composableBuilder(
      column: $table.canonicalKey,
      builder: (column) => ColumnOrderings(column));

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

  GeneratedColumn<String> get canonicalKey => $composableBuilder(
      column: $table.canonicalKey, builder: (column) => column);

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
            Value<String?> canonicalKey = const Value.absent(),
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
            canonicalKey: canonicalKey,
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
            Value<String?> canonicalKey = const Value.absent(),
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
            canonicalKey: canonicalKey,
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
typedef $$ProblemsTableCreateCompanionBuilder = ProblemsCompanion Function({
  required String id,
  required String platform,
  required String platformProblemId,
  required String titleSlug,
  required String title,
  Value<String> difficulty,
  Value<String> topics,
  Value<String?> url,
  Value<String?> statementHtml,
  Value<DateTime?> metadataSyncedAt,
  Value<int> rowid,
});
typedef $$ProblemsTableUpdateCompanionBuilder = ProblemsCompanion Function({
  Value<String> id,
  Value<String> platform,
  Value<String> platformProblemId,
  Value<String> titleSlug,
  Value<String> title,
  Value<String> difficulty,
  Value<String> topics,
  Value<String?> url,
  Value<String?> statementHtml,
  Value<DateTime?> metadataSyncedAt,
  Value<int> rowid,
});

class $$ProblemsTableFilterComposer
    extends Composer<_$AppDatabase, $ProblemsTable> {
  $$ProblemsTableFilterComposer({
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

  ColumnFilters<String> get platformProblemId => $composableBuilder(
      column: $table.platformProblemId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get titleSlug => $composableBuilder(
      column: $table.titleSlug, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get topics => $composableBuilder(
      column: $table.topics, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get url => $composableBuilder(
      column: $table.url, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get statementHtml => $composableBuilder(
      column: $table.statementHtml, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get metadataSyncedAt => $composableBuilder(
      column: $table.metadataSyncedAt,
      builder: (column) => ColumnFilters(column));
}

class $$ProblemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProblemsTable> {
  $$ProblemsTableOrderingComposer({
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

  ColumnOrderings<String> get platformProblemId => $composableBuilder(
      column: $table.platformProblemId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get titleSlug => $composableBuilder(
      column: $table.titleSlug, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get topics => $composableBuilder(
      column: $table.topics, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get url => $composableBuilder(
      column: $table.url, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get statementHtml => $composableBuilder(
      column: $table.statementHtml,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get metadataSyncedAt => $composableBuilder(
      column: $table.metadataSyncedAt,
      builder: (column) => ColumnOrderings(column));
}

class $$ProblemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProblemsTable> {
  $$ProblemsTableAnnotationComposer({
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

  GeneratedColumn<String> get platformProblemId => $composableBuilder(
      column: $table.platformProblemId, builder: (column) => column);

  GeneratedColumn<String> get titleSlug =>
      $composableBuilder(column: $table.titleSlug, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => column);

  GeneratedColumn<String> get topics =>
      $composableBuilder(column: $table.topics, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get statementHtml => $composableBuilder(
      column: $table.statementHtml, builder: (column) => column);

  GeneratedColumn<DateTime> get metadataSyncedAt => $composableBuilder(
      column: $table.metadataSyncedAt, builder: (column) => column);
}

class $$ProblemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ProblemsTable,
    ProblemEntry,
    $$ProblemsTableFilterComposer,
    $$ProblemsTableOrderingComposer,
    $$ProblemsTableAnnotationComposer,
    $$ProblemsTableCreateCompanionBuilder,
    $$ProblemsTableUpdateCompanionBuilder,
    (ProblemEntry, BaseReferences<_$AppDatabase, $ProblemsTable, ProblemEntry>),
    ProblemEntry,
    PrefetchHooks Function()> {
  $$ProblemsTableTableManager(_$AppDatabase db, $ProblemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProblemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProblemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProblemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> platform = const Value.absent(),
            Value<String> platformProblemId = const Value.absent(),
            Value<String> titleSlug = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> difficulty = const Value.absent(),
            Value<String> topics = const Value.absent(),
            Value<String?> url = const Value.absent(),
            Value<String?> statementHtml = const Value.absent(),
            Value<DateTime?> metadataSyncedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ProblemsCompanion(
            id: id,
            platform: platform,
            platformProblemId: platformProblemId,
            titleSlug: titleSlug,
            title: title,
            difficulty: difficulty,
            topics: topics,
            url: url,
            statementHtml: statementHtml,
            metadataSyncedAt: metadataSyncedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String platform,
            required String platformProblemId,
            required String titleSlug,
            required String title,
            Value<String> difficulty = const Value.absent(),
            Value<String> topics = const Value.absent(),
            Value<String?> url = const Value.absent(),
            Value<String?> statementHtml = const Value.absent(),
            Value<DateTime?> metadataSyncedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ProblemsCompanion.insert(
            id: id,
            platform: platform,
            platformProblemId: platformProblemId,
            titleSlug: titleSlug,
            title: title,
            difficulty: difficulty,
            topics: topics,
            url: url,
            statementHtml: statementHtml,
            metadataSyncedAt: metadataSyncedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ProblemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ProblemsTable,
    ProblemEntry,
    $$ProblemsTableFilterComposer,
    $$ProblemsTableOrderingComposer,
    $$ProblemsTableAnnotationComposer,
    $$ProblemsTableCreateCompanionBuilder,
    $$ProblemsTableUpdateCompanionBuilder,
    (ProblemEntry, BaseReferences<_$AppDatabase, $ProblemsTable, ProblemEntry>),
    ProblemEntry,
    PrefetchHooks Function()>;
typedef $$SolveRecordsTableCreateCompanionBuilder = SolveRecordsCompanion
    Function({
  required String id,
  required String problemId,
  required String problemKey,
  required DateTime solvedAt,
  Value<DateTime?> firstAcceptedAt,
  Value<String> language,
  Value<String?> code,
  Value<String> codeSource,
  Value<DateTime?> codeLocallyEditedAt,
  Value<String?> notes,
  Value<String?> sketch,
  Value<int?> runtimeMs,
  Value<int?> memoryBytes,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$SolveRecordsTableUpdateCompanionBuilder = SolveRecordsCompanion
    Function({
  Value<String> id,
  Value<String> problemId,
  Value<String> problemKey,
  Value<DateTime> solvedAt,
  Value<DateTime?> firstAcceptedAt,
  Value<String> language,
  Value<String?> code,
  Value<String> codeSource,
  Value<DateTime?> codeLocallyEditedAt,
  Value<String?> notes,
  Value<String?> sketch,
  Value<int?> runtimeMs,
  Value<int?> memoryBytes,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$SolveRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $SolveRecordsTable> {
  $$SolveRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get problemId => $composableBuilder(
      column: $table.problemId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get problemKey => $composableBuilder(
      column: $table.problemKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get solvedAt => $composableBuilder(
      column: $table.solvedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get firstAcceptedAt => $composableBuilder(
      column: $table.firstAcceptedAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get language => $composableBuilder(
      column: $table.language, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get codeSource => $composableBuilder(
      column: $table.codeSource, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get codeLocallyEditedAt => $composableBuilder(
      column: $table.codeLocallyEditedAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sketch => $composableBuilder(
      column: $table.sketch, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get runtimeMs => $composableBuilder(
      column: $table.runtimeMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get memoryBytes => $composableBuilder(
      column: $table.memoryBytes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$SolveRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SolveRecordsTable> {
  $$SolveRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get problemId => $composableBuilder(
      column: $table.problemId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get problemKey => $composableBuilder(
      column: $table.problemKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get solvedAt => $composableBuilder(
      column: $table.solvedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get firstAcceptedAt => $composableBuilder(
      column: $table.firstAcceptedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get language => $composableBuilder(
      column: $table.language, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get codeSource => $composableBuilder(
      column: $table.codeSource, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get codeLocallyEditedAt => $composableBuilder(
      column: $table.codeLocallyEditedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sketch => $composableBuilder(
      column: $table.sketch, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get runtimeMs => $composableBuilder(
      column: $table.runtimeMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get memoryBytes => $composableBuilder(
      column: $table.memoryBytes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$SolveRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SolveRecordsTable> {
  $$SolveRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get problemId =>
      $composableBuilder(column: $table.problemId, builder: (column) => column);

  GeneratedColumn<String> get problemKey => $composableBuilder(
      column: $table.problemKey, builder: (column) => column);

  GeneratedColumn<DateTime> get solvedAt =>
      $composableBuilder(column: $table.solvedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get firstAcceptedAt => $composableBuilder(
      column: $table.firstAcceptedAt, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get codeSource => $composableBuilder(
      column: $table.codeSource, builder: (column) => column);

  GeneratedColumn<DateTime> get codeLocallyEditedAt => $composableBuilder(
      column: $table.codeLocallyEditedAt, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get sketch =>
      $composableBuilder(column: $table.sketch, builder: (column) => column);

  GeneratedColumn<int> get runtimeMs =>
      $composableBuilder(column: $table.runtimeMs, builder: (column) => column);

  GeneratedColumn<int> get memoryBytes => $composableBuilder(
      column: $table.memoryBytes, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SolveRecordsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SolveRecordsTable,
    SolveRecordEntry,
    $$SolveRecordsTableFilterComposer,
    $$SolveRecordsTableOrderingComposer,
    $$SolveRecordsTableAnnotationComposer,
    $$SolveRecordsTableCreateCompanionBuilder,
    $$SolveRecordsTableUpdateCompanionBuilder,
    (
      SolveRecordEntry,
      BaseReferences<_$AppDatabase, $SolveRecordsTable, SolveRecordEntry>
    ),
    SolveRecordEntry,
    PrefetchHooks Function()> {
  $$SolveRecordsTableTableManager(_$AppDatabase db, $SolveRecordsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SolveRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SolveRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SolveRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> problemId = const Value.absent(),
            Value<String> problemKey = const Value.absent(),
            Value<DateTime> solvedAt = const Value.absent(),
            Value<DateTime?> firstAcceptedAt = const Value.absent(),
            Value<String> language = const Value.absent(),
            Value<String?> code = const Value.absent(),
            Value<String> codeSource = const Value.absent(),
            Value<DateTime?> codeLocallyEditedAt = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> sketch = const Value.absent(),
            Value<int?> runtimeMs = const Value.absent(),
            Value<int?> memoryBytes = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SolveRecordsCompanion(
            id: id,
            problemId: problemId,
            problemKey: problemKey,
            solvedAt: solvedAt,
            firstAcceptedAt: firstAcceptedAt,
            language: language,
            code: code,
            codeSource: codeSource,
            codeLocallyEditedAt: codeLocallyEditedAt,
            notes: notes,
            sketch: sketch,
            runtimeMs: runtimeMs,
            memoryBytes: memoryBytes,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String problemId,
            required String problemKey,
            required DateTime solvedAt,
            Value<DateTime?> firstAcceptedAt = const Value.absent(),
            Value<String> language = const Value.absent(),
            Value<String?> code = const Value.absent(),
            Value<String> codeSource = const Value.absent(),
            Value<DateTime?> codeLocallyEditedAt = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> sketch = const Value.absent(),
            Value<int?> runtimeMs = const Value.absent(),
            Value<int?> memoryBytes = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SolveRecordsCompanion.insert(
            id: id,
            problemId: problemId,
            problemKey: problemKey,
            solvedAt: solvedAt,
            firstAcceptedAt: firstAcceptedAt,
            language: language,
            code: code,
            codeSource: codeSource,
            codeLocallyEditedAt: codeLocallyEditedAt,
            notes: notes,
            sketch: sketch,
            runtimeMs: runtimeMs,
            memoryBytes: memoryBytes,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SolveRecordsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SolveRecordsTable,
    SolveRecordEntry,
    $$SolveRecordsTableFilterComposer,
    $$SolveRecordsTableOrderingComposer,
    $$SolveRecordsTableAnnotationComposer,
    $$SolveRecordsTableCreateCompanionBuilder,
    $$SolveRecordsTableUpdateCompanionBuilder,
    (
      SolveRecordEntry,
      BaseReferences<_$AppDatabase, $SolveRecordsTable, SolveRecordEntry>
    ),
    SolveRecordEntry,
    PrefetchHooks Function()>;
typedef $$GitHubPushStatesTableCreateCompanionBuilder
    = GitHubPushStatesCompanion Function({
  required String solveRecordId,
  Value<String?> lastPushedSha,
  Value<String?> lastPushedContentHash,
  Value<DateTime?> lastPushedAt,
  Value<String> status,
  Value<String?> lastError,
  Value<int> rowid,
});
typedef $$GitHubPushStatesTableUpdateCompanionBuilder
    = GitHubPushStatesCompanion Function({
  Value<String> solveRecordId,
  Value<String?> lastPushedSha,
  Value<String?> lastPushedContentHash,
  Value<DateTime?> lastPushedAt,
  Value<String> status,
  Value<String?> lastError,
  Value<int> rowid,
});

class $$GitHubPushStatesTableFilterComposer
    extends Composer<_$AppDatabase, $GitHubPushStatesTable> {
  $$GitHubPushStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get solveRecordId => $composableBuilder(
      column: $table.solveRecordId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastPushedSha => $composableBuilder(
      column: $table.lastPushedSha, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastPushedContentHash => $composableBuilder(
      column: $table.lastPushedContentHash,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastPushedAt => $composableBuilder(
      column: $table.lastPushedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));
}

class $$GitHubPushStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $GitHubPushStatesTable> {
  $$GitHubPushStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get solveRecordId => $composableBuilder(
      column: $table.solveRecordId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastPushedSha => $composableBuilder(
      column: $table.lastPushedSha,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastPushedContentHash => $composableBuilder(
      column: $table.lastPushedContentHash,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastPushedAt => $composableBuilder(
      column: $table.lastPushedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));
}

class $$GitHubPushStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GitHubPushStatesTable> {
  $$GitHubPushStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get solveRecordId => $composableBuilder(
      column: $table.solveRecordId, builder: (column) => column);

  GeneratedColumn<String> get lastPushedSha => $composableBuilder(
      column: $table.lastPushedSha, builder: (column) => column);

  GeneratedColumn<String> get lastPushedContentHash => $composableBuilder(
      column: $table.lastPushedContentHash, builder: (column) => column);

  GeneratedColumn<DateTime> get lastPushedAt => $composableBuilder(
      column: $table.lastPushedAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$GitHubPushStatesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $GitHubPushStatesTable,
    GitHubPushStateEntry,
    $$GitHubPushStatesTableFilterComposer,
    $$GitHubPushStatesTableOrderingComposer,
    $$GitHubPushStatesTableAnnotationComposer,
    $$GitHubPushStatesTableCreateCompanionBuilder,
    $$GitHubPushStatesTableUpdateCompanionBuilder,
    (
      GitHubPushStateEntry,
      BaseReferences<_$AppDatabase, $GitHubPushStatesTable,
          GitHubPushStateEntry>
    ),
    GitHubPushStateEntry,
    PrefetchHooks Function()> {
  $$GitHubPushStatesTableTableManager(
      _$AppDatabase db, $GitHubPushStatesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GitHubPushStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GitHubPushStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GitHubPushStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> solveRecordId = const Value.absent(),
            Value<String?> lastPushedSha = const Value.absent(),
            Value<String?> lastPushedContentHash = const Value.absent(),
            Value<DateTime?> lastPushedAt = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GitHubPushStatesCompanion(
            solveRecordId: solveRecordId,
            lastPushedSha: lastPushedSha,
            lastPushedContentHash: lastPushedContentHash,
            lastPushedAt: lastPushedAt,
            status: status,
            lastError: lastError,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String solveRecordId,
            Value<String?> lastPushedSha = const Value.absent(),
            Value<String?> lastPushedContentHash = const Value.absent(),
            Value<DateTime?> lastPushedAt = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GitHubPushStatesCompanion.insert(
            solveRecordId: solveRecordId,
            lastPushedSha: lastPushedSha,
            lastPushedContentHash: lastPushedContentHash,
            lastPushedAt: lastPushedAt,
            status: status,
            lastError: lastError,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$GitHubPushStatesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $GitHubPushStatesTable,
    GitHubPushStateEntry,
    $$GitHubPushStatesTableFilterComposer,
    $$GitHubPushStatesTableOrderingComposer,
    $$GitHubPushStatesTableAnnotationComposer,
    $$GitHubPushStatesTableCreateCompanionBuilder,
    $$GitHubPushStatesTableUpdateCompanionBuilder,
    (
      GitHubPushStateEntry,
      BaseReferences<_$AppDatabase, $GitHubPushStatesTable,
          GitHubPushStateEntry>
    ),
    GitHubPushStateEntry,
    PrefetchHooks Function()>;
typedef $$SyncStatesTableCreateCompanionBuilder = SyncStatesCompanion Function({
  required String source,
  Value<DateTime?> lastAttemptAt,
  Value<DateTime?> lastSuccessAt,
  Value<String?> cursor,
  Value<String> status,
  Value<String?> lastErrorClass,
  Value<String?> lastErrorMessage,
  Value<int> rowid,
});
typedef $$SyncStatesTableUpdateCompanionBuilder = SyncStatesCompanion Function({
  Value<String> source,
  Value<DateTime?> lastAttemptAt,
  Value<DateTime?> lastSuccessAt,
  Value<String?> cursor,
  Value<String> status,
  Value<String?> lastErrorClass,
  Value<String?> lastErrorMessage,
  Value<int> rowid,
});

class $$SyncStatesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastSuccessAt => $composableBuilder(
      column: $table.lastSuccessAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cursor => $composableBuilder(
      column: $table.cursor, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastErrorClass => $composableBuilder(
      column: $table.lastErrorClass,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastErrorMessage => $composableBuilder(
      column: $table.lastErrorMessage,
      builder: (column) => ColumnFilters(column));
}

class $$SyncStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastSuccessAt => $composableBuilder(
      column: $table.lastSuccessAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cursor => $composableBuilder(
      column: $table.cursor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastErrorClass => $composableBuilder(
      column: $table.lastErrorClass,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastErrorMessage => $composableBuilder(
      column: $table.lastErrorMessage,
      builder: (column) => ColumnOrderings(column));
}

class $$SyncStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSuccessAt => $composableBuilder(
      column: $table.lastSuccessAt, builder: (column) => column);

  GeneratedColumn<String> get cursor =>
      $composableBuilder(column: $table.cursor, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get lastErrorClass => $composableBuilder(
      column: $table.lastErrorClass, builder: (column) => column);

  GeneratedColumn<String> get lastErrorMessage => $composableBuilder(
      column: $table.lastErrorMessage, builder: (column) => column);
}

class $$SyncStatesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncStatesTable,
    SyncStateEntry,
    $$SyncStatesTableFilterComposer,
    $$SyncStatesTableOrderingComposer,
    $$SyncStatesTableAnnotationComposer,
    $$SyncStatesTableCreateCompanionBuilder,
    $$SyncStatesTableUpdateCompanionBuilder,
    (
      SyncStateEntry,
      BaseReferences<_$AppDatabase, $SyncStatesTable, SyncStateEntry>
    ),
    SyncStateEntry,
    PrefetchHooks Function()> {
  $$SyncStatesTableTableManager(_$AppDatabase db, $SyncStatesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> source = const Value.absent(),
            Value<DateTime?> lastAttemptAt = const Value.absent(),
            Value<DateTime?> lastSuccessAt = const Value.absent(),
            Value<String?> cursor = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> lastErrorClass = const Value.absent(),
            Value<String?> lastErrorMessage = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncStatesCompanion(
            source: source,
            lastAttemptAt: lastAttemptAt,
            lastSuccessAt: lastSuccessAt,
            cursor: cursor,
            status: status,
            lastErrorClass: lastErrorClass,
            lastErrorMessage: lastErrorMessage,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String source,
            Value<DateTime?> lastAttemptAt = const Value.absent(),
            Value<DateTime?> lastSuccessAt = const Value.absent(),
            Value<String?> cursor = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> lastErrorClass = const Value.absent(),
            Value<String?> lastErrorMessage = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncStatesCompanion.insert(
            source: source,
            lastAttemptAt: lastAttemptAt,
            lastSuccessAt: lastSuccessAt,
            cursor: cursor,
            status: status,
            lastErrorClass: lastErrorClass,
            lastErrorMessage: lastErrorMessage,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncStatesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncStatesTable,
    SyncStateEntry,
    $$SyncStatesTableFilterComposer,
    $$SyncStatesTableOrderingComposer,
    $$SyncStatesTableAnnotationComposer,
    $$SyncStatesTableCreateCompanionBuilder,
    $$SyncStatesTableUpdateCompanionBuilder,
    (
      SyncStateEntry,
      BaseReferences<_$AppDatabase, $SyncStatesTable, SyncStateEntry>
    ),
    SyncStateEntry,
    PrefetchHooks Function()>;
typedef $$RetryQueueEntriesTableCreateCompanionBuilder
    = RetryQueueEntriesCompanion Function({
  required String id,
  required String taskType,
  required String payloadJson,
  Value<int> attempts,
  required DateTime nextRetryAt,
  Value<String?> lastErrorClass,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$RetryQueueEntriesTableUpdateCompanionBuilder
    = RetryQueueEntriesCompanion Function({
  Value<String> id,
  Value<String> taskType,
  Value<String> payloadJson,
  Value<int> attempts,
  Value<DateTime> nextRetryAt,
  Value<String?> lastErrorClass,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$RetryQueueEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $RetryQueueEntriesTable> {
  $$RetryQueueEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taskType => $composableBuilder(
      column: $table.taskType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextRetryAt => $composableBuilder(
      column: $table.nextRetryAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastErrorClass => $composableBuilder(
      column: $table.lastErrorClass,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$RetryQueueEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $RetryQueueEntriesTable> {
  $$RetryQueueEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taskType => $composableBuilder(
      column: $table.taskType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextRetryAt => $composableBuilder(
      column: $table.nextRetryAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastErrorClass => $composableBuilder(
      column: $table.lastErrorClass,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$RetryQueueEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RetryQueueEntriesTable> {
  $$RetryQueueEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get taskType =>
      $composableBuilder(column: $table.taskType, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get nextRetryAt => $composableBuilder(
      column: $table.nextRetryAt, builder: (column) => column);

  GeneratedColumn<String> get lastErrorClass => $composableBuilder(
      column: $table.lastErrorClass, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$RetryQueueEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RetryQueueEntriesTable,
    RetryQueueEntry,
    $$RetryQueueEntriesTableFilterComposer,
    $$RetryQueueEntriesTableOrderingComposer,
    $$RetryQueueEntriesTableAnnotationComposer,
    $$RetryQueueEntriesTableCreateCompanionBuilder,
    $$RetryQueueEntriesTableUpdateCompanionBuilder,
    (
      RetryQueueEntry,
      BaseReferences<_$AppDatabase, $RetryQueueEntriesTable, RetryQueueEntry>
    ),
    RetryQueueEntry,
    PrefetchHooks Function()> {
  $$RetryQueueEntriesTableTableManager(
      _$AppDatabase db, $RetryQueueEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RetryQueueEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RetryQueueEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RetryQueueEntriesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> taskType = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            Value<DateTime> nextRetryAt = const Value.absent(),
            Value<String?> lastErrorClass = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RetryQueueEntriesCompanion(
            id: id,
            taskType: taskType,
            payloadJson: payloadJson,
            attempts: attempts,
            nextRetryAt: nextRetryAt,
            lastErrorClass: lastErrorClass,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String taskType,
            required String payloadJson,
            Value<int> attempts = const Value.absent(),
            required DateTime nextRetryAt,
            Value<String?> lastErrorClass = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RetryQueueEntriesCompanion.insert(
            id: id,
            taskType: taskType,
            payloadJson: payloadJson,
            attempts: attempts,
            nextRetryAt: nextRetryAt,
            lastErrorClass: lastErrorClass,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$RetryQueueEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RetryQueueEntriesTable,
    RetryQueueEntry,
    $$RetryQueueEntriesTableFilterComposer,
    $$RetryQueueEntriesTableOrderingComposer,
    $$RetryQueueEntriesTableAnnotationComposer,
    $$RetryQueueEntriesTableCreateCompanionBuilder,
    $$RetryQueueEntriesTableUpdateCompanionBuilder,
    (
      RetryQueueEntry,
      BaseReferences<_$AppDatabase, $RetryQueueEntriesTable, RetryQueueEntry>
    ),
    RetryQueueEntry,
    PrefetchHooks Function()>;
typedef $$ProblemCatalogItemsTableCreateCompanionBuilder
    = ProblemCatalogItemsCompanion Function({
  required String slug,
  Value<String> platform,
  Value<String> frontendId,
  required String title,
  Value<String> difficulty,
  Value<String> topicsJson,
  required String url,
  required DateTime cachedAt,
  Value<int> rowid,
});
typedef $$ProblemCatalogItemsTableUpdateCompanionBuilder
    = ProblemCatalogItemsCompanion Function({
  Value<String> slug,
  Value<String> platform,
  Value<String> frontendId,
  Value<String> title,
  Value<String> difficulty,
  Value<String> topicsJson,
  Value<String> url,
  Value<DateTime> cachedAt,
  Value<int> rowid,
});

class $$ProblemCatalogItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ProblemCatalogItemsTable> {
  $$ProblemCatalogItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get slug => $composableBuilder(
      column: $table.slug, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get platform => $composableBuilder(
      column: $table.platform, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get frontendId => $composableBuilder(
      column: $table.frontendId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get topicsJson => $composableBuilder(
      column: $table.topicsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get url => $composableBuilder(
      column: $table.url, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
      column: $table.cachedAt, builder: (column) => ColumnFilters(column));
}

class $$ProblemCatalogItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProblemCatalogItemsTable> {
  $$ProblemCatalogItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get slug => $composableBuilder(
      column: $table.slug, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get platform => $composableBuilder(
      column: $table.platform, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get frontendId => $composableBuilder(
      column: $table.frontendId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get topicsJson => $composableBuilder(
      column: $table.topicsJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get url => $composableBuilder(
      column: $table.url, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
      column: $table.cachedAt, builder: (column) => ColumnOrderings(column));
}

class $$ProblemCatalogItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProblemCatalogItemsTable> {
  $$ProblemCatalogItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<String> get frontendId => $composableBuilder(
      column: $table.frontendId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => column);

  GeneratedColumn<String> get topicsJson => $composableBuilder(
      column: $table.topicsJson, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$ProblemCatalogItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ProblemCatalogItemsTable,
    ProblemCatalogEntry,
    $$ProblemCatalogItemsTableFilterComposer,
    $$ProblemCatalogItemsTableOrderingComposer,
    $$ProblemCatalogItemsTableAnnotationComposer,
    $$ProblemCatalogItemsTableCreateCompanionBuilder,
    $$ProblemCatalogItemsTableUpdateCompanionBuilder,
    (
      ProblemCatalogEntry,
      BaseReferences<_$AppDatabase, $ProblemCatalogItemsTable,
          ProblemCatalogEntry>
    ),
    ProblemCatalogEntry,
    PrefetchHooks Function()> {
  $$ProblemCatalogItemsTableTableManager(
      _$AppDatabase db, $ProblemCatalogItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProblemCatalogItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProblemCatalogItemsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProblemCatalogItemsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> slug = const Value.absent(),
            Value<String> platform = const Value.absent(),
            Value<String> frontendId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> difficulty = const Value.absent(),
            Value<String> topicsJson = const Value.absent(),
            Value<String> url = const Value.absent(),
            Value<DateTime> cachedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ProblemCatalogItemsCompanion(
            slug: slug,
            platform: platform,
            frontendId: frontendId,
            title: title,
            difficulty: difficulty,
            topicsJson: topicsJson,
            url: url,
            cachedAt: cachedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String slug,
            Value<String> platform = const Value.absent(),
            Value<String> frontendId = const Value.absent(),
            required String title,
            Value<String> difficulty = const Value.absent(),
            Value<String> topicsJson = const Value.absent(),
            required String url,
            required DateTime cachedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              ProblemCatalogItemsCompanion.insert(
            slug: slug,
            platform: platform,
            frontendId: frontendId,
            title: title,
            difficulty: difficulty,
            topicsJson: topicsJson,
            url: url,
            cachedAt: cachedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ProblemCatalogItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ProblemCatalogItemsTable,
    ProblemCatalogEntry,
    $$ProblemCatalogItemsTableFilterComposer,
    $$ProblemCatalogItemsTableOrderingComposer,
    $$ProblemCatalogItemsTableAnnotationComposer,
    $$ProblemCatalogItemsTableCreateCompanionBuilder,
    $$ProblemCatalogItemsTableUpdateCompanionBuilder,
    (
      ProblemCatalogEntry,
      BaseReferences<_$AppDatabase, $ProblemCatalogItemsTable,
          ProblemCatalogEntry>
    ),
    ProblemCatalogEntry,
    PrefetchHooks Function()>;
typedef $$RecommendationHistoriesTableCreateCompanionBuilder
    = RecommendationHistoriesCompanion Function({
  required String id,
  required String dateKey,
  Value<String> platform,
  required String problemSlug,
  required String action,
  required String reason,
  Value<double> score,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$RecommendationHistoriesTableUpdateCompanionBuilder
    = RecommendationHistoriesCompanion Function({
  Value<String> id,
  Value<String> dateKey,
  Value<String> platform,
  Value<String> problemSlug,
  Value<String> action,
  Value<String> reason,
  Value<double> score,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$RecommendationHistoriesTableFilterComposer
    extends Composer<_$AppDatabase, $RecommendationHistoriesTable> {
  $$RecommendationHistoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dateKey => $composableBuilder(
      column: $table.dateKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get platform => $composableBuilder(
      column: $table.platform, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get problemSlug => $composableBuilder(
      column: $table.problemSlug, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reason => $composableBuilder(
      column: $table.reason, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get score => $composableBuilder(
      column: $table.score, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$RecommendationHistoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecommendationHistoriesTable> {
  $$RecommendationHistoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dateKey => $composableBuilder(
      column: $table.dateKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get platform => $composableBuilder(
      column: $table.platform, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get problemSlug => $composableBuilder(
      column: $table.problemSlug, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reason => $composableBuilder(
      column: $table.reason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get score => $composableBuilder(
      column: $table.score, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$RecommendationHistoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecommendationHistoriesTable> {
  $$RecommendationHistoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<String> get problemSlug => $composableBuilder(
      column: $table.problemSlug, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$RecommendationHistoriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RecommendationHistoriesTable,
    RecommendationHistoryEntry,
    $$RecommendationHistoriesTableFilterComposer,
    $$RecommendationHistoriesTableOrderingComposer,
    $$RecommendationHistoriesTableAnnotationComposer,
    $$RecommendationHistoriesTableCreateCompanionBuilder,
    $$RecommendationHistoriesTableUpdateCompanionBuilder,
    (
      RecommendationHistoryEntry,
      BaseReferences<_$AppDatabase, $RecommendationHistoriesTable,
          RecommendationHistoryEntry>
    ),
    RecommendationHistoryEntry,
    PrefetchHooks Function()> {
  $$RecommendationHistoriesTableTableManager(
      _$AppDatabase db, $RecommendationHistoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecommendationHistoriesTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$RecommendationHistoriesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecommendationHistoriesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> dateKey = const Value.absent(),
            Value<String> platform = const Value.absent(),
            Value<String> problemSlug = const Value.absent(),
            Value<String> action = const Value.absent(),
            Value<String> reason = const Value.absent(),
            Value<double> score = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RecommendationHistoriesCompanion(
            id: id,
            dateKey: dateKey,
            platform: platform,
            problemSlug: problemSlug,
            action: action,
            reason: reason,
            score: score,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String dateKey,
            Value<String> platform = const Value.absent(),
            required String problemSlug,
            required String action,
            required String reason,
            Value<double> score = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RecommendationHistoriesCompanion.insert(
            id: id,
            dateKey: dateKey,
            platform: platform,
            problemSlug: problemSlug,
            action: action,
            reason: reason,
            score: score,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$RecommendationHistoriesTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $RecommendationHistoriesTable,
        RecommendationHistoryEntry,
        $$RecommendationHistoriesTableFilterComposer,
        $$RecommendationHistoriesTableOrderingComposer,
        $$RecommendationHistoriesTableAnnotationComposer,
        $$RecommendationHistoriesTableCreateCompanionBuilder,
        $$RecommendationHistoriesTableUpdateCompanionBuilder,
        (
          RecommendationHistoryEntry,
          BaseReferences<_$AppDatabase, $RecommendationHistoriesTable,
              RecommendationHistoryEntry>
        ),
        RecommendationHistoryEntry,
        PrefetchHooks Function()>;
typedef $$UserPreferencesTableCreateCompanionBuilder = UserPreferencesCompanion
    Function({
  required String key,
  required String value,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$UserPreferencesTableUpdateCompanionBuilder = UserPreferencesCompanion
    Function({
  Value<String> key,
  Value<String> value,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$UserPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$UserPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$UserPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserPreferencesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UserPreferencesTable,
    UserPreferenceEntry,
    $$UserPreferencesTableFilterComposer,
    $$UserPreferencesTableOrderingComposer,
    $$UserPreferencesTableAnnotationComposer,
    $$UserPreferencesTableCreateCompanionBuilder,
    $$UserPreferencesTableUpdateCompanionBuilder,
    (
      UserPreferenceEntry,
      BaseReferences<_$AppDatabase, $UserPreferencesTable, UserPreferenceEntry>
    ),
    UserPreferenceEntry,
    PrefetchHooks Function()> {
  $$UserPreferencesTableTableManager(
      _$AppDatabase db, $UserPreferencesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserPreferencesCompanion(
            key: key,
            value: value,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserPreferencesCompanion.insert(
            key: key,
            value: value,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UserPreferencesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UserPreferencesTable,
    UserPreferenceEntry,
    $$UserPreferencesTableFilterComposer,
    $$UserPreferencesTableOrderingComposer,
    $$UserPreferencesTableAnnotationComposer,
    $$UserPreferencesTableCreateCompanionBuilder,
    $$UserPreferencesTableUpdateCompanionBuilder,
    (
      UserPreferenceEntry,
      BaseReferences<_$AppDatabase, $UserPreferencesTable, UserPreferenceEntry>
    ),
    UserPreferenceEntry,
    PrefetchHooks Function()>;
typedef $$StonesOwnedTableCreateCompanionBuilder = StonesOwnedCompanion
    Function({
  required String stoneId,
  Value<int> stage,
  Value<int?> unlockedAt,
  Value<int> animationPlayed,
  Value<int> rowid,
});
typedef $$StonesOwnedTableUpdateCompanionBuilder = StonesOwnedCompanion
    Function({
  Value<String> stoneId,
  Value<int> stage,
  Value<int?> unlockedAt,
  Value<int> animationPlayed,
  Value<int> rowid,
});

class $$StonesOwnedTableFilterComposer
    extends Composer<_$AppDatabase, $StonesOwnedTable> {
  $$StonesOwnedTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get stoneId => $composableBuilder(
      column: $table.stoneId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get stage => $composableBuilder(
      column: $table.stage, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get unlockedAt => $composableBuilder(
      column: $table.unlockedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get animationPlayed => $composableBuilder(
      column: $table.animationPlayed,
      builder: (column) => ColumnFilters(column));
}

class $$StonesOwnedTableOrderingComposer
    extends Composer<_$AppDatabase, $StonesOwnedTable> {
  $$StonesOwnedTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get stoneId => $composableBuilder(
      column: $table.stoneId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get stage => $composableBuilder(
      column: $table.stage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get unlockedAt => $composableBuilder(
      column: $table.unlockedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get animationPlayed => $composableBuilder(
      column: $table.animationPlayed,
      builder: (column) => ColumnOrderings(column));
}

class $$StonesOwnedTableAnnotationComposer
    extends Composer<_$AppDatabase, $StonesOwnedTable> {
  $$StonesOwnedTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get stoneId =>
      $composableBuilder(column: $table.stoneId, builder: (column) => column);

  GeneratedColumn<int> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumn<int> get unlockedAt => $composableBuilder(
      column: $table.unlockedAt, builder: (column) => column);

  GeneratedColumn<int> get animationPlayed => $composableBuilder(
      column: $table.animationPlayed, builder: (column) => column);
}

class $$StonesOwnedTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StonesOwnedTable,
    StoneOwnedEntry,
    $$StonesOwnedTableFilterComposer,
    $$StonesOwnedTableOrderingComposer,
    $$StonesOwnedTableAnnotationComposer,
    $$StonesOwnedTableCreateCompanionBuilder,
    $$StonesOwnedTableUpdateCompanionBuilder,
    (
      StoneOwnedEntry,
      BaseReferences<_$AppDatabase, $StonesOwnedTable, StoneOwnedEntry>
    ),
    StoneOwnedEntry,
    PrefetchHooks Function()> {
  $$StonesOwnedTableTableManager(_$AppDatabase db, $StonesOwnedTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StonesOwnedTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StonesOwnedTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StonesOwnedTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> stoneId = const Value.absent(),
            Value<int> stage = const Value.absent(),
            Value<int?> unlockedAt = const Value.absent(),
            Value<int> animationPlayed = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StonesOwnedCompanion(
            stoneId: stoneId,
            stage: stage,
            unlockedAt: unlockedAt,
            animationPlayed: animationPlayed,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String stoneId,
            Value<int> stage = const Value.absent(),
            Value<int?> unlockedAt = const Value.absent(),
            Value<int> animationPlayed = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StonesOwnedCompanion.insert(
            stoneId: stoneId,
            stage: stage,
            unlockedAt: unlockedAt,
            animationPlayed: animationPlayed,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$StonesOwnedTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StonesOwnedTable,
    StoneOwnedEntry,
    $$StonesOwnedTableFilterComposer,
    $$StonesOwnedTableOrderingComposer,
    $$StonesOwnedTableAnnotationComposer,
    $$StonesOwnedTableCreateCompanionBuilder,
    $$StonesOwnedTableUpdateCompanionBuilder,
    (
      StoneOwnedEntry,
      BaseReferences<_$AppDatabase, $StonesOwnedTable, StoneOwnedEntry>
    ),
    StoneOwnedEntry,
    PrefetchHooks Function()>;
typedef $$StonesEquippedTableCreateCompanionBuilder = StonesEquippedCompanion
    Function({
  required String slotId,
  required String stoneId,
  Value<DateTime> equippedAt,
  Value<int> rowid,
});
typedef $$StonesEquippedTableUpdateCompanionBuilder = StonesEquippedCompanion
    Function({
  Value<String> slotId,
  Value<String> stoneId,
  Value<DateTime> equippedAt,
  Value<int> rowid,
});

class $$StonesEquippedTableFilterComposer
    extends Composer<_$AppDatabase, $StonesEquippedTable> {
  $$StonesEquippedTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get slotId => $composableBuilder(
      column: $table.slotId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stoneId => $composableBuilder(
      column: $table.stoneId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get equippedAt => $composableBuilder(
      column: $table.equippedAt, builder: (column) => ColumnFilters(column));
}

class $$StonesEquippedTableOrderingComposer
    extends Composer<_$AppDatabase, $StonesEquippedTable> {
  $$StonesEquippedTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get slotId => $composableBuilder(
      column: $table.slotId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stoneId => $composableBuilder(
      column: $table.stoneId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get equippedAt => $composableBuilder(
      column: $table.equippedAt, builder: (column) => ColumnOrderings(column));
}

class $$StonesEquippedTableAnnotationComposer
    extends Composer<_$AppDatabase, $StonesEquippedTable> {
  $$StonesEquippedTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get slotId =>
      $composableBuilder(column: $table.slotId, builder: (column) => column);

  GeneratedColumn<String> get stoneId =>
      $composableBuilder(column: $table.stoneId, builder: (column) => column);

  GeneratedColumn<DateTime> get equippedAt => $composableBuilder(
      column: $table.equippedAt, builder: (column) => column);
}

class $$StonesEquippedTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StonesEquippedTable,
    StoneEquippedEntry,
    $$StonesEquippedTableFilterComposer,
    $$StonesEquippedTableOrderingComposer,
    $$StonesEquippedTableAnnotationComposer,
    $$StonesEquippedTableCreateCompanionBuilder,
    $$StonesEquippedTableUpdateCompanionBuilder,
    (
      StoneEquippedEntry,
      BaseReferences<_$AppDatabase, $StonesEquippedTable, StoneEquippedEntry>
    ),
    StoneEquippedEntry,
    PrefetchHooks Function()> {
  $$StonesEquippedTableTableManager(
      _$AppDatabase db, $StonesEquippedTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StonesEquippedTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StonesEquippedTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StonesEquippedTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> slotId = const Value.absent(),
            Value<String> stoneId = const Value.absent(),
            Value<DateTime> equippedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StonesEquippedCompanion(
            slotId: slotId,
            stoneId: stoneId,
            equippedAt: equippedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String slotId,
            required String stoneId,
            Value<DateTime> equippedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StonesEquippedCompanion.insert(
            slotId: slotId,
            stoneId: stoneId,
            equippedAt: equippedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$StonesEquippedTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StonesEquippedTable,
    StoneEquippedEntry,
    $$StonesEquippedTableFilterComposer,
    $$StonesEquippedTableOrderingComposer,
    $$StonesEquippedTableAnnotationComposer,
    $$StonesEquippedTableCreateCompanionBuilder,
    $$StonesEquippedTableUpdateCompanionBuilder,
    (
      StoneEquippedEntry,
      BaseReferences<_$AppDatabase, $StonesEquippedTable, StoneEquippedEntry>
    ),
    StoneEquippedEntry,
    PrefetchHooks Function()>;
typedef $$TombstonesTableCreateCompanionBuilder = TombstonesCompanion Function({
  required String id,
  required String entityType,
  required String entityId,
  required String title,
  required String payload,
  required int deletedAt,
  Value<String?> platform,
  Value<String?> externalId,
  Value<String?> slug,
  Value<String?> reason,
  Value<int> isPermanent,
  Value<int> rowid,
});
typedef $$TombstonesTableUpdateCompanionBuilder = TombstonesCompanion Function({
  Value<String> id,
  Value<String> entityType,
  Value<String> entityId,
  Value<String> title,
  Value<String> payload,
  Value<int> deletedAt,
  Value<String?> platform,
  Value<String?> externalId,
  Value<String?> slug,
  Value<String?> reason,
  Value<int> isPermanent,
  Value<int> rowid,
});

class $$TombstonesTableFilterComposer
    extends Composer<_$AppDatabase, $TombstonesTable> {
  $$TombstonesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get platform => $composableBuilder(
      column: $table.platform, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get externalId => $composableBuilder(
      column: $table.externalId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get slug => $composableBuilder(
      column: $table.slug, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reason => $composableBuilder(
      column: $table.reason, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isPermanent => $composableBuilder(
      column: $table.isPermanent, builder: (column) => ColumnFilters(column));
}

class $$TombstonesTableOrderingComposer
    extends Composer<_$AppDatabase, $TombstonesTable> {
  $$TombstonesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get platform => $composableBuilder(
      column: $table.platform, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get externalId => $composableBuilder(
      column: $table.externalId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get slug => $composableBuilder(
      column: $table.slug, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reason => $composableBuilder(
      column: $table.reason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isPermanent => $composableBuilder(
      column: $table.isPermanent, builder: (column) => ColumnOrderings(column));
}

class $$TombstonesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TombstonesTable> {
  $$TombstonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<String> get externalId => $composableBuilder(
      column: $table.externalId, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get isPermanent => $composableBuilder(
      column: $table.isPermanent, builder: (column) => column);
}

class $$TombstonesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TombstonesTable,
    TombstoneEntry,
    $$TombstonesTableFilterComposer,
    $$TombstonesTableOrderingComposer,
    $$TombstonesTableAnnotationComposer,
    $$TombstonesTableCreateCompanionBuilder,
    $$TombstonesTableUpdateCompanionBuilder,
    (
      TombstoneEntry,
      BaseReferences<_$AppDatabase, $TombstonesTable, TombstoneEntry>
    ),
    TombstoneEntry,
    PrefetchHooks Function()> {
  $$TombstonesTableTableManager(_$AppDatabase db, $TombstonesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TombstonesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TombstonesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TombstonesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<String> entityId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<int> deletedAt = const Value.absent(),
            Value<String?> platform = const Value.absent(),
            Value<String?> externalId = const Value.absent(),
            Value<String?> slug = const Value.absent(),
            Value<String?> reason = const Value.absent(),
            Value<int> isPermanent = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TombstonesCompanion(
            id: id,
            entityType: entityType,
            entityId: entityId,
            title: title,
            payload: payload,
            deletedAt: deletedAt,
            platform: platform,
            externalId: externalId,
            slug: slug,
            reason: reason,
            isPermanent: isPermanent,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String entityType,
            required String entityId,
            required String title,
            required String payload,
            required int deletedAt,
            Value<String?> platform = const Value.absent(),
            Value<String?> externalId = const Value.absent(),
            Value<String?> slug = const Value.absent(),
            Value<String?> reason = const Value.absent(),
            Value<int> isPermanent = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TombstonesCompanion.insert(
            id: id,
            entityType: entityType,
            entityId: entityId,
            title: title,
            payload: payload,
            deletedAt: deletedAt,
            platform: platform,
            externalId: externalId,
            slug: slug,
            reason: reason,
            isPermanent: isPermanent,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TombstonesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TombstonesTable,
    TombstoneEntry,
    $$TombstonesTableFilterComposer,
    $$TombstonesTableOrderingComposer,
    $$TombstonesTableAnnotationComposer,
    $$TombstonesTableCreateCompanionBuilder,
    $$TombstonesTableUpdateCompanionBuilder,
    (
      TombstoneEntry,
      BaseReferences<_$AppDatabase, $TombstonesTable, TombstoneEntry>
    ),
    TombstoneEntry,
    PrefetchHooks Function()>;
typedef $$PracticeEventsTableCreateCompanionBuilder = PracticeEventsCompanion
    Function({
  required String id,
  required String canonicalKey,
  required String platform,
  Value<String?> externalSubmissionId,
  required DateTime occurredAt,
  Value<String> language,
  Value<String> status,
  Value<int?> runtimeMs,
  Value<int?> memoryBytes,
  Value<String> source,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$PracticeEventsTableUpdateCompanionBuilder = PracticeEventsCompanion
    Function({
  Value<String> id,
  Value<String> canonicalKey,
  Value<String> platform,
  Value<String?> externalSubmissionId,
  Value<DateTime> occurredAt,
  Value<String> language,
  Value<String> status,
  Value<int?> runtimeMs,
  Value<int?> memoryBytes,
  Value<String> source,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$PracticeEventsTableFilterComposer
    extends Composer<_$AppDatabase, $PracticeEventsTable> {
  $$PracticeEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get canonicalKey => $composableBuilder(
      column: $table.canonicalKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get platform => $composableBuilder(
      column: $table.platform, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get externalSubmissionId => $composableBuilder(
      column: $table.externalSubmissionId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
      column: $table.occurredAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get language => $composableBuilder(
      column: $table.language, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get runtimeMs => $composableBuilder(
      column: $table.runtimeMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get memoryBytes => $composableBuilder(
      column: $table.memoryBytes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$PracticeEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $PracticeEventsTable> {
  $$PracticeEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get canonicalKey => $composableBuilder(
      column: $table.canonicalKey,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get platform => $composableBuilder(
      column: $table.platform, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get externalSubmissionId => $composableBuilder(
      column: $table.externalSubmissionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
      column: $table.occurredAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get language => $composableBuilder(
      column: $table.language, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get runtimeMs => $composableBuilder(
      column: $table.runtimeMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get memoryBytes => $composableBuilder(
      column: $table.memoryBytes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$PracticeEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PracticeEventsTable> {
  $$PracticeEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get canonicalKey => $composableBuilder(
      column: $table.canonicalKey, builder: (column) => column);

  GeneratedColumn<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<String> get externalSubmissionId => $composableBuilder(
      column: $table.externalSubmissionId, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
      column: $table.occurredAt, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get runtimeMs =>
      $composableBuilder(column: $table.runtimeMs, builder: (column) => column);

  GeneratedColumn<int> get memoryBytes => $composableBuilder(
      column: $table.memoryBytes, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PracticeEventsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PracticeEventsTable,
    PracticeEventEntry,
    $$PracticeEventsTableFilterComposer,
    $$PracticeEventsTableOrderingComposer,
    $$PracticeEventsTableAnnotationComposer,
    $$PracticeEventsTableCreateCompanionBuilder,
    $$PracticeEventsTableUpdateCompanionBuilder,
    (
      PracticeEventEntry,
      BaseReferences<_$AppDatabase, $PracticeEventsTable, PracticeEventEntry>
    ),
    PracticeEventEntry,
    PrefetchHooks Function()> {
  $$PracticeEventsTableTableManager(
      _$AppDatabase db, $PracticeEventsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PracticeEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PracticeEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PracticeEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> canonicalKey = const Value.absent(),
            Value<String> platform = const Value.absent(),
            Value<String?> externalSubmissionId = const Value.absent(),
            Value<DateTime> occurredAt = const Value.absent(),
            Value<String> language = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int?> runtimeMs = const Value.absent(),
            Value<int?> memoryBytes = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PracticeEventsCompanion(
            id: id,
            canonicalKey: canonicalKey,
            platform: platform,
            externalSubmissionId: externalSubmissionId,
            occurredAt: occurredAt,
            language: language,
            status: status,
            runtimeMs: runtimeMs,
            memoryBytes: memoryBytes,
            source: source,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String canonicalKey,
            required String platform,
            Value<String?> externalSubmissionId = const Value.absent(),
            required DateTime occurredAt,
            Value<String> language = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int?> runtimeMs = const Value.absent(),
            Value<int?> memoryBytes = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PracticeEventsCompanion.insert(
            id: id,
            canonicalKey: canonicalKey,
            platform: platform,
            externalSubmissionId: externalSubmissionId,
            occurredAt: occurredAt,
            language: language,
            status: status,
            runtimeMs: runtimeMs,
            memoryBytes: memoryBytes,
            source: source,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PracticeEventsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PracticeEventsTable,
    PracticeEventEntry,
    $$PracticeEventsTableFilterComposer,
    $$PracticeEventsTableOrderingComposer,
    $$PracticeEventsTableAnnotationComposer,
    $$PracticeEventsTableCreateCompanionBuilder,
    $$PracticeEventsTableUpdateCompanionBuilder,
    (
      PracticeEventEntry,
      BaseReferences<_$AppDatabase, $PracticeEventsTable, PracticeEventEntry>
    ),
    PracticeEventEntry,
    PrefetchHooks Function()>;
typedef $$PolicyVersionsTableCreateCompanionBuilder = PolicyVersionsCompanion
    Function({
  required String id,
  required String documentType,
  required String version,
  required String policyRevisionId,
  required String title,
  required String effectiveDate,
  required String summary,
  required String contentMarkdown,
  Value<bool> requiresReacceptance,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$PolicyVersionsTableUpdateCompanionBuilder = PolicyVersionsCompanion
    Function({
  Value<String> id,
  Value<String> documentType,
  Value<String> version,
  Value<String> policyRevisionId,
  Value<String> title,
  Value<String> effectiveDate,
  Value<String> summary,
  Value<String> contentMarkdown,
  Value<bool> requiresReacceptance,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$PolicyVersionsTableFilterComposer
    extends Composer<_$AppDatabase, $PolicyVersionsTable> {
  $$PolicyVersionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get documentType => $composableBuilder(
      column: $table.documentType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get policyRevisionId => $composableBuilder(
      column: $table.policyRevisionId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get effectiveDate => $composableBuilder(
      column: $table.effectiveDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get summary => $composableBuilder(
      column: $table.summary, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contentMarkdown => $composableBuilder(
      column: $table.contentMarkdown,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get requiresReacceptance => $composableBuilder(
      column: $table.requiresReacceptance,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$PolicyVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PolicyVersionsTable> {
  $$PolicyVersionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get documentType => $composableBuilder(
      column: $table.documentType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get policyRevisionId => $composableBuilder(
      column: $table.policyRevisionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get effectiveDate => $composableBuilder(
      column: $table.effectiveDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get summary => $composableBuilder(
      column: $table.summary, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contentMarkdown => $composableBuilder(
      column: $table.contentMarkdown,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get requiresReacceptance => $composableBuilder(
      column: $table.requiresReacceptance,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$PolicyVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PolicyVersionsTable> {
  $$PolicyVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get documentType => $composableBuilder(
      column: $table.documentType, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get policyRevisionId => $composableBuilder(
      column: $table.policyRevisionId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get effectiveDate => $composableBuilder(
      column: $table.effectiveDate, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get contentMarkdown => $composableBuilder(
      column: $table.contentMarkdown, builder: (column) => column);

  GeneratedColumn<bool> get requiresReacceptance => $composableBuilder(
      column: $table.requiresReacceptance, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PolicyVersionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PolicyVersionsTable,
    PolicyVersionEntry,
    $$PolicyVersionsTableFilterComposer,
    $$PolicyVersionsTableOrderingComposer,
    $$PolicyVersionsTableAnnotationComposer,
    $$PolicyVersionsTableCreateCompanionBuilder,
    $$PolicyVersionsTableUpdateCompanionBuilder,
    (
      PolicyVersionEntry,
      BaseReferences<_$AppDatabase, $PolicyVersionsTable, PolicyVersionEntry>
    ),
    PolicyVersionEntry,
    PrefetchHooks Function()> {
  $$PolicyVersionsTableTableManager(
      _$AppDatabase db, $PolicyVersionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PolicyVersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PolicyVersionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PolicyVersionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> documentType = const Value.absent(),
            Value<String> version = const Value.absent(),
            Value<String> policyRevisionId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> effectiveDate = const Value.absent(),
            Value<String> summary = const Value.absent(),
            Value<String> contentMarkdown = const Value.absent(),
            Value<bool> requiresReacceptance = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PolicyVersionsCompanion(
            id: id,
            documentType: documentType,
            version: version,
            policyRevisionId: policyRevisionId,
            title: title,
            effectiveDate: effectiveDate,
            summary: summary,
            contentMarkdown: contentMarkdown,
            requiresReacceptance: requiresReacceptance,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String documentType,
            required String version,
            required String policyRevisionId,
            required String title,
            required String effectiveDate,
            required String summary,
            required String contentMarkdown,
            Value<bool> requiresReacceptance = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PolicyVersionsCompanion.insert(
            id: id,
            documentType: documentType,
            version: version,
            policyRevisionId: policyRevisionId,
            title: title,
            effectiveDate: effectiveDate,
            summary: summary,
            contentMarkdown: contentMarkdown,
            requiresReacceptance: requiresReacceptance,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PolicyVersionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PolicyVersionsTable,
    PolicyVersionEntry,
    $$PolicyVersionsTableFilterComposer,
    $$PolicyVersionsTableOrderingComposer,
    $$PolicyVersionsTableAnnotationComposer,
    $$PolicyVersionsTableCreateCompanionBuilder,
    $$PolicyVersionsTableUpdateCompanionBuilder,
    (
      PolicyVersionEntry,
      BaseReferences<_$AppDatabase, $PolicyVersionsTable, PolicyVersionEntry>
    ),
    PolicyVersionEntry,
    PrefetchHooks Function()>;
typedef $$ConsentRecordsTableCreateCompanionBuilder = ConsentRecordsCompanion
    Function({
  required String id,
  required String installationId,
  Value<String?> userLabel,
  required String documentType,
  required String documentVersion,
  required String termsVersion,
  required String privacyVersion,
  required String policyRevisionId,
  required String consentStatus,
  required String acceptanceMethod,
  Value<bool> isMandatory,
  Value<String> storageScope,
  required DateTime acceptedAtUtc,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$ConsentRecordsTableUpdateCompanionBuilder = ConsentRecordsCompanion
    Function({
  Value<String> id,
  Value<String> installationId,
  Value<String?> userLabel,
  Value<String> documentType,
  Value<String> documentVersion,
  Value<String> termsVersion,
  Value<String> privacyVersion,
  Value<String> policyRevisionId,
  Value<String> consentStatus,
  Value<String> acceptanceMethod,
  Value<bool> isMandatory,
  Value<String> storageScope,
  Value<DateTime> acceptedAtUtc,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$ConsentRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ConsentRecordsTable> {
  $$ConsentRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get installationId => $composableBuilder(
      column: $table.installationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userLabel => $composableBuilder(
      column: $table.userLabel, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get documentType => $composableBuilder(
      column: $table.documentType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get documentVersion => $composableBuilder(
      column: $table.documentVersion,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get termsVersion => $composableBuilder(
      column: $table.termsVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get privacyVersion => $composableBuilder(
      column: $table.privacyVersion,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get policyRevisionId => $composableBuilder(
      column: $table.policyRevisionId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get consentStatus => $composableBuilder(
      column: $table.consentStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get acceptanceMethod => $composableBuilder(
      column: $table.acceptanceMethod,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isMandatory => $composableBuilder(
      column: $table.isMandatory, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get storageScope => $composableBuilder(
      column: $table.storageScope, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get acceptedAtUtc => $composableBuilder(
      column: $table.acceptedAtUtc, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$ConsentRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConsentRecordsTable> {
  $$ConsentRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get installationId => $composableBuilder(
      column: $table.installationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userLabel => $composableBuilder(
      column: $table.userLabel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get documentType => $composableBuilder(
      column: $table.documentType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get documentVersion => $composableBuilder(
      column: $table.documentVersion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get termsVersion => $composableBuilder(
      column: $table.termsVersion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get privacyVersion => $composableBuilder(
      column: $table.privacyVersion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get policyRevisionId => $composableBuilder(
      column: $table.policyRevisionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get consentStatus => $composableBuilder(
      column: $table.consentStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get acceptanceMethod => $composableBuilder(
      column: $table.acceptanceMethod,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isMandatory => $composableBuilder(
      column: $table.isMandatory, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get storageScope => $composableBuilder(
      column: $table.storageScope,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get acceptedAtUtc => $composableBuilder(
      column: $table.acceptedAtUtc,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$ConsentRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConsentRecordsTable> {
  $$ConsentRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get installationId => $composableBuilder(
      column: $table.installationId, builder: (column) => column);

  GeneratedColumn<String> get userLabel =>
      $composableBuilder(column: $table.userLabel, builder: (column) => column);

  GeneratedColumn<String> get documentType => $composableBuilder(
      column: $table.documentType, builder: (column) => column);

  GeneratedColumn<String> get documentVersion => $composableBuilder(
      column: $table.documentVersion, builder: (column) => column);

  GeneratedColumn<String> get termsVersion => $composableBuilder(
      column: $table.termsVersion, builder: (column) => column);

  GeneratedColumn<String> get privacyVersion => $composableBuilder(
      column: $table.privacyVersion, builder: (column) => column);

  GeneratedColumn<String> get policyRevisionId => $composableBuilder(
      column: $table.policyRevisionId, builder: (column) => column);

  GeneratedColumn<String> get consentStatus => $composableBuilder(
      column: $table.consentStatus, builder: (column) => column);

  GeneratedColumn<String> get acceptanceMethod => $composableBuilder(
      column: $table.acceptanceMethod, builder: (column) => column);

  GeneratedColumn<bool> get isMandatory => $composableBuilder(
      column: $table.isMandatory, builder: (column) => column);

  GeneratedColumn<String> get storageScope => $composableBuilder(
      column: $table.storageScope, builder: (column) => column);

  GeneratedColumn<DateTime> get acceptedAtUtc => $composableBuilder(
      column: $table.acceptedAtUtc, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ConsentRecordsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ConsentRecordsTable,
    ConsentRecordEntry,
    $$ConsentRecordsTableFilterComposer,
    $$ConsentRecordsTableOrderingComposer,
    $$ConsentRecordsTableAnnotationComposer,
    $$ConsentRecordsTableCreateCompanionBuilder,
    $$ConsentRecordsTableUpdateCompanionBuilder,
    (
      ConsentRecordEntry,
      BaseReferences<_$AppDatabase, $ConsentRecordsTable, ConsentRecordEntry>
    ),
    ConsentRecordEntry,
    PrefetchHooks Function()> {
  $$ConsentRecordsTableTableManager(
      _$AppDatabase db, $ConsentRecordsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConsentRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConsentRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConsentRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> installationId = const Value.absent(),
            Value<String?> userLabel = const Value.absent(),
            Value<String> documentType = const Value.absent(),
            Value<String> documentVersion = const Value.absent(),
            Value<String> termsVersion = const Value.absent(),
            Value<String> privacyVersion = const Value.absent(),
            Value<String> policyRevisionId = const Value.absent(),
            Value<String> consentStatus = const Value.absent(),
            Value<String> acceptanceMethod = const Value.absent(),
            Value<bool> isMandatory = const Value.absent(),
            Value<String> storageScope = const Value.absent(),
            Value<DateTime> acceptedAtUtc = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ConsentRecordsCompanion(
            id: id,
            installationId: installationId,
            userLabel: userLabel,
            documentType: documentType,
            documentVersion: documentVersion,
            termsVersion: termsVersion,
            privacyVersion: privacyVersion,
            policyRevisionId: policyRevisionId,
            consentStatus: consentStatus,
            acceptanceMethod: acceptanceMethod,
            isMandatory: isMandatory,
            storageScope: storageScope,
            acceptedAtUtc: acceptedAtUtc,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String installationId,
            Value<String?> userLabel = const Value.absent(),
            required String documentType,
            required String documentVersion,
            required String termsVersion,
            required String privacyVersion,
            required String policyRevisionId,
            required String consentStatus,
            required String acceptanceMethod,
            Value<bool> isMandatory = const Value.absent(),
            Value<String> storageScope = const Value.absent(),
            required DateTime acceptedAtUtc,
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ConsentRecordsCompanion.insert(
            id: id,
            installationId: installationId,
            userLabel: userLabel,
            documentType: documentType,
            documentVersion: documentVersion,
            termsVersion: termsVersion,
            privacyVersion: privacyVersion,
            policyRevisionId: policyRevisionId,
            consentStatus: consentStatus,
            acceptanceMethod: acceptanceMethod,
            isMandatory: isMandatory,
            storageScope: storageScope,
            acceptedAtUtc: acceptedAtUtc,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ConsentRecordsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ConsentRecordsTable,
    ConsentRecordEntry,
    $$ConsentRecordsTableFilterComposer,
    $$ConsentRecordsTableOrderingComposer,
    $$ConsentRecordsTableAnnotationComposer,
    $$ConsentRecordsTableCreateCompanionBuilder,
    $$ConsentRecordsTableUpdateCompanionBuilder,
    (
      ConsentRecordEntry,
      BaseReferences<_$AppDatabase, $ConsentRecordsTable, ConsentRecordEntry>
    ),
    ConsentRecordEntry,
    PrefetchHooks Function()>;
typedef $$RemindersTableCreateCompanionBuilder = RemindersCompanion Function({
  required String id,
  required int notificationId,
  required String title,
  Value<String> reminderType,
  required String customMessage,
  Value<bool> isEnabled,
  Value<int> hour,
  Value<int> minute,
  Value<String> weekdaysJson,
  Value<String> frequency,
  Value<String> timezoneName,
  Value<bool> quietHoursEnabled,
  Value<int> quietStartHour,
  Value<int> quietStartMinute,
  Value<int> quietEndHour,
  Value<int> quietEndMinute,
  Value<DateTime?> lastScheduledAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$RemindersTableUpdateCompanionBuilder = RemindersCompanion Function({
  Value<String> id,
  Value<int> notificationId,
  Value<String> title,
  Value<String> reminderType,
  Value<String> customMessage,
  Value<bool> isEnabled,
  Value<int> hour,
  Value<int> minute,
  Value<String> weekdaysJson,
  Value<String> frequency,
  Value<String> timezoneName,
  Value<bool> quietHoursEnabled,
  Value<int> quietStartHour,
  Value<int> quietStartMinute,
  Value<int> quietEndHour,
  Value<int> quietEndMinute,
  Value<DateTime?> lastScheduledAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$RemindersTableFilterComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get notificationId => $composableBuilder(
      column: $table.notificationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reminderType => $composableBuilder(
      column: $table.reminderType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customMessage => $composableBuilder(
      column: $table.customMessage, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isEnabled => $composableBuilder(
      column: $table.isEnabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get hour => $composableBuilder(
      column: $table.hour, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get minute => $composableBuilder(
      column: $table.minute, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get weekdaysJson => $composableBuilder(
      column: $table.weekdaysJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get frequency => $composableBuilder(
      column: $table.frequency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get timezoneName => $composableBuilder(
      column: $table.timezoneName, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get quietHoursEnabled => $composableBuilder(
      column: $table.quietHoursEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quietStartHour => $composableBuilder(
      column: $table.quietStartHour,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quietStartMinute => $composableBuilder(
      column: $table.quietStartMinute,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quietEndHour => $composableBuilder(
      column: $table.quietEndHour, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quietEndMinute => $composableBuilder(
      column: $table.quietEndMinute,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastScheduledAt => $composableBuilder(
      column: $table.lastScheduledAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$RemindersTableOrderingComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get notificationId => $composableBuilder(
      column: $table.notificationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reminderType => $composableBuilder(
      column: $table.reminderType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customMessage => $composableBuilder(
      column: $table.customMessage,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
      column: $table.isEnabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get hour => $composableBuilder(
      column: $table.hour, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get minute => $composableBuilder(
      column: $table.minute, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get weekdaysJson => $composableBuilder(
      column: $table.weekdaysJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get frequency => $composableBuilder(
      column: $table.frequency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get timezoneName => $composableBuilder(
      column: $table.timezoneName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get quietHoursEnabled => $composableBuilder(
      column: $table.quietHoursEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quietStartHour => $composableBuilder(
      column: $table.quietStartHour,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quietStartMinute => $composableBuilder(
      column: $table.quietStartMinute,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quietEndHour => $composableBuilder(
      column: $table.quietEndHour,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quietEndMinute => $composableBuilder(
      column: $table.quietEndMinute,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastScheduledAt => $composableBuilder(
      column: $table.lastScheduledAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$RemindersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get notificationId => $composableBuilder(
      column: $table.notificationId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get reminderType => $composableBuilder(
      column: $table.reminderType, builder: (column) => column);

  GeneratedColumn<String> get customMessage => $composableBuilder(
      column: $table.customMessage, builder: (column) => column);

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<int> get hour =>
      $composableBuilder(column: $table.hour, builder: (column) => column);

  GeneratedColumn<int> get minute =>
      $composableBuilder(column: $table.minute, builder: (column) => column);

  GeneratedColumn<String> get weekdaysJson => $composableBuilder(
      column: $table.weekdaysJson, builder: (column) => column);

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<String> get timezoneName => $composableBuilder(
      column: $table.timezoneName, builder: (column) => column);

  GeneratedColumn<bool> get quietHoursEnabled => $composableBuilder(
      column: $table.quietHoursEnabled, builder: (column) => column);

  GeneratedColumn<int> get quietStartHour => $composableBuilder(
      column: $table.quietStartHour, builder: (column) => column);

  GeneratedColumn<int> get quietStartMinute => $composableBuilder(
      column: $table.quietStartMinute, builder: (column) => column);

  GeneratedColumn<int> get quietEndHour => $composableBuilder(
      column: $table.quietEndHour, builder: (column) => column);

  GeneratedColumn<int> get quietEndMinute => $composableBuilder(
      column: $table.quietEndMinute, builder: (column) => column);

  GeneratedColumn<DateTime> get lastScheduledAt => $composableBuilder(
      column: $table.lastScheduledAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RemindersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RemindersTable,
    ReminderEntry,
    $$RemindersTableFilterComposer,
    $$RemindersTableOrderingComposer,
    $$RemindersTableAnnotationComposer,
    $$RemindersTableCreateCompanionBuilder,
    $$RemindersTableUpdateCompanionBuilder,
    (
      ReminderEntry,
      BaseReferences<_$AppDatabase, $RemindersTable, ReminderEntry>
    ),
    ReminderEntry,
    PrefetchHooks Function()> {
  $$RemindersTableTableManager(_$AppDatabase db, $RemindersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<int> notificationId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> reminderType = const Value.absent(),
            Value<String> customMessage = const Value.absent(),
            Value<bool> isEnabled = const Value.absent(),
            Value<int> hour = const Value.absent(),
            Value<int> minute = const Value.absent(),
            Value<String> weekdaysJson = const Value.absent(),
            Value<String> frequency = const Value.absent(),
            Value<String> timezoneName = const Value.absent(),
            Value<bool> quietHoursEnabled = const Value.absent(),
            Value<int> quietStartHour = const Value.absent(),
            Value<int> quietStartMinute = const Value.absent(),
            Value<int> quietEndHour = const Value.absent(),
            Value<int> quietEndMinute = const Value.absent(),
            Value<DateTime?> lastScheduledAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RemindersCompanion(
            id: id,
            notificationId: notificationId,
            title: title,
            reminderType: reminderType,
            customMessage: customMessage,
            isEnabled: isEnabled,
            hour: hour,
            minute: minute,
            weekdaysJson: weekdaysJson,
            frequency: frequency,
            timezoneName: timezoneName,
            quietHoursEnabled: quietHoursEnabled,
            quietStartHour: quietStartHour,
            quietStartMinute: quietStartMinute,
            quietEndHour: quietEndHour,
            quietEndMinute: quietEndMinute,
            lastScheduledAt: lastScheduledAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required int notificationId,
            required String title,
            Value<String> reminderType = const Value.absent(),
            required String customMessage,
            Value<bool> isEnabled = const Value.absent(),
            Value<int> hour = const Value.absent(),
            Value<int> minute = const Value.absent(),
            Value<String> weekdaysJson = const Value.absent(),
            Value<String> frequency = const Value.absent(),
            Value<String> timezoneName = const Value.absent(),
            Value<bool> quietHoursEnabled = const Value.absent(),
            Value<int> quietStartHour = const Value.absent(),
            Value<int> quietStartMinute = const Value.absent(),
            Value<int> quietEndHour = const Value.absent(),
            Value<int> quietEndMinute = const Value.absent(),
            Value<DateTime?> lastScheduledAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RemindersCompanion.insert(
            id: id,
            notificationId: notificationId,
            title: title,
            reminderType: reminderType,
            customMessage: customMessage,
            isEnabled: isEnabled,
            hour: hour,
            minute: minute,
            weekdaysJson: weekdaysJson,
            frequency: frequency,
            timezoneName: timezoneName,
            quietHoursEnabled: quietHoursEnabled,
            quietStartHour: quietStartHour,
            quietStartMinute: quietStartMinute,
            quietEndHour: quietEndHour,
            quietEndMinute: quietEndMinute,
            lastScheduledAt: lastScheduledAt,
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

typedef $$RemindersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RemindersTable,
    ReminderEntry,
    $$RemindersTableFilterComposer,
    $$RemindersTableOrderingComposer,
    $$RemindersTableAnnotationComposer,
    $$RemindersTableCreateCompanionBuilder,
    $$RemindersTableUpdateCompanionBuilder,
    (
      ReminderEntry,
      BaseReferences<_$AppDatabase, $RemindersTable, ReminderEntry>
    ),
    ReminderEntry,
    PrefetchHooks Function()>;
typedef $$ReminderPreferencesTableCreateCompanionBuilder
    = ReminderPreferencesCompanion Function({
  Value<String> id,
  Value<bool> dailyFocusEnabled,
  Value<int> dailyFocusHour,
  Value<int> dailyFocusMinute,
  Value<bool> motivationEnabled,
  Value<String> motivationFrequency,
  Value<bool> quietHoursEnabled,
  Value<int> quietStartHour,
  Value<int> quietStartMinute,
  Value<int> quietEndHour,
  Value<int> quietEndMinute,
  Value<bool> smsEnabled,
  Value<bool> smsConsentGranted,
  Value<String?> smsPhoneNumber,
  Value<String> timezoneName,
  Value<int> lastMotivationIndex,
  Value<DateTime?> lastDailyScheduledAt,
  Value<DateTime?> lastMotivationScheduledAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$ReminderPreferencesTableUpdateCompanionBuilder
    = ReminderPreferencesCompanion Function({
  Value<String> id,
  Value<bool> dailyFocusEnabled,
  Value<int> dailyFocusHour,
  Value<int> dailyFocusMinute,
  Value<bool> motivationEnabled,
  Value<String> motivationFrequency,
  Value<bool> quietHoursEnabled,
  Value<int> quietStartHour,
  Value<int> quietStartMinute,
  Value<int> quietEndHour,
  Value<int> quietEndMinute,
  Value<bool> smsEnabled,
  Value<bool> smsConsentGranted,
  Value<String?> smsPhoneNumber,
  Value<String> timezoneName,
  Value<int> lastMotivationIndex,
  Value<DateTime?> lastDailyScheduledAt,
  Value<DateTime?> lastMotivationScheduledAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$ReminderPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $ReminderPreferencesTable> {
  $$ReminderPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get dailyFocusEnabled => $composableBuilder(
      column: $table.dailyFocusEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dailyFocusHour => $composableBuilder(
      column: $table.dailyFocusHour,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dailyFocusMinute => $composableBuilder(
      column: $table.dailyFocusMinute,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get motivationEnabled => $composableBuilder(
      column: $table.motivationEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get motivationFrequency => $composableBuilder(
      column: $table.motivationFrequency,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get quietHoursEnabled => $composableBuilder(
      column: $table.quietHoursEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quietStartHour => $composableBuilder(
      column: $table.quietStartHour,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quietStartMinute => $composableBuilder(
      column: $table.quietStartMinute,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quietEndHour => $composableBuilder(
      column: $table.quietEndHour, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quietEndMinute => $composableBuilder(
      column: $table.quietEndMinute,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get smsEnabled => $composableBuilder(
      column: $table.smsEnabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get smsConsentGranted => $composableBuilder(
      column: $table.smsConsentGranted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get smsPhoneNumber => $composableBuilder(
      column: $table.smsPhoneNumber,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get timezoneName => $composableBuilder(
      column: $table.timezoneName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastMotivationIndex => $composableBuilder(
      column: $table.lastMotivationIndex,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastDailyScheduledAt => $composableBuilder(
      column: $table.lastDailyScheduledAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastMotivationScheduledAt => $composableBuilder(
      column: $table.lastMotivationScheduledAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$ReminderPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $ReminderPreferencesTable> {
  $$ReminderPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get dailyFocusEnabled => $composableBuilder(
      column: $table.dailyFocusEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dailyFocusHour => $composableBuilder(
      column: $table.dailyFocusHour,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dailyFocusMinute => $composableBuilder(
      column: $table.dailyFocusMinute,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get motivationEnabled => $composableBuilder(
      column: $table.motivationEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get motivationFrequency => $composableBuilder(
      column: $table.motivationFrequency,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get quietHoursEnabled => $composableBuilder(
      column: $table.quietHoursEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quietStartHour => $composableBuilder(
      column: $table.quietStartHour,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quietStartMinute => $composableBuilder(
      column: $table.quietStartMinute,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quietEndHour => $composableBuilder(
      column: $table.quietEndHour,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quietEndMinute => $composableBuilder(
      column: $table.quietEndMinute,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get smsEnabled => $composableBuilder(
      column: $table.smsEnabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get smsConsentGranted => $composableBuilder(
      column: $table.smsConsentGranted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get smsPhoneNumber => $composableBuilder(
      column: $table.smsPhoneNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get timezoneName => $composableBuilder(
      column: $table.timezoneName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastMotivationIndex => $composableBuilder(
      column: $table.lastMotivationIndex,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastDailyScheduledAt => $composableBuilder(
      column: $table.lastDailyScheduledAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastMotivationScheduledAt => $composableBuilder(
      column: $table.lastMotivationScheduledAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$ReminderPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReminderPreferencesTable> {
  $$ReminderPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get dailyFocusEnabled => $composableBuilder(
      column: $table.dailyFocusEnabled, builder: (column) => column);

  GeneratedColumn<int> get dailyFocusHour => $composableBuilder(
      column: $table.dailyFocusHour, builder: (column) => column);

  GeneratedColumn<int> get dailyFocusMinute => $composableBuilder(
      column: $table.dailyFocusMinute, builder: (column) => column);

  GeneratedColumn<bool> get motivationEnabled => $composableBuilder(
      column: $table.motivationEnabled, builder: (column) => column);

  GeneratedColumn<String> get motivationFrequency => $composableBuilder(
      column: $table.motivationFrequency, builder: (column) => column);

  GeneratedColumn<bool> get quietHoursEnabled => $composableBuilder(
      column: $table.quietHoursEnabled, builder: (column) => column);

  GeneratedColumn<int> get quietStartHour => $composableBuilder(
      column: $table.quietStartHour, builder: (column) => column);

  GeneratedColumn<int> get quietStartMinute => $composableBuilder(
      column: $table.quietStartMinute, builder: (column) => column);

  GeneratedColumn<int> get quietEndHour => $composableBuilder(
      column: $table.quietEndHour, builder: (column) => column);

  GeneratedColumn<int> get quietEndMinute => $composableBuilder(
      column: $table.quietEndMinute, builder: (column) => column);

  GeneratedColumn<bool> get smsEnabled => $composableBuilder(
      column: $table.smsEnabled, builder: (column) => column);

  GeneratedColumn<bool> get smsConsentGranted => $composableBuilder(
      column: $table.smsConsentGranted, builder: (column) => column);

  GeneratedColumn<String> get smsPhoneNumber => $composableBuilder(
      column: $table.smsPhoneNumber, builder: (column) => column);

  GeneratedColumn<String> get timezoneName => $composableBuilder(
      column: $table.timezoneName, builder: (column) => column);

  GeneratedColumn<int> get lastMotivationIndex => $composableBuilder(
      column: $table.lastMotivationIndex, builder: (column) => column);

  GeneratedColumn<DateTime> get lastDailyScheduledAt => $composableBuilder(
      column: $table.lastDailyScheduledAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastMotivationScheduledAt => $composableBuilder(
      column: $table.lastMotivationScheduledAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ReminderPreferencesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ReminderPreferencesTable,
    ReminderPreferenceEntry,
    $$ReminderPreferencesTableFilterComposer,
    $$ReminderPreferencesTableOrderingComposer,
    $$ReminderPreferencesTableAnnotationComposer,
    $$ReminderPreferencesTableCreateCompanionBuilder,
    $$ReminderPreferencesTableUpdateCompanionBuilder,
    (
      ReminderPreferenceEntry,
      BaseReferences<_$AppDatabase, $ReminderPreferencesTable,
          ReminderPreferenceEntry>
    ),
    ReminderPreferenceEntry,
    PrefetchHooks Function()> {
  $$ReminderPreferencesTableTableManager(
      _$AppDatabase db, $ReminderPreferencesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReminderPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReminderPreferencesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReminderPreferencesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<bool> dailyFocusEnabled = const Value.absent(),
            Value<int> dailyFocusHour = const Value.absent(),
            Value<int> dailyFocusMinute = const Value.absent(),
            Value<bool> motivationEnabled = const Value.absent(),
            Value<String> motivationFrequency = const Value.absent(),
            Value<bool> quietHoursEnabled = const Value.absent(),
            Value<int> quietStartHour = const Value.absent(),
            Value<int> quietStartMinute = const Value.absent(),
            Value<int> quietEndHour = const Value.absent(),
            Value<int> quietEndMinute = const Value.absent(),
            Value<bool> smsEnabled = const Value.absent(),
            Value<bool> smsConsentGranted = const Value.absent(),
            Value<String?> smsPhoneNumber = const Value.absent(),
            Value<String> timezoneName = const Value.absent(),
            Value<int> lastMotivationIndex = const Value.absent(),
            Value<DateTime?> lastDailyScheduledAt = const Value.absent(),
            Value<DateTime?> lastMotivationScheduledAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ReminderPreferencesCompanion(
            id: id,
            dailyFocusEnabled: dailyFocusEnabled,
            dailyFocusHour: dailyFocusHour,
            dailyFocusMinute: dailyFocusMinute,
            motivationEnabled: motivationEnabled,
            motivationFrequency: motivationFrequency,
            quietHoursEnabled: quietHoursEnabled,
            quietStartHour: quietStartHour,
            quietStartMinute: quietStartMinute,
            quietEndHour: quietEndHour,
            quietEndMinute: quietEndMinute,
            smsEnabled: smsEnabled,
            smsConsentGranted: smsConsentGranted,
            smsPhoneNumber: smsPhoneNumber,
            timezoneName: timezoneName,
            lastMotivationIndex: lastMotivationIndex,
            lastDailyScheduledAt: lastDailyScheduledAt,
            lastMotivationScheduledAt: lastMotivationScheduledAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<bool> dailyFocusEnabled = const Value.absent(),
            Value<int> dailyFocusHour = const Value.absent(),
            Value<int> dailyFocusMinute = const Value.absent(),
            Value<bool> motivationEnabled = const Value.absent(),
            Value<String> motivationFrequency = const Value.absent(),
            Value<bool> quietHoursEnabled = const Value.absent(),
            Value<int> quietStartHour = const Value.absent(),
            Value<int> quietStartMinute = const Value.absent(),
            Value<int> quietEndHour = const Value.absent(),
            Value<int> quietEndMinute = const Value.absent(),
            Value<bool> smsEnabled = const Value.absent(),
            Value<bool> smsConsentGranted = const Value.absent(),
            Value<String?> smsPhoneNumber = const Value.absent(),
            Value<String> timezoneName = const Value.absent(),
            Value<int> lastMotivationIndex = const Value.absent(),
            Value<DateTime?> lastDailyScheduledAt = const Value.absent(),
            Value<DateTime?> lastMotivationScheduledAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ReminderPreferencesCompanion.insert(
            id: id,
            dailyFocusEnabled: dailyFocusEnabled,
            dailyFocusHour: dailyFocusHour,
            dailyFocusMinute: dailyFocusMinute,
            motivationEnabled: motivationEnabled,
            motivationFrequency: motivationFrequency,
            quietHoursEnabled: quietHoursEnabled,
            quietStartHour: quietStartHour,
            quietStartMinute: quietStartMinute,
            quietEndHour: quietEndHour,
            quietEndMinute: quietEndMinute,
            smsEnabled: smsEnabled,
            smsConsentGranted: smsConsentGranted,
            smsPhoneNumber: smsPhoneNumber,
            timezoneName: timezoneName,
            lastMotivationIndex: lastMotivationIndex,
            lastDailyScheduledAt: lastDailyScheduledAt,
            lastMotivationScheduledAt: lastMotivationScheduledAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ReminderPreferencesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ReminderPreferencesTable,
    ReminderPreferenceEntry,
    $$ReminderPreferencesTableFilterComposer,
    $$ReminderPreferencesTableOrderingComposer,
    $$ReminderPreferencesTableAnnotationComposer,
    $$ReminderPreferencesTableCreateCompanionBuilder,
    $$ReminderPreferencesTableUpdateCompanionBuilder,
    (
      ReminderPreferenceEntry,
      BaseReferences<_$AppDatabase, $ReminderPreferencesTable,
          ReminderPreferenceEntry>
    ),
    ReminderPreferenceEntry,
    PrefetchHooks Function()>;
typedef $$SecurityAuditLogsTableCreateCompanionBuilder
    = SecurityAuditLogsCompanion Function({
  required String id,
  required String eventType,
  required String feature,
  Value<String> actorScope,
  required String status,
  Value<String> metadataJson,
  required DateTime occurredAtUtc,
  Value<int> rowid,
});
typedef $$SecurityAuditLogsTableUpdateCompanionBuilder
    = SecurityAuditLogsCompanion Function({
  Value<String> id,
  Value<String> eventType,
  Value<String> feature,
  Value<String> actorScope,
  Value<String> status,
  Value<String> metadataJson,
  Value<DateTime> occurredAtUtc,
  Value<int> rowid,
});

class $$SecurityAuditLogsTableFilterComposer
    extends Composer<_$AppDatabase, $SecurityAuditLogsTable> {
  $$SecurityAuditLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get eventType => $composableBuilder(
      column: $table.eventType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get feature => $composableBuilder(
      column: $table.feature, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get actorScope => $composableBuilder(
      column: $table.actorScope, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get metadataJson => $composableBuilder(
      column: $table.metadataJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get occurredAtUtc => $composableBuilder(
      column: $table.occurredAtUtc, builder: (column) => ColumnFilters(column));
}

class $$SecurityAuditLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $SecurityAuditLogsTable> {
  $$SecurityAuditLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get eventType => $composableBuilder(
      column: $table.eventType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get feature => $composableBuilder(
      column: $table.feature, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get actorScope => $composableBuilder(
      column: $table.actorScope, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get metadataJson => $composableBuilder(
      column: $table.metadataJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get occurredAtUtc => $composableBuilder(
      column: $table.occurredAtUtc,
      builder: (column) => ColumnOrderings(column));
}

class $$SecurityAuditLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SecurityAuditLogsTable> {
  $$SecurityAuditLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get feature =>
      $composableBuilder(column: $table.feature, builder: (column) => column);

  GeneratedColumn<String> get actorScope => $composableBuilder(
      column: $table.actorScope, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get metadataJson => $composableBuilder(
      column: $table.metadataJson, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAtUtc => $composableBuilder(
      column: $table.occurredAtUtc, builder: (column) => column);
}

class $$SecurityAuditLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SecurityAuditLogsTable,
    SecurityAuditLogEntry,
    $$SecurityAuditLogsTableFilterComposer,
    $$SecurityAuditLogsTableOrderingComposer,
    $$SecurityAuditLogsTableAnnotationComposer,
    $$SecurityAuditLogsTableCreateCompanionBuilder,
    $$SecurityAuditLogsTableUpdateCompanionBuilder,
    (
      SecurityAuditLogEntry,
      BaseReferences<_$AppDatabase, $SecurityAuditLogsTable,
          SecurityAuditLogEntry>
    ),
    SecurityAuditLogEntry,
    PrefetchHooks Function()> {
  $$SecurityAuditLogsTableTableManager(
      _$AppDatabase db, $SecurityAuditLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SecurityAuditLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SecurityAuditLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SecurityAuditLogsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> eventType = const Value.absent(),
            Value<String> feature = const Value.absent(),
            Value<String> actorScope = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> metadataJson = const Value.absent(),
            Value<DateTime> occurredAtUtc = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SecurityAuditLogsCompanion(
            id: id,
            eventType: eventType,
            feature: feature,
            actorScope: actorScope,
            status: status,
            metadataJson: metadataJson,
            occurredAtUtc: occurredAtUtc,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String eventType,
            required String feature,
            Value<String> actorScope = const Value.absent(),
            required String status,
            Value<String> metadataJson = const Value.absent(),
            required DateTime occurredAtUtc,
            Value<int> rowid = const Value.absent(),
          }) =>
              SecurityAuditLogsCompanion.insert(
            id: id,
            eventType: eventType,
            feature: feature,
            actorScope: actorScope,
            status: status,
            metadataJson: metadataJson,
            occurredAtUtc: occurredAtUtc,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SecurityAuditLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SecurityAuditLogsTable,
    SecurityAuditLogEntry,
    $$SecurityAuditLogsTableFilterComposer,
    $$SecurityAuditLogsTableOrderingComposer,
    $$SecurityAuditLogsTableAnnotationComposer,
    $$SecurityAuditLogsTableCreateCompanionBuilder,
    $$SecurityAuditLogsTableUpdateCompanionBuilder,
    (
      SecurityAuditLogEntry,
      BaseReferences<_$AppDatabase, $SecurityAuditLogsTable,
          SecurityAuditLogEntry>
    ),
    SecurityAuditLogEntry,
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
  $$ProblemsTableTableManager get problems =>
      $$ProblemsTableTableManager(_db, _db.problems);
  $$SolveRecordsTableTableManager get solveRecords =>
      $$SolveRecordsTableTableManager(_db, _db.solveRecords);
  $$GitHubPushStatesTableTableManager get gitHubPushStates =>
      $$GitHubPushStatesTableTableManager(_db, _db.gitHubPushStates);
  $$SyncStatesTableTableManager get syncStates =>
      $$SyncStatesTableTableManager(_db, _db.syncStates);
  $$RetryQueueEntriesTableTableManager get retryQueueEntries =>
      $$RetryQueueEntriesTableTableManager(_db, _db.retryQueueEntries);
  $$ProblemCatalogItemsTableTableManager get problemCatalogItems =>
      $$ProblemCatalogItemsTableTableManager(_db, _db.problemCatalogItems);
  $$RecommendationHistoriesTableTableManager get recommendationHistories =>
      $$RecommendationHistoriesTableTableManager(
          _db, _db.recommendationHistories);
  $$UserPreferencesTableTableManager get userPreferences =>
      $$UserPreferencesTableTableManager(_db, _db.userPreferences);
  $$StonesOwnedTableTableManager get stonesOwned =>
      $$StonesOwnedTableTableManager(_db, _db.stonesOwned);
  $$StonesEquippedTableTableManager get stonesEquipped =>
      $$StonesEquippedTableTableManager(_db, _db.stonesEquipped);
  $$TombstonesTableTableManager get tombstones =>
      $$TombstonesTableTableManager(_db, _db.tombstones);
  $$PracticeEventsTableTableManager get practiceEvents =>
      $$PracticeEventsTableTableManager(_db, _db.practiceEvents);
  $$PolicyVersionsTableTableManager get policyVersions =>
      $$PolicyVersionsTableTableManager(_db, _db.policyVersions);
  $$ConsentRecordsTableTableManager get consentRecords =>
      $$ConsentRecordsTableTableManager(_db, _db.consentRecords);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db, _db.reminders);
  $$ReminderPreferencesTableTableManager get reminderPreferences =>
      $$ReminderPreferencesTableTableManager(_db, _db.reminderPreferences);
  $$SecurityAuditLogsTableTableManager get securityAuditLogs =>
      $$SecurityAuditLogsTableTableManager(_db, _db.securityAuditLogs);
}
