import 'package:material_ui/material_ui.dart';

import 'demos/animated_list_demo.dart';
import 'demos/builder_child_demo.dart';
import 'demos/controller_demo.dart';
import 'demos/curves_demo.dart';
import 'demos/implicit_demo.dart';
import 'demos/painter_demo.dart';
import 'demos/shimmer_demo.dart';
import 'demos/small_demos.dart';
import 'demos/spring_demo.dart';
import 'demos/switcher_demo.dart';
import 'demos/tween_builder_demo.dart';
import 'products_screen.dart';

/// Одно демо галереи. [id] совпадает с именем ролика в docs.
class AnimationDemo {
  const AnimationDemo(this.id, this.title, this.subtitle, this.builder);

  final String id;
  final String title;
  final String subtitle;
  final WidgetBuilder builder;
}

/// От простого к сложному.
final animationDemos = <AnimationDemo>[
  AnimationDemo(
    '01_implicit',
    'AnimatedContainer',
    'Implicit: поменяли значение, виджет анимирует сам',
    (_) => const ImplicitDemo(),
  ),
  AnimationDemo(
    '02_switcher',
    'AnimatedSwitcher',
    'Implicit: замена одного виджета другим',
    (_) => const SwitcherDemo(),
  ),
  AnimationDemo(
    '03_tween_builder',
    'TweenAnimationBuilder',
    'Implicit: число бежит к новому значению',
    (_) => const TweenBuilderDemo(),
  ),
  AnimationDemo(
    '04_curves',
    'Кривые',
    'Одно движение, разная скорость',
    (_) => const CurvesDemo(),
  ),
  AnimationDemo(
    '05_animated_list',
    'AnimatedList',
    'Появление и удаление строк',
    (_) => const AnimatedListDemo(),
  ),
  AnimationDemo(
    '06_controller',
    'AnimationController',
    'Explicit: пуск, пауза, назад, прогресс вручную',
    (_) => const ControllerDemo(),
  ),
  AnimationDemo(
    '07_flip',
    'Переворот карточки',
    'Explicit: прогрессом управляет палец',
    (_) => const FlipDemo(),
  ),
  AnimationDemo(
    '08_spring',
    'Пружина',
    'Физика вместо длительности',
    (_) => const SpringDemo(),
  ),
  AnimationDemo(
    '09_shimmer',
    'Shimmer',
    'Повторяющаяся анимация загрузки',
    (_) => const ShimmerDemo(),
  ),
  AnimationDemo(
    '10_painter',
    'CustomPainter',
    'Кольцо прогресса: только перерисовка',
    (_) => const PainterDemo(),
  ),
  AnimationDemo(
    '11_button',
    'Кнопка с состояниями',
    'Несколько контроллеров вместе',
    (_) => const ButtonDemo(),
  ),
  AnimationDemo(
    '12_builder_child',
    'Оптимизация: child',
    'Сколько раз строится содержимое',
    (_) => const BuilderChildDemo(),
  ),
  AnimationDemo(
    '13_scenario',
    'Сценарий с Hero',
    'Список → карточка → заявка',
    (_) => const ProductsScreen(),
  ),
];

class AnimationsGallery extends StatelessWidget {
  const AnimationsGallery({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Анимации')),
      body: ListView(
        children: [
          for (final demo in animationDemos)
            ListTile(
              title: Text(demo.title),
              subtitle: Text(demo.subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: demo.builder)),
            ),
        ],
      ),
    );
  }
}
