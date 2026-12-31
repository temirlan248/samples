import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inherited_widget_demo/src/app_config.dart';

void main() {
  testWidgets('перестраивается только подписанный виджет', (tester) async {
    var subscribed = 0;
    var notSubscribed = 0;

    // Один и тот же объект child в обоих кадрах, как const в приложении.
    final child = Column(
      children: [
        Builder(
          builder: (context) {
            AppConfig.of(context);
            subscribed++;
            return const SizedBox();
          },
        ),
        Builder(
          builder: (context) {
            AppConfig.read(context);
            notSubscribed++;
            return const SizedBox();
          },
        ),
      ],
    );

    Widget app(String currency) =>
        AppConfig(currency: currency, hideBalance: false, child: child);

    await tester.pumpWidget(app('₸'));
    expect((subscribed, notSubscribed), (1, 1));

    // Значения те же: updateShouldNotify вернул false.
    await tester.pumpWidget(app('₸'));
    expect((subscribed, notSubscribed), (1, 1));

    await tester.pumpWidget(app(r'$'));
    expect((subscribed, notSubscribed), (2, 1));
  });

  testWidgets('maybeOf возвращает null, если AppConfig нет', (tester) async {
    AppConfig? config;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          config = AppConfig.maybeOf(context);
          return const SizedBox();
        },
      ),
    );
    expect(config, isNull);
  });
}
