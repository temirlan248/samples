import 'package:async_demo/src/posts_api.dart';
import 'package:async_demo/src/posts_tab.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('ошибка → «Повторить» → список', (tester) async {
    var requests = 0;
    final client = MockClient((_) async {
      requests++;
      return requests == 1
          ? http.Response('', 500)
          : http.Response('[{"id": 1, "title": "first"}]', 200);
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PostsTab(api: PostsApi(client, baseUri: Uri.http('test'))),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Сервер временно недоступен (500)'), findsOneWidget);

    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Успех: 1'), findsOneWidget);
    expect(find.text('first'), findsOneWidget);
  });

  testWidgets('пустой список', (tester) async {
    final client = MockClient((_) async => http.Response('[]', 200));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PostsTab(api: PostsApi(client, baseUri: Uri.http('test'))),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Постов нет'), findsOneWidget);
  });
}
