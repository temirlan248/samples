import 'package:material_ui/material_ui.dart';

import '../demo_page.dart';
import '../motion.dart';

class AnimatedListDemo extends StatefulWidget {
  const AnimatedListDemo({super.key});

  @override
  State<AnimatedListDemo> createState() => _AnimatedListDemoState();
}

class _AnimatedListDemoState extends State<AnimatedListDemo> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _items = [1, 2, 3];
  int _next = 4;

  // Данные и AnimatedList меняем вместе: сам он за списком не следит.
  void _add() {
    _items.insert(0, _next++);
    _listKey.currentState!.insertItem(0, duration: Motion.medium);
  }

  void _remove() {
    if (_items.isEmpty) return;
    final removed = _items.removeAt(0);
    _listKey.currentState!.removeItem(
      0,
      // Строки в данных уже нет, поэтому её вид для ухода строим отдельно.
      (context, animation) => _Row(number: removed, animation: animation),
      duration: Motion.medium,
    );
  }

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: 'AnimatedList',
      explanation:
          'Высота строки растёт от нуля, поэтому соседи раздвигаются плавно. '
          'При удалении всё идёт в обратную сторону.',
      actions: [
        FilledButton(onPressed: _add, child: const Text('Добавить')),
        OutlinedButton(onPressed: _remove, child: const Text('Удалить')),
      ],
      child: AnimatedList(
        key: _listKey,
        initialItemCount: _items.length,
        itemBuilder: (context, index, animation) =>
            _Row(number: _items[index], animation: animation),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.number, required this.animation});

  final int number;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return SizeTransition(
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: Card(child: ListTile(title: Text('Операция $number'))),
      ),
    );
  }
}
