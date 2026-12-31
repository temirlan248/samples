import 'package:demo_kit/demo_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'build_counter.dart';

/// InheritedNotifier сам слушает [ValueNotifier] и уведомляет подписчиков.
/// Provider с ChangeNotifier построен на той же идее.
class CartScope extends InheritedNotifier<ValueNotifier<int>> {
  const CartScope({super.key, required super.notifier, required super.child});

  /// Подписка: для показа значения.
  static int countOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CartScope>()!.notifier!.value;

  /// Без подписки: для изменения из обработчика.
  static ValueNotifier<int> read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<CartScope>()!.notifier!;
}

class NotifierTab extends StatefulWidget {
  const NotifierTab({super.key});

  @override
  State<NotifierTab> createState() => _NotifierTabState();
}

class _NotifierTabState extends State<NotifierTab> {
  final _count = ValueNotifier(0);
  int _setStateValue = 0;

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DemoSection(
          title: 'InheritedNotifier',
          hint: 'setState нет. Строится только виджет, который читает число.',
          children: [
            CartScope(
              notifier: _count,
              child: Column(
                children: [
                  const BuildCounter(
                    label: 'Показывает число',
                    builder: _countText,
                  ),
                  const BuildCounter(
                    label: 'Сосед без подписки',
                    builder: _neighbour,
                  ),
                  Builder(
                    builder: (context) => FilledButton(
                      onPressed: () => CartScope.read(context).value++,
                      child: const Text('В корзину'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        DemoSection(
          title: 'То же через setState и параметры',
          hint: 'Значение идёт через родителя, поэтому строятся оба.',
          children: [
            // Не const: при каждом setState создаются новые виджеты.
            BuildCounter(
              label: 'Показывает параметр',
              builder: (_) => Text('В корзине: $_setStateValue'),
            ),
            BuildCounter(
              label: 'Сосед того же родителя',
              builder: (_) => const Text('Данные не нужны'),
            ),
            OutlinedButton(
              onPressed: () => setState(() => _setStateValue++),
              child: const Text('Через setState'),
            ),
          ],
        ),
      ],
    );
  }

  static Widget _countText(BuildContext context) =>
      Text('В корзине: ${CartScope.countOf(context)}');

  static Widget _neighbour(BuildContext context) =>
      const Text('Данные не нужны');
}
