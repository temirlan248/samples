import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../demo_page.dart';

class ShimmerDemo extends StatefulWidget {
  const ShimmerDemo({super.key});

  @override
  State<ShimmerDemo> createState() => _ShimmerDemoState();
}

class _ShimmerDemoState extends State<ShimmerDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    unawaited(_controller.repeat());
  }

  @override
  void dispose() {
    // Без dispose повторяющаяся анимация пережила бы экран.
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: 'Shimmer',
      explanation:
          'Серые блоки неподвижны. Движется градиент, которым ShaderMask '
          'закрашивает их на каждом кадре.',
      child: AnimatedBuilder(
        animation: _controller,
        child: const _Skeleton(),
        builder: (context, child) => ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            // Блик проходит слева направо, начиная и заканчивая за краем.
            final center = _controller.value * 4 - 2;
            return LinearGradient(
              begin: Alignment(center - 1, 0),
              end: Alignment(center + 1, 0),
              colors: const [
                Color(0xFFD6D6D6),
                Color(0xFFF5F5F5),
                Color(0xFFD6D6D6),
              ],
            ).createShader(bounds);
          },
          child: child,
        ),
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    Widget block(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFD6D6D6),
        borderRadius: BorderRadius.circular(8),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 24,
      children: [
        for (var i = 0; i < 4; i++)
          Row(
            spacing: 16,
            children: [
              block(56, 56),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [block(200, 16), block(120, 16)],
              ),
            ],
          ),
      ],
    );
  }
}
