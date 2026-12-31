import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../demo_page.dart';
import '../motion.dart';

class PainterDemo extends StatefulWidget {
  const PainterDemo({super.key});

  @override
  State<PainterDemo> createState() => _PainterDemoState();
}

class _PainterDemoState extends State<PainterDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress;

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(vsync: this, duration: Motion.long);
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _animateTo(double value) =>
      unawaited(_progress.animateTo(value, curve: Motion.enter));

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DemoPage(
      title: 'CustomPainter',
      explanation:
          'Кольцо рисует CustomPainter. Анимация передана в repaint, '
          'поэтому на кадр идёт только paint, без build и layout.',
      actions: [
        for (final value in [0.25, 0.7, 1.0])
          OutlinedButton(
            onPressed: () => _animateTo(value),
            child: Text('${(value * 100).round()}%'),
          ),
      ],
      // Без границы вместе с кольцом рисовались бы и соседи по слою.
      child: RepaintBoundary(
        child: CustomPaint(
          size: const Size.square(200),
          painter: _RingPainter(
            progress: _progress,
            color: colors.primary,
            background: colors.surfaceContainerHighest,
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.color,
    required this.background,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(12);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 24
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, paint..color = background);
    // Начинаем сверху: ноль у drawArc справа.
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress.value,
      false,
      paint..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      color != oldDelegate.color ||
      background != oldDelegate.background ||
      progress != oldDelegate.progress;
}
