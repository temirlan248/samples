import 'package:async_demo/src/demo_server.dart';
import 'package:async_demo/src/load_error.dart';
import 'package:async_demo/src/posts_api.dart';
import 'package:async_demo/src/posts_tab.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

/// Настоящие запросы к серверу внутри процесса, без моков.
void main() {
  late DemoServer server;
  late http.Client client;
  late PostsApi api;

  setUp(() async {
    server = await DemoServer.start();
    client = http.Client();
    api = PostsApi(client, baseUri: server.uri);
  });
  tearDown(() async {
    client.close();
    await server.close();
  });

  test('успех и пустой список', () async {
    expect(await Scenario.success.load(api), hasLength(5));
    expect(await Scenario.empty.load(api), isEmpty);
  });

  final failures = <Scenario, TypeMatcher<LoadError>>{
    Scenario.notFound: isA<HttpFailure>(),
    Scenario.serverError: isA<HttpFailure>(),
    Scenario.timeout: isA<RequestTimeout>(),
    Scenario.badJson: isA<BadResponse>(),
    Scenario.offline: isA<NoConnection>(),
  };
  for (final MapEntry(key: scenario, value: matcher) in failures.entries) {
    test('ошибка «${scenario.label}»', () async {
      await expectLater(scenario.load(api), throwsA(matcher));
    });
  }
}
