import 'package:codeorbit/features/integrations/data/github/path_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GitHubPathBuilder - Language Extensions', () {
    test('maps python variants to .py', () {
      expect(GitHubPathBuilder.getExtensionForLanguage('Python'), '.py');
      expect(GitHubPathBuilder.getExtensionForLanguage('Python3'), '.py');
      expect(GitHubPathBuilder.getExtensionForLanguage('pythondata'), '.py');
      expect(GitHubPathBuilder.getExtensionForLanguage('Python 3.10'), '.py');
    });

    test('maps c++ variants to .cpp', () {
      expect(GitHubPathBuilder.getExtensionForLanguage('cpp'), '.cpp');
      expect(GitHubPathBuilder.getExtensionForLanguage('C++'), '.cpp');
      expect(GitHubPathBuilder.getExtensionForLanguage('C++20 (GCC 13-64)'),
          '.cpp');
      expect(GitHubPathBuilder.getExtensionForLanguage('clang++'), '.cpp');
    });

    test('maps java variants to .java', () {
      expect(GitHubPathBuilder.getExtensionForLanguage('Java'), '.java');
      expect(GitHubPathBuilder.getExtensionForLanguage('Java 21'), '.java');
      expect(GitHubPathBuilder.getExtensionForLanguage('OpenJDK 17'), '.java');
    });

    test('maps javascript and typescript correctly', () {
      expect(GitHubPathBuilder.getExtensionForLanguage('JavaScript'), '.js');
      expect(GitHubPathBuilder.getExtensionForLanguage('Node.js'), '.js');
      expect(GitHubPathBuilder.getExtensionForLanguage('TypeScript'), '.ts');
      expect(GitHubPathBuilder.getExtensionForLanguage('ts'), '.ts');
    });

    test('maps other competitive languages', () {
      expect(GitHubPathBuilder.getExtensionForLanguage('Go'), '.go');
      expect(GitHubPathBuilder.getExtensionForLanguage('golang'), '.go');
      expect(GitHubPathBuilder.getExtensionForLanguage('Rust'), '.rs');
      expect(GitHubPathBuilder.getExtensionForLanguage('Kotlin'), '.kt');
      expect(GitHubPathBuilder.getExtensionForLanguage('Swift'), '.swift');
      expect(GitHubPathBuilder.getExtensionForLanguage('Ruby'), '.rb');
      expect(GitHubPathBuilder.getExtensionForLanguage('PHP'), '.php');
      expect(GitHubPathBuilder.getExtensionForLanguage('Dart'), '.dart');
      expect(GitHubPathBuilder.getExtensionForLanguage('MySQL'), '.sql');
      expect(GitHubPathBuilder.getExtensionForLanguage('Bash'), '.sh');
      expect(GitHubPathBuilder.getExtensionForLanguage('Racket'), '.rkt');
      expect(GitHubPathBuilder.getExtensionForLanguage('Erlang'), '.erl');
      expect(GitHubPathBuilder.getExtensionForLanguage('Elixir'), '.ex');
      expect(GitHubPathBuilder.getExtensionForLanguage('Haskell'), '.hs');
      expect(GitHubPathBuilder.getExtensionForLanguage('unknown_lang'), '.txt');
      expect(GitHubPathBuilder.getExtensionForLanguage(null), '.txt');
    });
  });

  group('GitHubPathBuilder - Number Padding', () {
    test('pads 1, 2, 3 digit numbers to 4 digits', () {
      expect(GitHubPathBuilder.padProblemNumber('1'), '0001');
      expect(GitHubPathBuilder.padProblemNumber('42'), '0042');
      expect(GitHubPathBuilder.padProblemNumber('789'), '0789');
    });

    test('preserves 4+ digit numbers', () {
      expect(GitHubPathBuilder.padProblemNumber('1024'), '1024');
      expect(GitHubPathBuilder.padProblemNumber('12345'), '12345');
    });

    test('handles null and dirty input safely', () {
      expect(GitHubPathBuilder.padProblemNumber(null), '0000');
      expect(GitHubPathBuilder.padProblemNumber(''), '0000');
      expect(GitHubPathBuilder.padProblemNumber('#15'), '0015');
    });
  });

  group('GitHubPathBuilder - Slug Sanitization (Bug-proofing 3)', () {
    test(r'removes forbidden filesystem characters (< > : " / \ | ? *)', () {
      const dirty = r'two/sum:part<2>?"*\';
      final cleaned = GitHubPathBuilder.sanitizeSlug(dirty);
      expect(cleaned, isNot(contains('/')));
      expect(cleaned, isNot(contains(':')));
      expect(cleaned, isNot(contains('<')));
      expect(cleaned, isNot(contains('>')));
      expect(cleaned, isNot(contains('?')));
      expect(cleaned, isNot(contains('"')));
      expect(cleaned, isNot(contains('*')));
    });

    test('guards Windows reserved device names', () {
      expect(GitHubPathBuilder.sanitizeSlug('con'), '_con');
      expect(GitHubPathBuilder.sanitizeSlug('aux'), '_aux');
      expect(GitHubPathBuilder.sanitizeSlug('nul'), '_nul');
      expect(GitHubPathBuilder.sanitizeSlug('prn'), '_prn');
      expect(GitHubPathBuilder.sanitizeSlug('com1'), '_com1');
      expect(GitHubPathBuilder.sanitizeSlug('lpt1'), '_lpt1');
    });

    test('trims dots and dashes at boundaries', () {
      expect(GitHubPathBuilder.sanitizeSlug('...two-sum...'), 'two-sum');
      expect(GitHubPathBuilder.sanitizeSlug('---two-sum---'), 'two-sum');
    });

    test('truncates excessively long slugs beyond 100 chars', () {
      final veryLong = 'a' * 150;
      final sanitized = GitHubPathBuilder.sanitizeSlug(veryLong);
      expect(sanitized.length, lessThanOrEqualTo(100));
    });
  });

  group('GitHubPathBuilder - Directory & File Path Construction', () {
    test('builds full directory hierarchy with difficulty and padding', () {
      final dir = GitHubPathBuilder.buildProblemDirectory(
        syncFolder: 'LeetCode',
        rawNumber: '1',
        rawSlug: 'two-sum',
        difficulty: 'Easy',
        useDifficultyFolders: true,
      );
      expect(dir, 'leetcode/Easy/0001-two-sum');
    });

    test('builds solution file path with language extension', () {
      const dir = 'leetcode/Easy/0001-two-sum';
      final path = GitHubPathBuilder.buildSolutionFilePath(
        problemDirectory: dir,
        rawSlug: 'two-sum',
        language: 'Python3',
        useTimestampFilenames: false,
      );
      expect(path, 'leetcode/Easy/0001-two-sum/two-sum.py');
    });

    test('builds timestamped solution filename when requested', () {
      const dir = 'leetcode/Easy/0001-two-sum';
      final solved = DateTime.utc(2026, 11, 20, 12, 0, 0);
      final path = GitHubPathBuilder.buildSolutionFilePath(
        problemDirectory: dir,
        rawSlug: 'two-sum',
        language: 'C++',
        solvedAt: solved,
        useTimestampFilenames: true,
      );
      expect(path, contains('two-sum-'));
      expect(path, endsWith('.cpp'));
    });
  });
}
