import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../demo_page.dart';

/// Одна анимация, два способа. Счётчик показывает цену ошибки.
class BuilderChildDemo extends StatefulWidget {
  const BuilderChildDemo({super.key});

  @override
  State<BuilderChildDemo> createState() => _BuilderChildDemoState();
}

class _BuilderChildDemoState extends State<BuilderChildDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: 'Оптимизация: child',
      explanation:
          'Слева карточка создаётся внутри builder и строится каждый кадр. '
          'Справа передана через child и строится один раз.',
      actions: [
        FilledButton(
          onPressed: () => unawaited(_controller.forward(from: 0)),
          child: const Text('Запустить'),
        ),
      ],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => Transform.rotate(
              angle: _controller.value * 6.28,
              // Не const намеренно: новый объект на каждом кадре.
              // ignore: prefer_const_constructors
              child: CountingCard(label: 'в builder'),
            ),
          ),
          AnimatedBuilder(
            animation: _controller,
            child: const CountingCard(label: 'в child'),
            builder: (context, child) =>
                Transform.rotate(angle: _controller.value * 6.28, child: child),
          ),
        ],
      ),
    );
  }
}

/// Считает собственные вызовы build.
class CountingCard extends StatefulWidget {
  const CountingCard({super.key, required this.label});

  final String label;

  @override
  State<CountingCard> createState() => _CountingCardState();
}

class _CountingCardState extends State<CountingCard> {
  int _builds = 0;

  @override
  Widget build(BuildContext context) {
    _builds++;
    return Card(
      child: SizedBox.square(
        dimension: 120,
        child: Center(
          child: Text(
            '${widget.label}\nbuild: $_builds',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
