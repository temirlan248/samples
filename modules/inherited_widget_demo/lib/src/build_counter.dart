import 'package:material_ui/material_ui.dart';

/// Показывает, сколько раз построился [builder].
class BuildCounter extends StatefulWidget {
  const BuildCounter({super.key, required this.label, required this.builder});

  final String label;
  final WidgetBuilder builder;

  @override
  State<BuildCounter> createState() => _BuildCounterState();
}

class _BuildCounterState extends State<BuildCounter> {
  int _builds = 0;

  @override
  Widget build(BuildContext context) {
    // Менять поле в build допустимо только здесь: это счётчик для демо.
    _builds++;
    return Card(
      child: ListTile(
        title: Text(widget.label),
        // Контекст этого State: подписка builder относится к нему.
        subtitle: widget.builder(context),
        trailing: Text('build: $_builds'),
      ),
    );
  }
}
