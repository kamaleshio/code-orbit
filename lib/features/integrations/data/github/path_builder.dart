/// Builds repository file paths and sanitizes filenames, slugs, and language
/// extensions for clean, reliable GitHub repository organization.
/// Fulfills Bug-proofing Requirement 3 (cross-platform path safety & language mapping).
class GitHubPathBuilder {
  const GitHubPathBuilder();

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

    final cleanFolder =
        syncFolder.trim().replaceAll(RegExp(r'[<>:"\\|?*]'), '');
    if (cleanFolder.isNotEmpty && cleanFolder.toLowerCase() != 'root') {
      segments.add(cleanFolder);
    }

    if (useDifficultyFolders && difficulty != null && difficulty.isNotEmpty) {
      final cleanDiff = difficulty.trim().capitalize();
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

    return segments.join('/');
  }

  /// Computes the relative solution file path within the repository.
  static String buildSolutionFilePath({
    required String problemDirectory,
    required String rawSlug,
    required String? language,
    DateTime? solvedAt,
    bool useTimestampFilenames = false,
  }) {
    final cleanSlug = sanitizeSlug(rawSlug);
    final ext = getExtensionForLanguage(language);

    final String filename;
    if (useTimestampFilenames && solvedAt != null) {
      final ts = solvedAt.millisecondsSinceEpoch ~/ 1000;
      filename = '$cleanSlug-$ts$ext';
    } else {
      filename = '$cleanSlug$ext';
    }

    return '$problemDirectory/$filename';
  }
}

extension _StringExt on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
