import 'package:flutter_test/flutter_test.dart';
import 'package:inherited_widget_demo/src/aspects_tab.dart';
import 'package:inherited_widget_demo/src/build_counter.dart';
import 'package:inherited_widget_demo/src/notifier_tab.dart';
import 'package:inherited_widget_demo/src/traps_tab.dart';
import 'package:material_ui/material_ui.dart';

Widget app(Widget child) => MaterialApp(home: Scaffold(body: child));

/// Число перестроений карточки с подписью [label].
Finder builds(String label, int count) => find.descendant(
  of: find.widgetWithText(BuildCounter, label),
  matching: find.text('build: $count'),
);

void main() {
  testWidgets('аспект: смена баланса не трогает имя', (tester) async {
    await tester.pumpWidget(app(const AspectsTab()));

    await tester.tap(find.text('Изменить баланс'));
    await tester.pump();

    expect(builds('Аспект name', 1), findsOneWidget);
    expect(builds('Аспект balance', 2), findsOneWidget);
    expect(builds('Вся модель', 2), findsOneWidget);
  });

  testWidgets('InheritedNotifier строит только подписчика', (tester) async {
    await tester.pumpWidget(app(const NotifierTab()));

    await tester.tap(find.text('В корзину'));
    await tester.pump();

    expect(find.text('В корзине: 1'), findsOneWidget);
    expect(builds('Показывает число', 2), findsOneWidget);
    expect(builds('Сосед без подписки', 1), findsOneWidget);
  });

  testWidgets('ближайший, контекст и жизненный цикл', (tester) async {
    await tester.pumpWidget(app(const TrapsTab()));

    expect(find.text('Внутри второго AppConfig: €'), findsOneWidget);
    expect(find.text('context из build: не найден'), findsOneWidget);
    expect(find.text('context из Builder: ₸'), findsOneWidget);

    await tester.ensureVisible(find.text('Сменить валюту'));
    await tester.tap(find.text('Сменить валюту'));
    await tester.pump();
    expect(
      find.text(
        'initState\n'
        'didChangeDependencies: ₸\n'
        'didChangeDependencies: €',
      ),
      findsOneWidget,
    );
  });
}
