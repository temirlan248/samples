import 'dart:async';

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../demo_page.dart';

class SpringDemo extends StatefulWidget {
  const SpringDemo({super.key});

  @override
  State<SpringDemo> createState() => _SpringDemoState();
}

class _SpringDemoState extends State<SpringDemo>
    with SingleTickerProviderStateMixin {
  // Меньше damping: дольше качается.
  static const _spring = SpringDescription(mass: 1, stiffness: 180, damping: 9);

  /// Сдвиг в пикселях, поэтому границ 0..1 нет.
  late final AnimationController _offset;

  @override
  void initState() {
    super.initState();
    _offset = AnimationController.unbounded(vsync: this, value: 0);
  }

  void _release(DragEndDetails details) {
    unawaited(
      _offset.animateWith(
        // Скорость пальца становится начальной скоростью пружины.
        SpringSimulation(
          _spring,
          _offset.value,
          0,
          details.primaryVelocity ?? 0,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: 'Пружина',
      explanation:
          'Потяните круг вниз и отпустите. Длительность не задана: она '
          'получается из жёсткости, затухания и скорости пальца.',
      child: GestureDetector(
        onVerticalDragStart: (_) => _offset.stop(),
        onVerticalDragUpdate: (details) =>
            _offset.value += details.primaryDelta!,
        onVerticalDragEnd: _release,
        child: AnimatedBuilder(
          animation: _offset,
          child: const CircleAvatar(
            key: Key('ball'),
            radius: 48,
            child: Icon(Icons.sports_basketball, size: 56),
          ),
          builder: (context, child) => Transform.translate(
            offset: Offset(0, _offset.value),
            child: child,
          ),
        ),
      ),
    );
  }
}
