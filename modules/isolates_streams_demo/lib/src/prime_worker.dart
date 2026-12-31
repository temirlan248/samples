import 'dart:async';
import 'dart:isolate';

import 'primes.dart';

/// Сообщения от рабочего изолята.
sealed class WorkerEvent {
  const WorkerEvent();
}

class WorkerProgress extends WorkerEvent {
  const WorkerProgress(this.fraction);

  final double fraction;
}

class WorkerDone extends WorkerEvent {
  const WorkerDone(this.primes);

  final int primes;
}

/// Команда рабочему изоляту.
class _Cancel {
  const _Cancel();
}

typedef _Args = ({SendPort events, int limit});

/// Считает простые числа в отдельном изоляте.
///
/// Обмен:
/// 1. главный изолят передаёт свой [SendPort] в `Isolate.spawn`;
/// 2. рабочий первым сообщением присылает свой [SendPort] (рукопожатие);
/// 3. рабочий шлёт прогресс и результат, главный может прислать отмену.
///
/// Изолят стартует при подписке на [events], останавливается при её отмене.
class PrimeWorker {
  PrimeWorker(this.limit) {
    _controller = StreamController(onListen: _start, onCancel: _stop);
  }

  final int limit;

  late final StreamController<WorkerEvent> _controller;
  final _exited = Completer<void>();
  ReceivePort? _port;
  SendPort? _commands;
  Isolate? _isolate;
  bool _cancelled = false;

  Stream<WorkerEvent> get events => _controller.stream;

  /// Завершается, когда изолят остановлен и порт закрыт.
  Future<void> get exited => _exited.future;

  Future<void> _start() async {
    final port = _port = ReceivePort();
    port.listen(_onMessage);
    try {
      _isolate = await Isolate.spawn(
        _work,
        (events: port.sendPort, limit: limit),
        // Необработанная ошибка придёт списком [ошибка, стек].
        onError: port.sendPort,
        // Завершение изолята придёт как null.
        onExit: port.sendPort,
      );
    } catch (error, stack) {
      _addError(error, stack);
      _finish();
    }
  }

  void _onMessage(Object? message) {
    switch (message) {
      case final SendPort commands:
        _commands = commands;
        // Отменить могли раньше, чем закончилось рукопожатие.
        if (_cancelled) commands.send(const _Cancel());
      case final WorkerEvent event:
        if (!_cancelled) _controller.add(event);
      case [final Object error, final Object? stack]:
        _addError(error, StackTrace.fromString('${stack ?? ''}'));
      case null:
        _finish();
    }
  }

  void _addError(Object error, StackTrace stack) {
    if (!_cancelled) _controller.addError(error, stack);
  }

  Future<void> _stop() async {
    // onCancel вызывается и после обычного завершения стрима.
    if (_exited.isCompleted) return;
    _cancelled = true;
    _commands?.send(const _Cancel());
    // Если изолят не отвечает на команду, останавливаем принудительно.
    await exited.timeout(
      const Duration(seconds: 1),
      onTimeout: () => _isolate?.kill(priority: Isolate.immediate),
    );
  }

  void _finish() {
    if (_exited.isCompleted) return;
    // Открытый ReceivePort не даёт изоляту завершиться.
    _port?.close();
    _exited.complete();
    unawaited(_controller.close());
  }

  /// Точка входа рабочего изолята: static, чтобы не захватить `this`.
  static Future<void> _work(_Args args) async {
    final commands = ReceivePort();
    var cancelled = false;
    commands.listen((message) {
      if (message is _Cancel) cancelled = true;
    });
    args.events.send(commands.sendPort);

    if (args.limit < 0) throw ArgumentError.value(args.limit, 'limit');

    var primes = 0;
    final sinceYield = Stopwatch()..start();
    for (var number = 2; number <= args.limit && !cancelled; number++) {
      if (isPrime(number)) primes++;
      if (number % 1000 == 0 && sinceYield.elapsedMilliseconds >= 30) {
        args.events.send(WorkerProgress(number / args.limit));
        // Отдаём управление event loop, иначе команда отмены не обработается.
        await Future<void>.delayed(Duration.zero);
        sinceYield.reset();
      }
    }

    if (!cancelled) {
      args.events.send(const WorkerProgress(1));
      args.events.send(WorkerDone(primes));
    }
    commands.close();
  }
}
