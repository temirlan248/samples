import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'motion.dart';

/// Переворот карточки пальцем: прогрессом управляет жест, а не время.
class FlipCard extends StatefulWidget {
  const FlipCard({super.key, required this.front, required this.back});

  final Widget front;
  final Widget back;

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard>
    with SingleTickerProviderStateMixin {
  // 0: лицевая сторона, 1: обратная.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Motion.medium,
  );

  void _onDragUpdate(DragUpdateDetails details) {
    final width = context.size?.width ?? 1;
    // Значение само ограничено отрезком 0..1.
    _controller.value -= details.primaryDelta! / width;
  }

  void _onDragEnd(DragEndDetails details) {
    // Доводим до ближайшей стороны.
    unawaited(
      _controller.animateTo(
        _controller.value > 0.5 ? 1 : 0,
        curve: Motion.enter,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: _onDragUpdate,
      onHorizontalDragEnd: _onDragEnd,
      child: AnimatedBuilder(
        animation: _controller,
        // Обе стороны созданы один раз: каждый кадр меняется только Transform.
        builder: (context, _) {
          final angle = _controller.value * math.pi;
          final showBack = angle > math.pi / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            child: IndexedStack(
              index: showBack ? 1 : 0,
              sizing: StackFit.passthrough,
              children: [
                RepaintBoundary(child: widget.front),
                // Обратная сторона повёрнута, чтобы текст не был зеркальным.
                Transform.flip(
                  flipX: true,
                  child: RepaintBoundary(child: widget.back),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
