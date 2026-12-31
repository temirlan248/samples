import 'package:material_ui/material_ui.dart';

import '../demo_page.dart';
import '../motion.dart';

class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});

  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DemoPage(
      title: 'AnimatedContainer',
      explanation:
          'Контроллера нет. setState меняет размер, цвет и скругление, '
          'а виджет сам проходит путь от старых значений к новым.',
      actions: [
        FilledButton(
          onPressed: () => setState(() => _big = !_big),
          child: const Text('Изменить'),
        ),
      ],
      child: AnimatedContainer(
        duration: Motion.long,
        curve: Motion.emphasized,
        width: _big ? 240 : 100,
        height: _big ? 240 : 100,
        decoration: BoxDecoration(
          color: _big ? colors.tertiary : colors.primary,
          borderRadius: BorderRadius.circular(_big ? 120 : 16),
        ),
      ),
    );
  }
}
