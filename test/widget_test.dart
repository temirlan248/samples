import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:samples/main.dart';

void main() {
  testWidgets('с главного экрана открывается каждое демо', (tester) async {
    await tester.pumpWidget(const MyApp());

    // Async не открываем: он сразу идёт в сеть, его тесты в самом модуле.
    for (final title in [
      'Изоляты и стримы',
      'Анимации',
      'InheritedWidget и DI',
      'Platform channels',
    ]) {
      await tester.tap(find.text(title));
      // Не pumpAndSettle: на экранах с замером индикатор крутится всегда.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Демо ИПР'), findsNothing);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Демо ИПР'), findsOneWidget);
    }
  });
}
