import 'dart:async';

import 'package:animations_demo/src/checkout_button.dart';
import 'package:animations_demo/src/flip_card.dart';
import 'package:animations_demo/src/motion.dart';
import 'package:animations_demo/src/products_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget app(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('список → карточка', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ProductsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Депозит'));
    await tester.pumpAndSettle();

    expect(find.text('Оформить'), findsOneWidget);
    expect(find.text('Заявка займёт минуту'), findsOneWidget);
  });

  testWidgets('кнопка сжимается, ждёт ответа и рисует галочку', (tester) async {
    final response = Completer<void>();
    var successes = 0;
    await tester.pumpWidget(
      app(
        CheckoutButton(
          onPressed: () => response.future,
          onSuccess: () => successes++,
        ),
      ),
    );
    final wide = tester.getSize(find.byType(InkWell)).width;

    await tester.tap(find.text('Оформить'));
    // pumpAndSettle завис бы на бесконечном индикаторе загрузки.
    await tester.pump();
    await tester.pump(Motion.medium);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.getSize(find.byType(InkWell)).width, 56);
    expect(wide, greaterThan(56));

    response.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('checkMark')), findsOneWidget);
    expect(successes, 1);
  });

  testWidgets('после ошибки кнопка возвращается', (tester) async {
    await tester.pumpWidget(
      app(
        CheckoutButton(
          onPressed: () async => throw Exception('сеть'),
          onSuccess: () => fail('успеха быть не должно'),
        ),
      ),
    );

    await tester.tap(find.text('Оформить'));
    await tester.pump();
    await tester.pump(Motion.medium);

    expect(find.text('Оформить'), findsOneWidget);
    expect(find.text('Не получилось, попробуйте ещё раз'), findsOneWidget);
  });

  testWidgets('закрыли экран во время загрузки: ошибки нет', (tester) async {
    final response = Completer<void>();
    await tester.pumpWidget(
      app(
        CheckoutButton(
          onPressed: () => response.future,
          onSuccess: () => fail('экран уже закрыт'),
        ),
      ),
    );
    await tester.tap(find.text('Оформить'));
    await tester.pump();

    await tester.pumpWidget(app(const SizedBox()));
    response.complete();
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('карточка доводится до ближайшей стороны', (tester) async {
    await tester.pumpWidget(
      app(
        const SizedBox(
          width: 300,
          height: 200,
          child: FlipCard(front: Text('лицо'), back: Text('оборот')),
        ),
      ),
    );
    expect(find.text('оборот'), findsNothing);

    await tester.drag(find.byType(FlipCard), const Offset(-250, 0));
    await tester.pumpAndSettle();
    expect(find.text('оборот'), findsOneWidget);
    expect(find.text('лицо'), findsNothing);

    await tester.drag(find.byType(FlipCard), const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(find.text('оборот'), findsOneWidget);
  });
}
