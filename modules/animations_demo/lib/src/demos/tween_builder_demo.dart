import 'package:material_ui/material_ui.dart';

import '../demo_page.dart';
import '../motion.dart';

class TweenBuilderDemo extends StatefulWidget {
  const TweenBuilderDemo({super.key});

  @override
  State<TweenBuilderDemo> createState() => _TweenBuilderDemoState();
}

class _TweenBuilderDemoState extends State<TweenBuilderDemo> {
  double _balance = 10000;

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: 'TweenAnimationBuilder',
      explanation:
          'Готового виджета для числа нет, но достаточно задать конец. '
          'Новая анимация начнётся с текущего значения, даже посреди пути.',
      actions: [
        FilledButton(
          onPressed: () => setState(() => _balance += 25000),
          child: const Text('Пополнить'),
        ),
        OutlinedButton(
          onPressed: () => setState(() => _balance = 0),
          child: const Text('Потратить всё'),
        ),
      ],
      child: TweenAnimationBuilder(
        // begin нужен только для первого запуска.
        tween: Tween<double>(begin: 0, end: _balance),
        duration: Motion.long,
        curve: Motion.enter,
        builder: (context, value, child) => Text(
          '${value.round()} ₸',
          style: Theme.of(context).textTheme.displaySmall,
        ),
      ),
    );
  }
}
