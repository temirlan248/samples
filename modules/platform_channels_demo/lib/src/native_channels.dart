import 'package:flutter/services.dart';

/// MethodChannel: один вызов, один ответ.
class DeviceApi {
  const DeviceApi();

  static const channel = MethodChannel('samples/device');

  /// Отдельный канал, потому что очередь задаётся на весь канал.
  /// На Android его обработчик работает в фоновой очереди.
  static const heavyChannel = MethodChannel('samples/heavy');

  /// Уровень заряда в процентах.
  Future<int> batteryLevel() async {
    final level = await channel.invokeMethod<int>('batteryLevel');
    if (level == null) {
      throw PlatformException(code: 'NO_DATA', message: 'Пустой ответ');
    }
    return level;
  }

  /// Нативная сторона отвечает `result.error` с кодом DEMO_ERROR.
  Future<void> failOnPurpose() => channel.invokeMethod<void>('fail');

  /// Такого метода в Kotlin нет: `result.notImplemented()`.
  Future<void> callUnknownMethod() => channel.invokeMethod<void>('unknown');

  Future<DeviceInfo> deviceInfo() async =>
      DeviceInfo.fromMap(await channel.invokeMapMethod('deviceInfo'));

  /// Имя значения → класс, который получил Kotlin.
  Future<Map<String, String>> describeTypes(Map<String, Object?> values) async {
    final types = await channel.invokeMapMethod<String, String>(
      'describeTypes',
      values,
    );
    return types ?? const {};
  }

  /// Один и тот же расчёт в Kotlin, но на разных потоках.
  Future<PrimesResult> countPrimes(int limit, NativeThread thread) async {
    final (channel, method) = switch (thread) {
      NativeThread.main => (DeviceApi.channel, 'countPrimesOnMain'),
      NativeThread.executor => (DeviceApi.channel, 'countPrimesOnExecutor'),
      NativeThread.taskQueue => (DeviceApi.heavyChannel, 'countPrimes'),
    };
    return PrimesResult.fromMap(
      await channel.invokeMapMethod(method, {'limit': limit}),
    );
  }
}

/// Где Kotlin выполняет расчёт.
enum NativeThread {
  main('Главный поток'),
  executor('Executor'),
  taskQueue('Фоновая очередь');

  const NativeThread(this.label);

  final String label;
}

/// Из канала приходит Map без типов: проверяем её один раз, на границе.
class DeviceInfo {
  const DeviceInfo({
    required this.manufacturer,
    required this.model,
    required this.sdk,
  });

  factory DeviceInfo.fromMap(Map<String, Object?>? map) => switch (map) {
    {
      'manufacturer': final String manufacturer,
      'model': final String model,
      'sdk': final int sdk,
    } =>
      DeviceInfo(manufacturer: manufacturer, model: model, sdk: sdk),
    _ => throw FormatException('Неожиданный ответ: $map'),
  };

  final String manufacturer;
  final String model;
  final int sdk;
}

class PrimesResult {
  const PrimesResult({required this.count, required this.thread});

  factory PrimesResult.fromMap(Map<String, Object?>? map) => switch (map) {
    {'count': final int count, 'thread': final String thread} => PrimesResult(
      count: count,
      thread: thread,
    ),
    _ => throw FormatException('Неожиданный ответ: $map'),
  };

  final int count;

  /// Имя потока в Kotlin.
  final String thread;
}

/// Одно показание акселерометра, м/с².
class Acceleration {
  const Acceleration(this.x, this.y, this.z);

  factory Acceleration.fromEvent(Object? event) => switch (event) {
    [final double x, final double y, final double z] => Acceleration(x, y, z),
    _ => throw FormatException('Неожиданное событие: $event'),
  };

  final double x;
  final double y;
  final double z;
}

/// EventChannel: поток событий с нативной стороны.
class AccelerometerApi {
  const AccelerometerApi();

  static const channel = EventChannel('samples/accelerometer');

  /// Датчик включается при первом `listen` и выключается при `cancel`.
  /// [sensorMissing] просит Kotlin ответить так, будто датчика нет.
  Stream<Acceleration> watch({bool sensorMissing = false}) => channel
      .receiveBroadcastStream({'sensorMissing': sensorMissing})
      .map(Acceleration.fromEvent);
}

/// BasicMessageChannel: обе стороны могут начать разговор и ответить.
class ChatApi {
  const ChatApi();

  static const channel = BasicMessageChannel<String?>(
    'samples/chat',
    StringCodec(),
  );

  /// Возвращает ответ Kotlin.
  Future<String?> send(String message) => channel.send(message);

  /// [onMessage] получает сообщение от Kotlin и возвращает ему ответ.
  void listen(String Function(String message) onMessage) {
    channel.setMessageHandler((message) async => onMessage(message ?? ''));
  }

  void stopListening() => channel.setMessageHandler(null);
}

/// Текст ошибки канала для экрана.
String describeChannelError(Object error) => switch (error) {
  PlatformException(:final code, :final message) =>
    'PlatformException $code: $message',
  MissingPluginException() =>
    'MissingPluginException: нет такого метода или обработчика',
  _ => 'Ошибка: $error',
};
