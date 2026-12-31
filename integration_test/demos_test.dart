// Сценарии для записи роликов. Запуск: bash tool/record_demos.sh
// Строки REC_START и REC_STOP читает скрипт: по ним он включает запись.
// ignore_for_file: avoid_print

import 'package:animations_demo/animations_demo.dart';
import 'package:async_demo/async_demo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inherited_widget_demo/inherited_widget_demo.dart';
import 'package:integration_test/integration_test.dart';
import 'package:isolates_streams_demo/isolates_streams_demo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platform_channels_demo/platform_channels_demo.dart';
import 'package:samples/main.dart';

typedef Scenario = Future<void> Function(WidgetTester tester);

Future<void> pause([int milliseconds = 1500]) =>
    Future<void>.delayed(Duration(milliseconds: milliseconds));

/// Нажимает на текст, при необходимости прокручивая экран.
Future<void> tap(WidgetTester tester, String text, {int then = 1500}) async {
  final finder = find.text(text);
  // Без проверки ensureVisible сдвинул бы и TabBarView: он тоже прокручивается.
  if (finder.hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(finder);
  }
  await pause(300);
  await tester.tap(finder);
  await pause(then);
}

/// Прокручивает ленивый список: секции ниже экрана ещё не созданы.
Future<void> scrollTo(WidgetTester tester, String text) async {
  await tester.scrollUntilVisible(
    find.text(text),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await pause(500);
}

Future<void> waitFor(WidgetTester tester, Finder finder) async {
  final deadline = DateTime.now().add(const Duration(seconds: 40));
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(deadline)) fail('Не дождались: $finder');
    await pause(100);
  }
  await pause(1200);
}

Future<void> drag(WidgetTester tester, Finder finder, Offset offset) async {
  await tester.timedDrag(finder, offset, const Duration(milliseconds: 900));
  await pause();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      // Кадры идут как в обычном приложении, иначе анимаций не видно.
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  /// [clip]: модуль/имя ролика.
  void record(String clip, Widget screen, Scenario scenario) {
    testWidgets(clip, (tester) async {
      await tester.pumpWidget(MyApp(key: UniqueKey(), home: screen));
      await pause(800);
      print('REC_START:$clip');
      await pause(2000);
      try {
        await scenario(tester);
      } finally {
        print('REC_STOP:$clip');
        await pause(3500);
      }
    }, timeout: const Timeout(Duration(minutes: 3)));
  }

  group('async', () {
    record('async_demo/api', const AsyncDemoScreen(), (tester) async {
      for (final label in ['Успех', 'Пусто', '404', '500']) {
        await tap(tester, label, then: 2200);
      }
      await tap(tester, 'Таймаут', then: 2500);
      await tap(tester, 'Не JSON', then: 2200);
      await tap(tester, 'Нет сети', then: 1800);
    });

    record('async_demo/speed', const AsyncDemoScreen(), (tester) async {
      await tap(tester, 'Скорость');
      await tap(tester, 'Сравнить');
      await waitFor(tester, find.textContaining('Future.wait:'));
      await pause();
    });

    record('async_demo/file', const AsyncDemoScreen(), (tester) async {
      await tap(tester, 'Файл');
      await tap(tester, 'Прочитать файл', then: 500);
      await waitFor(tester, find.textContaining('Готово'));
    });
  });

  group('isolates', () {
    const screen = IsolatesStreamsScreen();

    record('isolates_streams_demo/compare', screen, (tester) async {
      for (final label in [
        'Главный изолят',
        'async без изолята',
        'Isolate.run',
        'Четыре изолята',
      ]) {
        await tap(tester, label, then: 0);
        await waitFor(tester, find.text('Итог: $label'));
      }
    });

    record('isolates_streams_demo/worker', screen, (tester) async {
      await scrollTo(tester, 'Посчитать');
      await tap(tester, 'Посчитать', then: 900);
      final cancel = find.text('Отменить');
      // На быстром устройстве расчёт мог уже закончиться.
      if (cancel.evaluate().isNotEmpty) await tester.tap(cancel);
      await pause();
      await tap(tester, 'Посчитать', then: 0);
      await waitFor(tester, find.textContaining('Простых чисел:'));
      await tap(tester, 'Ошибка в изоляте', then: 2000);
    });

    record('isolates_streams_demo/streams', screen, (tester) async {
      await scrollTo(tester, 'Слушатель 1');
      await tap(tester, 'Слушатель 1', then: 2500);
      await tap(tester, 'Слушатель 2', then: 2500);
      await scrollTo(tester, 'Запустить');
      await tap(tester, 'Запустить', then: 6000);
    });
  });

  group('animations', () {
    final scenarios = <String, Scenario>{
      '01_implicit': (tester) async {
        await tap(tester, 'Изменить');
        await tap(tester, 'Изменить');
      },
      '02_switcher': (tester) async {
        for (var i = 0; i < 4; i++) {
          await tap(tester, 'Прибавить', then: 700);
        }
      },
      '03_tween_builder': (tester) async {
        await tap(tester, 'Пополнить');
        await tap(tester, 'Пополнить');
        await tap(tester, 'Потратить всё');
      },
      '04_curves': (tester) async {
        await tap(tester, 'Поехали', then: 2200);
        await tap(tester, 'Поехали', then: 2200);
      },
      '05_animated_list': (tester) async {
        await tap(tester, 'Добавить', then: 800);
        await tap(tester, 'Добавить', then: 800);
        await tap(tester, 'Удалить', then: 800);
        await tap(tester, 'Удалить', then: 800);
      },
      '06_controller': (tester) async {
        await tap(tester, 'Вперёд', then: 800);
        await tap(tester, 'Пауза', then: 800);
        await tap(tester, 'Вперёд');
        await tap(tester, 'Назад', then: 2200);
        // Прогресс вручную.
        await tester.timedDragFrom(
          tester.getTopLeft(find.byType(Slider)) +
              Offset(24, tester.getSize(find.byType(Slider)).height / 2),
          const Offset(220, 0),
          const Duration(milliseconds: 1200),
        );
        await pause(1000);
      },
      '07_flip': (tester) async {
        final card = find.byKey(const Key('card'));
        await drag(tester, card, const Offset(-250, 0));
        await drag(tester, card, const Offset(250, 0));
      },
      '08_spring': (tester) async {
        final ball = find.byKey(const Key('ball'));
        await drag(tester, ball, const Offset(0, 180));
        await pause(1000);
        await drag(tester, ball, const Offset(0, -180));
        await pause(1000);
      },
      '09_shimmer': (tester) => pause(3500),
      '10_painter': (tester) async {
        for (final label in ['25%', '70%', '100%']) {
          await tap(tester, label, then: 1300);
        }
      },
      '11_button': (tester) async {
        await tap(tester, 'Оформить', then: 2800);
        await tap(tester, 'Оформить', then: 3000);
      },
      '12_builder_child': (tester) => tap(tester, 'Запустить', then: 3000),
      '13_scenario': (tester) async {
        await tap(tester, 'Депозит', then: 1800);
        await tap(tester, 'Оформить', then: 3500);
        await tester.tap(find.byType(BackButton));
        await pause();
      },
    };

    for (final demo in animationDemos) {
      record(
        'animations_demo/${demo.id}',
        Builder(builder: demo.builder),
        scenarios[demo.id]!,
      );
    }
  });

  group('inherited widget', () {
    const screen = InheritedWidgetScreen();

    record('inherited_widget_demo/basics', screen, (tester) async {
      await tap(tester, r'Знак $ вместо ₸', then: 2200);
      await tap(tester, 'Скрыть баланс');
      await tap(tester, 'Скрыть баланс');
      await tap(tester, 'Пополнить на 1000', then: 2200);
    });

    record('inherited_widget_demo/aspects', screen, (tester) async {
      await tap(tester, 'Аспекты');
      await tap(tester, 'Изменить баланс');
      await tap(tester, 'Изменить баланс');
      await tap(tester, 'Изменить имя', then: 2000);
    });

    record('inherited_widget_demo/notifier', screen, (tester) async {
      await tap(tester, 'Notifier');
      for (var i = 0; i < 3; i++) {
        await tap(tester, 'В корзину', then: 800);
      }
      for (var i = 0; i < 3; i++) {
        await tap(tester, 'Через setState', then: 800);
      }
    });

    record('inherited_widget_demo/traps', screen, (tester) async {
      await tap(tester, 'Ловушки');
      await tap(tester, 'Сменить валюту');
      await tap(tester, 'Сменить валюту', then: 2000);
    });
  });

  group('platform channels', () {
    const screen = PlatformChannelsScreen();

    record('platform_channels_demo/method', screen, (tester) async {
      for (final label in ['Батарея', 'Устройство', 'Типы']) {
        await tap(tester, label, then: 2000);
      }
      await tap(tester, 'Ошибка', then: 2000);
      await tap(tester, 'Нет метода', then: 2000);
    });

    record('platform_channels_demo/threads', screen, (tester) async {
      await scrollTo(tester, 'Фоновая очередь');
      for (final label in ['Главный поток', 'Executor', 'Фоновая очередь']) {
        await tap(tester, label, then: 0);
        await waitFor(tester, find.textContaining('$label: '));
      }
    });

    record('platform_channels_demo/events', screen, (tester) async {
      await scrollTo(tester, 'Датчика нет');
      await tap(tester, 'Акселерометр', then: 2500);
      await tap(tester, 'Остановить');
      await tap(tester, 'Датчика нет', then: 2000);
      await scrollTo(tester, 'Отправить');
      await tap(tester, 'Отправить', then: 4000);
    });
  });
}
