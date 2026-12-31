import 'package:material_ui/material_ui.dart';

import '../demo_page.dart';
import '../motion.dart';

class SwitcherDemo extends StatefulWidget {
  const SwitcherDemo({super.key});

  @override
  State<SwitcherDemo> createState() => _SwitcherDemoState();
}

class _SwitcherDemoState extends State<SwitcherDemo> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.displayLarge;
    return DemoPage(
      title: 'AnimatedSwitcher',
      explanation:
          'Слева у цифры есть ValueKey, и старая уступает место новой. '
          'Справа ключа нет: для Flutter это тот же Text, анимации не будет.',
      actions: [
        FilledButton(
          onPressed: () => setState(() => _count++),
          child: const Text('Прибавить'),
        ),
      ],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          AnimatedSwitcher(
            duration: Motion.medium,
            transitionBuilder: _transition,
            child: Text('$_count', key: ValueKey(_count), style: style),
          ),
          AnimatedSwitcher(
            duration: Motion.medium,
            transitionBuilder: _transition,
            child: Text('$_count', style: style),
          ),
        ],
      ),
    );
  }

  static Widget _transition(Widget child, Animation<double> animation) =>
      FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: animation, child: child),
      );
}
