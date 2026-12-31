import 'package:material_ui/material_ui.dart';

import '../checkout_button.dart';
import '../demo_page.dart';
import '../flip_card.dart';

class FlipDemo extends StatelessWidget {
  const FlipDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return const DemoPage(
      title: 'Переворот карточки',
      explanation:
          'Потяните карточку в сторону. Жест меняет controller.value, '
          'а после отпускания контроллер доводит до ближайшей стороны.',
      child: FlipCard(
        key: Key('card'),
        front: _Side(text: 'Лицевая сторона', color: Color(0xFFC8E6C9)),
        back: _Side(text: 'Обратная сторона', color: Color(0xFFBBDEFB)),
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class ButtonDemo extends StatefulWidget {
  const ButtonDemo({super.key});

  @override
  State<ButtonDemo> createState() => _ButtonDemoState();
}

class _ButtonDemoState extends State<ButtonDemo> {
  int _attempt = 0;
  String _status = 'Первая попытка закончится ошибкой';

  Future<void> _send() async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (++_attempt == 1) throw Exception('нет сети');
  }

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: 'Кнопка с состояниями',
      explanation:
          'Один контроллер сжимает кнопку, второй рисует галочку. При ошибке '
          'первый идёт назад, и кнопка снова доступна.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 24,
        children: [
          Text(_status),
          CheckoutButton(
            onPressed: _send,
            onSuccess: () => setState(() => _status = 'Заявка отправлена'),
          ),
        ],
      ),
    );
  }
}
