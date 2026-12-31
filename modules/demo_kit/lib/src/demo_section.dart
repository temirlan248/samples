import 'package:material_ui/material_ui.dart';

/// Карточка с заголовком, пояснением и содержимым.
class DemoSection extends StatelessWidget {
  const DemoSection({
    super.key,
    required this.title,
    this.hint,
    required this.children,
  });

  final String title;

  /// Коротко: на что смотреть.
  final String? hint;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            if (hint case final hint?)
              Text(
                hint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ...children,
          ],
        ),
      ),
    );
  }
}
