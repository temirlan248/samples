import 'package:flutter/widgets.dart';

/// Настройки, доступные всему поддереву.
class AppConfig extends InheritedWidget {
  const AppConfig({
    super.key,
    required this.currency,
    required this.hideBalance,
    required super.child,
  });

  final String currency;
  final bool hideBalance;

  /// Находит ближайший [AppConfig] и подписывает на него [context].
  static AppConfig? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppConfig>();

  static AppConfig of(BuildContext context) {
    final config = maybeOf(context);
    assert(config != null, 'AppConfig не найден выше по дереву');
    return config!;
  }

  /// Только чтение: без подписки виджет об изменениях не узнает.
  static AppConfig read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppConfig>()!;

  /// Решает, уведомлять ли подписчиков вообще, а не кого именно.
  @override
  bool updateShouldNotify(AppConfig oldWidget) =>
      currency != oldWidget.currency || hideBalance != oldWidget.hideBalance;
}
