import 'dart:async';

/// Строки → цены. Плохая строка даёт ошибку, но стрим продолжается.
Stream<double> parsePrices(Stream<String> lines) => lines.map(double.parse);

/// Обратный отсчёт. Single-subscription: второй `listen` бросит StateError.
/// `async*` ленивый: до подписки не выполнится ни строки.
Stream<int> countdown(
  int from, {
  Duration step = const Duration(seconds: 1),
}) async* {
  for (var i = from; i > 0; i--) {
    yield i;
    await Future<void>.delayed(step);
  }
}

/// Общий источник цены. Broadcast: слушателей может быть много,
/// события без слушателей теряются.
class PriceFeed {
  PriceFeed({this.interval = const Duration(seconds: 1)}) {
    // Для broadcast onListen вызывается при первом слушателе,
    // onCancel после ухода последнего.
    _controller = StreamController.broadcast(onListen: _start, onCancel: _stop);
  }

  final Duration interval;

  late final StreamController<int> _controller;
  Timer? _timer;
  int _price = 100;

  Stream<int> get prices => _controller.stream;

  bool get isRunning => _timer != null;

  void _start() {
    _timer = Timer.periodic(interval, (_) => _controller.add(++_price));
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// close у того, кто создал контроллер; cancel у того, кто слушает.
  Future<void> dispose() {
    _stop();
    return _controller.close();
  }
}
