/// Builds repository file paths and sanitizes filenames, slugs, and language
/// extensions for clean, reliable GitHub repository organization.
/// Fulfills Bug-proofing Requirement 3 (cross-platform path safety & language mapping).
class GitHubPathBuilder {
  const GitHubPathBuilder();

  static const Map<String, String> _commonCombiningNfcMap = <String, String>{
    'A\u0300': '\u00C0',
    'A\u0301': '\u00C1',
    'A\u0302': '\u00C2',
    'A\u0303': '\u00C3',
    'A\u0308': '\u00C4',
    'C\u0327': '\u00C7',
    'E\u0300': '\u00C8',
    'E\u0301': '\u00C9',
    'E\u0302': '\u00CA',
    'E\u0308': '\u00CB',
    'I\u0301': '\u00CD',
    'N\u0303': '\u00D1',
    'O\u0301': '\u00D3',
    'U\u0301': '\u00DA',
    'U\u0308': '\u00DC',
    'a\u0300': '\u00E0',
    'a\u0301': '\u00E1',
    'a\u0302': '\u00E2',
    'a\u0303': '\u00E3',
    'a\u0308': '\u00E4',
    'c\u0327': '\u00E7',
    'e\u0300': '\u00E8',
    'e\u0301': '\u00E9',
    'e\u0302': '\u00EA',
    'e\u0308': '\u00EB',
    'i\u0301': '\u00ED',
    'n\u0303': '\u00F1',
    'o\u0301': '\u00F3',
    'u\u0301': '\u00FA',
    'u\u0308': '\u00FC',
  };

  /// Normalizes common NFD combining diacritics into composed NFC form
  /// and strips zero-width joiners so repository paths are deterministic.
  static String normalizeUnicodeNfc(String input) {
    var out = input.replaceAll(RegExp(r'[\u200B-\u200D\uFEFF]'), '');
    for (final entry in _commonCombiningNfcMap.entries) {
      out = out.replaceAll(entry.key, entry.value);
    }
    return out;
  }

  static const Set<String> _windowsReservedNames = <String>{
    'CON',
    'PRN',
    'AUX',
    'NUL',
    'COM1',
    'COM2',
    'COM3',
    'COM4',
    'COM5',
    'COM6',
    'COM7',
    'COM8',
    'COM9',
    'LPT1',
    'LPT2',
    'LPT3',
    'LPT4',
    'LPT5',
    'LPT6',
    'LPT7',
    'LPT8',
    'LPT9',
  };

  /// Maps language identifiers reported by LeetCode and Codeforces to file extensions.
  static String getExtensionForLanguage(String? language) {
    if (language == null || language.trim().isEmpty) return '.txt';
    final normalized = language.toLowerCase().trim();

    if (normalized.contains('python') || normalized == 'pythondata') {
      return '.py';
    }
    if (normalized.contains('c++') ||
        normalized.contains('cpp') ||
        normalized.contains('clang++')) {
      return '.cpp';
    }
    if (normalized == 'c' ||
        normalized.startsWith('c ') ||
        normalized.startsWith('gnu c') ||
        normalized.contains('clang')) {
      return '.c';
    }
    if ((normalized.contains('java') || normalized.contains('openjdk')) &&
        !normalized.contains('javascript')) {
      return '.java';
    }
    if (normalized.contains('c#') || normalized.contains('csharp')) {
      return '.cs';
    }
    if (normalized.contains('typescript') || normalized == 'ts') {
      return '.ts';
    }
    if (normalized.contains('javascript') ||
        normalized == 'js' ||
        normalized.contains('node')) {
      return '.js';
    }
    if (normalized == 'go' || normalized.contains('golang')) {
      return '.go';
    }
    if (normalized.contains('rust')) {
      return '.rs';
    }
    if (normalized.contains('kotlin')) {
      return '.kt';
    }
    if (normalized.contains('swift')) {
      return '.swift';
    }
    if (normalized.contains('ruby')) {
      return '.rb';
    }
    if (normalized.contains('php')) {
      return '.php';
    }
    if (normalized.contains('scala')) {
      return '.scala';
    }
    if (normalized.contains('dart')) {
      return '.dart';
    }
    if (normalized.contains('sql') ||
        normalized.contains('mysql') ||
        normalized.contains('postgresql') ||
        normalized.contains('mssql') ||
        normalized.contains('oracle')) {
      return '.sql';
    }
    if (normalized.contains('bash') || normalized == 'sh') {
      return '.sh';
    }
    if (normalized.contains('racket')) {
      return '.rkt';
    }
    if (normalized.contains('erlang')) {
      return '.erl';
    }
    if (normalized.contains('elixir')) {
      return '.ex';
    }
    if (normalized.contains('haskell')) {
      return '.hs';
    }
    return '.txt';
  }

  /// Zero-pads problem numbers (e.g. 1 -> "0001", 42 -> "0042", 1530 -> "1530").
  static String padProblemNumber(String? rawNumber) {
    if (rawNumber == null || rawNumber.trim().isEmpty) return '0000';
    final cleaned = rawNumber.trim().replaceAll(RegExp('[^0-9]'), '');
    if (cleaned.isEmpty) return '0000';
    if (cleaned.length < 4) {
      return cleaned.padLeft(4, '0');
    }
    return cleaned;
  }

  /// Sanitizes slugs, filenames, and folder names against OS reserved characters,
  /// Windows devices (CON, PRN, etc.), dots, trailing spaces, and length limits.
  static String sanitizeSlug(String? rawSlug) {
    if (rawSlug == null || rawSlug.trim().isEmpty) return 'unnamed-problem';
    var slug = rawSlug.trim().toLowerCase();

    // Replace invalid filesystem characters: < > : " / \ | ? *
    slug = slug.replaceAll(RegExp(r'[<>:"/\\|?*]'), '-');

    // Replace non-ascii spaces and multiple dashes
    slug = slug.replaceAll(RegExp(r'\s+'), '-');
    slug = slug.replaceAll(RegExp('-+'), '-');

    // Remove leading/trailing dashes and dots
    slug = slug.replaceAll(RegExp('^[.-]+'), '');
    slug = slug.replaceAll(RegExp(r'[.-]+$'), '');

    if (slug.isEmpty) slug = 'problem';

    // Guard Windows reserved words
    final upperBase = slug.toUpperCase();
    if (_windowsReservedNames.contains(upperBase)) {
      slug = '_$slug';
    }

    // Limit maximum slug length to 100 characters to prevent path overflow
    if (slug.length > 100) {
      slug = slug.substring(0, 100).replaceAll(RegExp(r'-+$'), '');
    }

    return slug;
  }

  /// Sanitizes a single path segment while preserving original casing (e.g.
  /// `Python3`, `C++`), removing control characters, separators, and traversal.
  static String sanitizeSingleSegmentPreservingCase(
    String? rawSegment, {
    String fallback = 'unknown',
  }) {
    if (rawSegment == null || rawSegment.trim().isEmpty) return fallback;
    var seg = normalizeUnicodeNfc(rawSegment)
        .trim()
        .replaceAll(_controlOrBidiChars, '')
        .replaceAll(_encodedTraversal, '-')
        .replaceAll(_forbiddenPathChars, '-')
        .replaceAll(RegExp(r'\s+'), '-')
        .replaceAll(RegExp('-+'), '-')
        .replaceAll(RegExp('^[.-]+'), '')
        .replaceAll(RegExp(r'[.-]+$'), '');
    while (seg.contains('..')) {
      seg = seg.replaceAll('..', '');
    }
    if (seg.isEmpty || seg == '.' || seg == '..') return fallback;
    if (_windowsReservedNames.contains(seg.split('.').first.toUpperCase())) {
      seg = '_$seg';
    }
    if (seg.length > 100) {
      seg = seg.substring(0, 100).replaceAll(RegExp(r'-+$'), '');
    }
    return seg.isEmpty ? fallback : seg;
  }

  static const Set<String> reservedProblemFilenames = <String>{
    'readme.md',
    'memo.txt',
    'solution.md',
  };

  static const Set<String> reservedRepoTopDirectories = <String>{
    '.git',
    '.github',
    '.gitlab',
    '.hg',
    '.svn',
  };

  static final RegExp _controlOrBidiChars =
      RegExp(r'[\x00-\x1F\x7F\u202A-\u202E\u2066-\u2069]');
  static final RegExp _encodedTraversal =
      RegExp('%(?:2e|2f|5c|00)', caseSensitive: false);
  static final RegExp _forbiddenPathChars = RegExp(r'[<>:"/\\|?*]');
  static final RegExp _windowsDrivePrefix = RegExp('^[a-zA-Z]:');

  /// Validates a single-segment sketch filename (Unicode letters/numbers/hyphens/dots allowed).
  /// Returns `null` if valid, or a human-readable rejection reason if unsafe.
  static String? validateSketchFilename(
    String? rawName, {
    Iterable<String> extraReservedLowerNames = const [],
  }) {
    if (rawName == null) return 'Sketch filename cannot be empty.';
    final name = rawName.trim();
    if (name.isEmpty) return 'Sketch filename cannot be empty.';
    if (name.length > 120) {
      return 'Sketch filename is too long (max 120 chars).';
    }
    if (_controlOrBidiChars.hasMatch(name)) {
      return 'Sketch filename contains invalid control characters.';
    }
    if (_windowsDrivePrefix.hasMatch(name)) {
      return 'Sketch filename cannot contain a drive prefix.';
    }
    if (name.contains('/') || name.contains(r'\')) {
      return 'Sketch filename cannot contain path separators.';
    }
    if (_encodedTraversal.hasMatch(name)) {
      return 'Sketch filename cannot contain URL-encoded path characters.';
    }
    if (name == '.' || name == '..' || name.contains('..')) {
      return 'Sketch filename cannot contain traversal sequences.';
    }
    if (name.startsWith('.')) {
      return 'Sketch filename cannot start with a dot.';
    }
    if (_forbiddenPathChars.hasMatch(name)) {
      return 'Sketch filename contains forbidden filesystem characters.';
    }

    final baseWithoutExt = name.split('.').first.toUpperCase();
    if (_windowsReservedNames.contains(baseWithoutExt)) {
      return 'Sketch filename uses a reserved OS device name.';
    }

    final lower = name.toLowerCase();
    if (reservedProblemFilenames.contains(lower)) {
      return 'Sketch filename "$name" conflicts with a reserved repository file.';
    }
    for (final reserved in extraReservedLowerNames) {
      if (reserved.toLowerCase() == lower) {
        return 'Sketch filename "$name" conflicts with an existing or reserved file.';
      }
    }
    return null;
  }

  /// Validates and trims [rawName], throwing [ArgumentError] on unsafe or
  /// colliding sketch filenames.
  static String assertValidSketchFilename(
    String? rawName, {
    Iterable<String> extraReservedLowerNames = const [],
  }) {
    final error = validateSketchFilename(
      rawName,
      extraReservedLowerNames: extraReservedLowerNames,
    );
    if (error != null) {
      throw ArgumentError.value(rawName, 'sketchName', error);
    }
    return rawName!.trim();
  }

  /// Validates a GitHub `syncFolder` configuration. Empty or `"root"` are valid
  /// and resolve to repository root; traversal, absolute paths, backslashes,
  /// hidden/reserved repo directories (`.git`, `.github`), and invalid segments
  /// are rejected.
  static String? validateSyncFolder(String? rawFolder) {
    if (rawFolder == null) return null;
    final trimmed = rawFolder.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'root') return null;

    if (_controlOrBidiChars.hasMatch(trimmed)) {
      return 'Sync folder contains invalid control characters.';
    }
    if (_windowsDrivePrefix.hasMatch(trimmed)) {
      return 'Sync folder cannot contain a drive prefix.';
    }
    if (trimmed.startsWith('/') || trimmed.endsWith('/')) {
      return 'Sync folder cannot start or end with "/".';
    }
    if (trimmed.contains(r'\')) {
      return 'Sync folder cannot contain backslashes.';
    }
    if (_encodedTraversal.hasMatch(trimmed)) {
      return 'Sync folder cannot contain URL-encoded path characters.';
    }

    final parts = trimmed.split('/');
    for (var i = 0; i < parts.length; i++) {
      final seg = parts[i].trim();
      if (seg.isEmpty) {
        return 'Sync folder cannot contain empty path segments.';
      }
      if (seg == '.' || seg == '..' || seg.contains('..')) {
        return 'Sync folder cannot contain "." or ".." path segments.';
      }
      if (seg.startsWith('.')) {
        return 'Sync folder segments cannot start with a dot.';
      }
      if (_forbiddenPathChars.hasMatch(seg)) {
        return 'Sync folder contains forbidden filesystem characters.';
      }
      if (_windowsReservedNames.contains(seg.split('.').first.toUpperCase())) {
        return 'Sync folder uses a reserved OS device name.';
      }
      if (i == 0 && reservedRepoTopDirectories.contains(seg.toLowerCase())) {
        return 'Sync folder cannot target reserved directory "$seg".';
      }
    }
    return null;
  }

  /// Normalizes and validates [rawFolder], throwing [ArgumentError] if invalid.
  static String normalizeSyncFolder(String? rawFolder) {
    final error = validateSyncFolder(rawFolder);
    if (error != null) {
      throw ArgumentError.value(rawFolder, 'syncFolder', error);
    }
    if (rawFolder == null) return '';
    final trimmed = rawFolder.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'root') return '';
    return trimmed.split('/').map((s) => s.trim()).join('/');
  }

  /// Validates a complete relative GitHub repository path. Returns `null` if
  /// valid, or a rejection reason if invalid or escaping [requiredPrefix].
  static String? validateRepoPath(
    String rawPath, {
    String? requiredPrefix,
  }) {
    final trimmed = rawPath.trim();
    if (trimmed.isEmpty) {
      return 'Repository path cannot be empty.';
    }
    if (_controlOrBidiChars.hasMatch(trimmed)) {
      return 'Repository path contains invalid control characters.';
    }
    if (_windowsDrivePrefix.hasMatch(trimmed) ||
        trimmed.startsWith('/') ||
        trimmed.endsWith('/')) {
      return 'Repository path must be a relative non-directory path.';
    }
    if (trimmed.contains(r'\')) {
      return 'Repository path cannot contain backslashes.';
    }
    if (_encodedTraversal.hasMatch(trimmed)) {
      return 'Repository path cannot contain encoded traversal characters.';
    }

    final segments = trimmed.split('/');
    for (var i = 0; i < segments.length; i++) {
      final seg = segments[i];
      if (seg.isEmpty) {
        return 'Repository path contains empty segments.';
      }
      if (seg == '.' || seg == '..' || seg.contains('..')) {
        return 'Repository path cannot contain traversal segments.';
      }
      if (_forbiddenPathChars.hasMatch(seg)) {
        return 'Repository path contains forbidden filesystem characters.';
      }
      if (_windowsReservedNames.contains(seg.split('.').first.toUpperCase())) {
        return 'Repository path uses a reserved OS device name.';
      }
      if (i == 0 && reservedRepoTopDirectories.contains(seg.toLowerCase())) {
        return 'Repository path cannot target reserved directory "$seg".';
      }
    }

    final normalized = segments.join('/');
    if (requiredPrefix != null && requiredPrefix.trim().isNotEmpty) {
      final normalizedPrefix =
          requiredPrefix.trim().replaceAll(RegExp(r'/+$'), '');
      if (normalized != normalizedPrefix &&
          !normalized.startsWith('$normalizedPrefix/')) {
        return 'Repository path escapes required directory "$normalizedPrefix".';
      }
    }
    return null;
  }

  /// Validates and normalizes a complete relative GitHub repository path.
  /// Rejects traversal (`..`), absolute paths, backslashes, encoded separators,
  /// control characters, empty segments, and `.git`/`.github` writes. If
  /// [requiredPrefix] is non-empty, enforces path containment inside that directory.
  static String validateAndNormalizeRepoPath(
    String rawPath, {
    String? requiredPrefix,
  }) {
    final nfcPath = normalizeUnicodeNfc(rawPath);
    final error = validateRepoPath(nfcPath, requiredPrefix: requiredPrefix);
    if (error != null) {
      throw ArgumentError.value(rawPath, 'path', error);
    }
    return nfcPath.trim().split('/').join('/');
  }

  /// Computes the relative problem directory path within the repository.
  static String buildProblemDirectory({
    required String syncFolder,
    required String? rawNumber,
    required String? rawSlug,
    String? difficulty,
    String? language,
    bool useDifficultyFolders = true,
    bool useLanguageFolders = false,
  }) {
    final segments = <String>[];

    final cleanFolder = normalizeSyncFolder(syncFolder);
    if (cleanFolder.isNotEmpty) {
      segments.addAll(cleanFolder.split('/'));
    }

    if (useDifficultyFolders && difficulty != null && difficulty.isNotEmpty) {
      final cleanDiff = sanitizeSlug(difficulty).capitalize();
      segments.add(cleanDiff);
    }

    if (useLanguageFolders && language != null && language.isNotEmpty) {
      final cleanLang = sanitizeSlug(language).capitalize();
      segments.add(cleanLang);
    }

    final paddedNumber = padProblemNumber(rawNumber);
    final cleanSlug = sanitizeSlug(rawSlug);
    final folderName = '$paddedNumber-$cleanSlug';
    segments.add(folderName);

    return validateAndNormalizeRepoPath(segments.join('/'));
  }

  /// Computes the relative solution file path within the repository.
  static String buildSolutionFilePath({
    required String problemDirectory,
    required String rawSlug,
    required String? language,
    DateTime? solvedAt,
    bool useTimestampFilenames = false,
  }) {
    final safeDir = validateAndNormalizeRepoPath(problemDirectory);
    final cleanSlug = sanitizeSlug(rawSlug);
    final ext = getExtensionForLanguage(language);

    final String filename;
    if (useTimestampFilenames && solvedAt != null) {
      final ts = solvedAt.millisecondsSinceEpoch ~/ 1000;
      filename = '$cleanSlug-$ts$ext';
    } else {
      filename = '$cleanSlug$ext';
    }

    return validateAndNormalizeRepoPath(
      '$safeDir/$filename',
      requiredPrefix: safeDir,
    );
  }
}

extension _StringExt on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
