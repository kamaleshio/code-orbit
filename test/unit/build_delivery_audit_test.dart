import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Build & Web Delivery Configuration Audit (Phase 3)', () {
    test(
        'Nginx configuration includes rate limiting, healthz and cache headers',
        () async {
      final nginxFile = File('docker/nginx.conf');
      expect(nginxFile.existsSync(), isTrue);

      final content = nginxFile.readAsStringSync();

      // Item 36: Rate limiting
      expect(content, contains('limit_req_zone'));
      expect(content, contains('limit_req zone=preview_limit'));

      // Item 21: Health check
      expect(content, contains('location = /healthz'));
      expect(content, contains('"status":"healthy"'));

      // Item 4 & 13: Cache headers
      expect(content, contains('public, max-age=31536000, immutable'));
      expect(content, contains('no-store, no-cache, must-revalidate'));

      // Item 7: Gzip compression
      expect(content, contains('gzip on;'));
    });

    test(
        'Android build configuration enforces R8, minification, and shrinkResources',
        () async {
      final gradleFile = File('android/app/build.gradle');
      expect(gradleFile.existsSync(), isTrue);

      final content = gradleFile.readAsStringSync();

      // Item 8: Minify & Shrink
      expect(content, contains('minifyEnabled true'));
      expect(content, contains('shrinkResources true'));
      expect(content, contains('proguardFiles'));

      // Proguard rules exist
      final proguardFile = File('android/app/proguard-rules.pro');
      expect(proguardFile.existsSync(), isTrue);
    });

    test('Dockerfile includes obfuscation, symbols split, and healthcheck', () {
      final dockerfile = File('Dockerfile');
      expect(dockerfile.existsSync(), isTrue);

      final content = dockerfile.readAsStringSync();

      // Item 8 & 9: Obfuscate, symbols, split-per-abi
      expect(content, contains('--obfuscate'));
      expect(content, contains('--split-debug-info=/out/symbols'));
      expect(content, contains('--split-per-abi'));

      // Item 21: Docker HEALTHCHECK
      expect(content, contains('HEALTHCHECK'));
      expect(content, contains('http://127.0.0.1/healthz'));
    });
  });
}
