import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/network/api_client.dart';
import 'package:codeorbit/core/network/app_network_error.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart' hide Timeout;

void main() {
  group('ApiClient & Reliability Layer', () {
    late HttpServer server;
    late String baseUrl;

    setUp(() async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      baseUrl = 'http://${server.address.host}:${server.port}';
    });

    tearDown(() async {
      await server.close(force: true);
    });

    test('retries 429 honoring Retry-After then recovers on 200', () async {
      var hits = 0;
      server.listen((req) async {
        hits++;
        if (hits == 1) {
          req.response.statusCode = 429;
          req.response.headers.set('Retry-After', '1');
          req.response.write('{"message":"slow down"}');
        } else {
          req.response.statusCode = 200;
          req.response.headers.contentType = ContentType.json;
          req.response.write('{"ok":true}');
        }
        await req.response.close();
      });

      final recordedDelays = <Duration>[];
      final client = ApiClient(
        delayFn: (d) async => recordedDelays.add(d),
        random: math.Random(1),
      );

      final res = await client.request<Map<String, dynamic>>(
        method: 'GET',
        url: '$baseUrl/ping',
        maxAttempts: 3,
      );

      expect(res.data?['ok'], isTrue);
      expect(hits, 2);
      expect(recordedDelays, hasLength(1));
      expect(recordedDelays.first, const Duration(seconds: 1));
    });

    test('retries 5xx then throws ServerUnavailable(503)', () async {
      var hits = 0;
      server.listen((req) async {
        hits++;
        req.response.statusCode = 503;
        req.response.write('unavailable');
        await req.response.close();
      });

      final client = ApiClient(
        delayFn: (_) async {},
        random: math.Random(2),
      );

      await expectLater(
        () => client.request<dynamic>(
          method: 'GET',
          url: '$baseUrl/down',
          maxAttempts: 2,
        ),
        throwsA(
          isA<ServerUnavailable>().having((e) => e.statusCode, 'code', 503),
        ),
      );
      expect(hits, 2);
    });

    test('maps 401 to AuthFailure without retrying', () async {
      var hits = 0;
      server.listen((req) async {
        hits++;
        req.response.statusCode = 401;
        await req.response.close();
      });

      final client = ApiClient(delayFn: (_) async {});
      await expectLater(
        () => client.request<dynamic>(method: 'GET', url: '$baseUrl/auth'),
        throwsA(isA<AuthFailure>().having((e) => e.statusCode, 'code', 401)),
      );
      expect(hits, 1);
    });

    test('maps malformed JSON to InvalidResponse (not DeviceOffline)',
        () async {
      server.listen((req) async {
        req.response.statusCode = 200;
        req.response.headers.contentType = ContentType.json;
        req.response.write('{not valid json');
        await req.response.close();
      });

      final client = ApiClient(delayFn: (_) async {});
      await expectLater(
        () => client.request<dynamic>(method: 'GET', url: '$baseUrl/badjson'),
        throwsA(isA<InvalidResponse>()),
      );
    });

    test('maps slow endpoint to Timeout', () async {
      server.listen((req) async {
        await Future<void>.delayed(const Duration(milliseconds: 250));
        req.response.statusCode = 200;
        await req.response.close();
      });

      final client = ApiClient(
        defaultTimeout: const Duration(milliseconds: 50),
        delayFn: (_) async {},
      );
      await expectLater(
        () => client.request<dynamic>(
          method: 'GET',
          url: '$baseUrl/slow',
          maxAttempts: 1,
        ),
        throwsA(isA<Timeout>()),
      );
    });

    test(
        'detects offline closed port as DeviceOffline and recovers after restart',
        () async {
      final probeServer =
          await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final port = probeServer.port;
      await probeServer.close(force: true);

      final client = ApiClient(delayFn: (_) async {});
      final offlineProbe = await client.checkReachable(
        Uri.parse('http://127.0.0.1:$port/health'),
      );
      expect(offlineProbe.reachable, isFalse);
      expect(offlineProbe.error, isA<DeviceOffline>());

      server.listen((req) async {
        req.response.statusCode = 200;
        await req.response.close();
      });
      final onlineProbe = await client.checkReachable(
        Uri.parse('$baseUrl/health'),
      );
      expect(onlineProbe.reachable, isTrue);
      expect(onlineProbe.error, isNull);
    });

    test('deduplicates concurrent identical GET requests and locks sync source',
        () async {
      var networkHits = 0;
      server.listen((req) async {
        networkHits++;
        await Future<void>.delayed(const Duration(milliseconds: 40));
        req.response.statusCode = 200;
        req.response.headers.contentType = ContentType.json;
        req.response.write(jsonEncode({'count': networkHits}));
        await req.response.close();
      });

      final client = ApiClient(delayFn: (_) async {});
      final responses = await Future.wait(
        List.generate(
          5,
          (_) => client.request<Map<String, dynamic>>(
            method: 'GET',
            url: '$baseUrl/profile',
            deduplicate: true,
          ),
        ),
      );
      expect(networkHits, 1);
      for (final r in responses) {
        expect(r.data?['count'], 1);
      }

      var syncRuns = 0;
      await Future.wait(
        List.generate(
          5,
          (_) => client.syncLock.runExclusive('leetcode', () async {
            syncRuns++;
            await Future<void>.delayed(const Duration(milliseconds: 25));
            return syncRuns;
          }),
        ),
      );
      expect(syncRuns, 1);
    });

    test('maps SocketException host lookup to DnsFailure', () {
      final mapped = ApiClient.classifyError(
        const SocketException('Failed host lookup: example.invalid'),
        host: 'example.invalid',
      );
      expect(mapped, isA<DnsFailure>());
    });

    test(
        'PersistentRetryQueue enqueues, schedules backoff, and clears on success',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final queue = PersistentRetryQueue(db);
      final id = await queue.enqueue(
        taskType: 'github_push',
        payload: const {'solveId': 's-1'},
        delay: Duration.zero,
        errorClass: 'Timeout',
      );

      final due = await queue.getDueTasks(
        now: DateTime.now().add(const Duration(seconds: 1)),
      );
      expect(due.map((e) => e.id), contains(id));

      await queue.markAttemptFailed(
        due.first,
        error: const ServerUnavailable(502),
      );
      final dueImmediately = await queue.getDueTasks();
      expect(dueImmediately, isEmpty);

      await queue.markSucceeded(id);
      final remaining = await queue.getDueTasks(
        now: DateTime.now().add(const Duration(days: 1)),
      );
      expect(remaining, isEmpty);
    });
  });
}
