import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../demo_page.dart';

class ControllerDemo extends StatefulWidget {
  const ControllerDemo({super.key});

  @override
  State<ControllerDemo> createState() => _ControllerDemoState();
}

class _ControllerDemoState extends State<ControllerDemo>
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
      title: 'AnimationController',
      explanation:
          'Контроллер выдаёт число от 0 до 1 на каждом кадре. Его можно '
          'остановить, развернуть или задать вручную ползунком.',
      actions: [
        FilledButton(
          onPressed: () => unawaited(_controller.forward()),
          child: const Text('Вперёд'),
        ),
        OutlinedButton(onPressed: _controller.stop, child: const Text('Пауза')),
        OutlinedButton(
          onPressed: () => unawaited(_controller.reverse()),
          child: const Text('Назад'),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 32,
        children: [
          RotationTransition(
            turns: _controller,
            child: const Icon(Icons.settings, size: 140),
          ),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) => Slider(
              value: _controller.value,
              // Присваивание value останавливает идущую анимацию.
              onChanged: (value) => _controller.value = value,
            ),
          ),
        ],
      ),
    );
  }
}
