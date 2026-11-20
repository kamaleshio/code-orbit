import 'package:flutter_test/flutter_test.dart';
import 'package:codeorbit/core/utils/url_validator.dart';

void main() {
  group('UrlValidator', () {
    test('returns true for valid https URL', () {
      expect(
        UrlValidator.isValidWebUrl('https://leetcode.com/problems/two-sum'),
        isTrue,
      );
    });

    test('returns true for valid http URL', () {
      expect(
        UrlValidator.isValidWebUrl(
            'http://codeforces.com/problemset/problem/1/A'),
        isTrue,
      );
    });

    test('returns false for null or empty URL', () {
      expect(UrlValidator.isValidWebUrl(null), isFalse);
      expect(UrlValidator.isValidWebUrl(''), isFalse);
      expect(UrlValidator.isValidWebUrl('   '), isFalse);
    });

    test('returns false for invalid scheme or plain text', () {
      expect(UrlValidator.isValidWebUrl('just some text'), isFalse);
      expect(UrlValidator.isValidWebUrl('ftp://example.com/file'), isFalse);
      expect(UrlValidator.isValidWebUrl('javascript:void(0)'), isFalse);
    });
  });
}
