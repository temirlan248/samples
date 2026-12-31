import 'package:animations_demo/src/animations_gallery.dart';
import 'package:animations_demo/src/demos/builder_child_demo.dart';
import 'package:animations_demo/src/demos/tween_builder_demo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final demo in animationDemos) {
    testWidgets('«${demo.title}» открывается и закрывается', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: Builder(builder: demo.builder)),
      );
      // Не pumpAndSettle: shimmer не заканчивается никогда.
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpWidget(const SizedBox());

      expect(tester.takeException(), isNull);
    });
  }

  test('у каждого демо свой ролик', () {
    final ids = animationDemos.map((demo) => demo.id).toSet();
    expect(ids, hasLength(animationDemos.length));
  });

  testWidgets('child в AnimatedBuilder строится один раз', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: BuilderChildDemo()));
    await tester.tap(find.text('Запустить'));
    await tester.pumpAndSettle();

    expect(find.text('в child\nbuild: 1'), findsOneWidget);
    expect(find.text('в builder\nbuild: 1'), findsNothing);
  });

  testWidgets('число доходит до нового значения', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TweenBuilderDemo()));
    await tester.pumpAndSettle();
    expect(find.text('10000 ₸'), findsOneWidget);

    await tester.tap(find.text('Пополнить'));
    await tester.pumpAndSettle();
    expect(find.text('35000 ₸'), findsOneWidget);
  });
}
