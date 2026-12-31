import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import 'motion.dart';

enum _Status { idle, loading, success }

/// Кнопка сжимается в круг, показывает загрузку, затем рисует галочку.
class CheckoutButton extends StatefulWidget {
  const CheckoutButton({
    super.key,
    required this.onPressed,
    required this.onSuccess,
  });

  final Future<void> Function() onPressed;
  final VoidCallback onSuccess;

  @override
  State<CheckoutButton> createState() => _CheckoutButtonState();
}

class _CheckoutButtonState extends State<CheckoutButton>
    with TickerProviderStateMixin {
  static const _height = 56.0;

  /// 0: широкая кнопка, 1: круг.
  late final AnimationController _shrink;
  late final CurvedAnimation _shrinkCurve;

  /// Доля нарисованной галочки.
  late final AnimationController _check;

  _Status _status = _Status.idle;

  @override
  void initState() {
    super.initState();
    // Не ленивая инициализация: иначе при раннем закрытии экрана
    // контроллер впервые создался бы уже в dispose.
    _shrink = AnimationController(vsync: this, duration: Motion.medium);
    _shrinkCurve = CurvedAnimation(parent: _shrink, curve: Motion.emphasized);
    _check = AnimationController(vsync: this, duration: Motion.medium);
  }

  Future<void> _submit() async {
    if (_status != _Status.idle) return;
    setState(() => _status = _Status.loading);
    unawaited(_shrink.forward());
    try {
      await widget.onPressed();
    } on Exception {
      if (!mounted) return;
      setState(() => _status = _Status.idle);
      unawaited(_shrink.reverse());
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не получилось, попробуйте ещё раз')),
      );
      return;
    }
    // Экран могли закрыть, контроллеры уже освобождены.
    if (!mounted) return;
    setState(() => _status = _Status.success);
    unawaited(_check.forward());
    widget.onSuccess();
  }

  @override
  void dispose() {
    _shrinkCurve.dispose();
    _shrink.dispose();
    _check.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) => AnimatedBuilder(
        animation: _shrinkCurve,
        // child строится один раз, а не на каждом кадре.
        child: Center(
          child: switch (_status) {
            // На обратном пути кнопка ещё узкая: уменьшаем текст, а не переносим.
            _Status.idle => FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Оформить',
                style: TextStyle(color: colors.onPrimary),
              ),
            ),
            _Status.loading => SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(color: colors.onPrimary),
            ),
            _Status.success => CustomPaint(
              key: const Key('checkMark'),
              size: const Size.square(24),
              painter: _CheckPainter(progress: _check, color: colors.onPrimary),
            ),
          },
        ),
        builder: (context, child) => SizedBox(
          width: lerpDouble(constraints.maxWidth, _height, _shrinkCurve.value),
          height: _height,
          child: Material(
            color: colors.primary,
            borderRadius: BorderRadius.circular(_height / 2),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _status == _Status.idle ? _submit : null,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Рисует часть галочки. `repaint` обновляет только paint, без build и layout.
class _CheckPainter extends CustomPainter {
  _CheckPainter({required this.progress, required this.color})
    : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.15, size.height * 0.55)
      ..lineTo(size.width * 0.4, size.height * 0.8)
      ..lineTo(size.width * 0.85, size.height * 0.25);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    for (final metric in path.computeMetrics()) {
      canvas.drawPath(
        metric.extractPath(0, metric.length * progress.value),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_CheckPainter oldDelegate) =>
      color != oldDelegate.color || progress != oldDelegate.progress;
}
