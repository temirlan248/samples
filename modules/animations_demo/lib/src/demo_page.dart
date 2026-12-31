import 'package:material_ui/material_ui.dart';

/// Общий каркас: пояснение сверху, анимация в центре, кнопки снизу.
class DemoPage extends StatelessWidget {
  const DemoPage({
    super.key,
    required this.title,
    required this.explanation,
    required this.child,
    this.actions = const [],
  });

  final String title;
  final String explanation;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(explanation),
              Expanded(child: Center(child: child)),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: actions,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
