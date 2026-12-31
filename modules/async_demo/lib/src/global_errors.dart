import 'package:flutter/foundation.dart';

/// Последняя ошибка, которую никто не поймал. В приложении вместо этого
/// ошибка уходит в Crashlytics или Sentry.
final lastGlobalError = ValueNotifier<String?>(null);

/// Вызывать в `main` после `WidgetsFlutterBinding.ensureInitialized()`.
void installGlobalErrorHandlers() {
  // Ошибки фреймворка: build, layout, paint.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    _report(details.exception);
  };

  // Всё остальное в главном изоляте, в том числе ошибка Future без catch.
  // true означает «обработано». Ошибки других изолятов сюда не попадают.
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Необработанная ошибка: $error\n$stack');
    _report(error);
    return true;
  };
}

void _report(Object error) {
  // Ошибка может прийти во время build, когда уведомлять виджеты нельзя.
  Future.microtask(() => lastGlobalError.value = '$error');
}
