import 'dart:async';
import 'dart:io';

import 'package:async_demo/src/load_error.dart';
import 'package:async_demo/src/posts_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

PostsApi apiWith(
  Future<http.Response> Function(http.Request request) handler, {
  Duration timeout = const Duration(seconds: 1),
}) =>
    PostsApi(MockClient(handler), baseUri: Uri.http('test'), timeout: timeout);

void main() {
  test('разбирает список постов', () async {
    final api = apiWith(
      (_) async => http.Response('[{"id": 1, "title": "first"}]', 200),
    );

    final posts = await api.fetchPosts();

    expect(posts.single.title, 'first');
  });

  test('код ответа попадает в HttpFailure', () {
    final api = apiWith((_) async => http.Response('', 503));

    expect(
      api.fetchPosts(),
      throwsA(isA<HttpFailure>().having((e) => e.statusCode, 'code', 503)),
    );
  });

  test('HTML вместо JSON', () {
    final api = apiWith((_) async => http.Response('<html>', 200));
    expect(api.fetchPosts(), throwsA(isA<BadResponse>()));
  });

  test('неверный тип поля', () {
    final api = apiWith(
      (_) async => http.Response('[{"id": "1", "title": "x"}]', 200),
    );
    expect(api.fetchPosts(), throwsA(isA<BadResponse>()));
  });

  test('сервер не ответил вовремя', () {
    final api = apiWith(
      (_) => Completer<http.Response>().future,
      timeout: const Duration(milliseconds: 10),
    );
    expect(api.fetchPosts(), throwsA(isA<RequestTimeout>()));
  });

  test('нет сети и ошибка TLS', () {
    final offline = apiWith((_) async => throw http.ClientException('offline'));
    final badTls = apiWith((_) async => throw const HandshakeException());

    expect(offline.fetchPosts(), throwsA(isA<NoConnection>()));
    expect(badTls.fetchPosts(), throwsA(isA<NoConnection>()));
  });

  test('параллельная загрузка отправляет все запросы сразу', () async {
    final gate = Completer<void>();
    var started = 0;
    final api = apiWith((_) async {
      started++;
      await gate.future;
      return http.Response('[{"id": 1, "title": "x"}]', 200);
    });

    final result = api.loadInParallel([1, 2, 3]);
    await pumpEventQueue();
    expect(started, 3);

    gate.complete();
    expect(await result, 3);
  });

  test('последовательная загрузка ждёт каждый ответ', () async {
    final gate = Completer<void>();
    var started = 0;
    final api = apiWith((_) async {
      started++;
      await gate.future;
      return http.Response('[]', 200);
    });

    final result = api.loadSequentially([1, 2, 3]);
    await pumpEventQueue();
    expect(started, 1);

    gate.complete();
    await result;
    expect(started, 3);
  });
}
