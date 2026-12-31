import 'package:material_ui/material_ui.dart';

import '../demo_page.dart';

class CurvesDemo extends StatefulWidget {
  const CurvesDemo({super.key});

  @override
  State<CurvesDemo> createState() => _CurvesDemoState();
}

class _CurvesDemoState extends State<CurvesDemo> {
  static const _curves = {
    'linear': Curves.linear,
    'easeIn: разгон': Curves.easeIn,
    'easeOut: торможение': Curves.easeOut,
    'easeInOut': Curves.easeInOut,
    'bounceOut: отскок': Curves.bounceOut,
    'elasticOut: пружина': Curves.elasticOut,
  };

  bool _right = false;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return DemoPage(
      title: 'Кривые',
      explanation:
          'Все круги стартуют и приходят одновременно. Tween отвечает за '
          'начало и конец, Curve за скорость между ними.',
      actions: [
        FilledButton(
          onPressed: () => setState(() => _right = !_right),
          child: const Text('Поехали'),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final MapEntry(key: name, value: curve) in _curves.entries) ...[
            Align(alignment: Alignment.centerLeft, child: Text(name)),
            Padding(
              // elasticOut на мгновение выходит за край.
              padding: const EdgeInsets.fromLTRB(56, 2, 56, 6),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 1500),
                curve: curve,
                alignment: _right
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                heightFactor: 1,
                child: CircleAvatar(radius: 14, backgroundColor: color),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
