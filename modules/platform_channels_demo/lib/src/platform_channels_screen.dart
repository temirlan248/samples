import 'dart:async';
import 'dart:typed_data';

import 'package:demo_kit/demo_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'native_channels.dart';

/// Три канала на одном экране.
class PlatformChannelsScreen extends StatelessWidget {
  const PlatformChannelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Platform channels')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _MethodSection(),
          _ThreadSection(),
          _EventSection(),
          _MessageSection(),
        ],
      ),
    );
  }
}

class _MethodSection extends StatefulWidget {
  const _MethodSection();

  @override
  State<_MethodSection> createState() => _MethodSectionState();
}

class _MethodSectionState extends State<_MethodSection> {
  static const _api = DeviceApi();

  String _result = 'Нажмите кнопку';

  Future<void> _run(Future<String> Function() action) async {
    setState(() => _result = 'Ждём ответ…');
    String result;
    try {
      result = await action();
    } catch (error) {
      result = describeChannelError(error);
    }
    // Экран могли закрыть, пока ждали ответ.
    if (!mounted) return;
    setState(() => _result = result);
  }

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'MethodChannel',
      hint: 'Один вызов, один ответ или ошибка.',
      children: [
        Text(_result, key: const Key('methodResult')),
        Wrap(
          spacing: 8,
          children: [
            FilledButton(
              onPressed: () =>
                  _run(() async => 'Заряд: ${await _api.batteryLevel()}%'),
              child: const Text('Батарея'),
            ),
            OutlinedButton(
              onPressed: () => _run(() async {
                final info = await _api.deviceInfo();
                return '${info.manufacturer} ${info.model}, '
                    'Android API ${info.sdk}';
              }),
              child: const Text('Устройство'),
            ),
            OutlinedButton(
              onPressed: () => _run(() async {
                final types = await _api.describeTypes({
                  'int 5': 5,
                  'int 5000000000': 5000000000,
                  'double 1.5': 1.5,
                  'Uint8List': Uint8List(3),
                  'List': [1, 2],
                  'null': null,
                });
                return [
                  for (final MapEntry(:key, :value) in types.entries)
                    '$key → $value',
                ].join('\n');
              }),
              child: const Text('Типы'),
            ),
            OutlinedButton(
              onPressed: () => _run(() async {
                await _api.failOnPurpose();
                return 'Без ошибки';
              }),
              child: const Text('Ошибка'),
            ),
            OutlinedButton(
              onPressed: () => _run(() async {
                await _api.callUnknownMethod();
                return 'Без ошибки';
              }),
              child: const Text('Нет метода'),
            ),
          ],
        ),
      ],
    );
  }
}

/// Тяжёлый расчёт в Kotlin: главный поток против фоновых.
class _ThreadSection extends StatefulWidget {
  const _ThreadSection();

  @override
  State<_ThreadSection> createState() => _ThreadSectionState();
}

class _ThreadSectionState extends State<_ThreadSection>
    with SingleTickerProviderStateMixin {
  static const _api = DeviceApi();
  static const _limit = 10000000;

  late final FrameProbe _probe;
  final _results = <NativeThread, (FrameReport, String)>{};
  bool _running = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _probe = FrameProbe(this);
  }

  @override
  void dispose() {
    _probe.dispose();
    super.dispose();
  }

  Future<void> _run(NativeThread thread) async {
    setState(() {
      _running = true;
      _error = null;
    });
    String? error;
    try {
      var threadName = '';
      final report = await _probe.measure(() async {
        threadName = (await _api.countPrimes(_limit, thread)).thread;
      });
      _results[thread] = (report, threadName);
    } catch (e) {
      error = describeChannelError(e);
    }
    if (!mounted) return;
    setState(() {
      _running = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Тяжёлый расчёт в Kotlin',
      hint: 'await в Dart не помогает, если Kotlin занял главный поток.',
      children: [
        const PulseIndicator(),
        Wrap(
          spacing: 8,
          children: [
            for (final thread in NativeThread.values)
              OutlinedButton(
                onPressed: _running ? null : () => _run(thread),
                child: Text(thread.label),
              ),
          ],
        ),
        if (_error case final error?) Text(error),
        for (final MapEntry(key: thread, value: (report, name))
            in _results.entries)
          FrameReportTile(name: '${thread.label}: $name', report: report),
      ],
    );
  }
}

class _EventSection extends StatefulWidget {
  const _EventSection();

  @override
  State<_EventSection> createState() => _EventSectionState();
}

class _EventSectionState extends State<_EventSection> {
  static const _api = AccelerometerApi();

  StreamSubscription<Acceleration>? _subscription;
  String _text = 'Датчик выключен';

  void _start({bool sensorMissing = false}) {
    setState(() => _text = 'Ждём данные…');
    _subscription = _api
        .watch(sensorMissing: sensorMissing)
        .listen(
          (a) => setState(
            () => _text =
                'x ${a.x.toStringAsFixed(1)}  '
                'y ${a.y.toStringAsFixed(1)}  '
                'z ${a.z.toStringAsFixed(1)}',
          ),
          onError: (Object error) {
            _subscription = null;
            setState(() => _text = describeChannelError(error));
          },
          // После ошибки подписка снимается сама.
          cancelOnError: true,
        );
  }

  void _stop() {
    unawaited(_subscription?.cancel());
    setState(() {
      _subscription = null;
      _text = 'Датчик выключен';
    });
  }

  @override
  void dispose() {
    // Без cancel Kotlin не получит onCancel, и датчик продолжит работать.
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = _subscription != null;
    return DemoSection(
      title: 'EventChannel',
      hint: 'Поток событий. Датчик включён, только пока есть подписка.',
      children: [
        Text(_text, key: const Key('eventResult')),
        Wrap(
          spacing: 8,
          children: [
            FilledButton(
              onPressed: active ? _stop : _start,
              child: Text(active ? 'Остановить' : 'Акселерометр'),
            ),
            OutlinedButton(
              onPressed: active ? null : () => _start(sensorMissing: true),
              child: const Text('Датчика нет'),
            ),
          ],
        ),
      ],
    );
  }
}

class _MessageSection extends StatefulWidget {
  const _MessageSection();

  @override
  State<_MessageSection> createState() => _MessageSectionState();
}

class _MessageSectionState extends State<_MessageSection> {
  static const _api = ChatApi();

  final _log = <String>[];
  int _sent = 0;

  @override
  void initState() {
    super.initState();
    _api.listen((message) {
      setState(() => _log.add('Kotlin → Dart: $message'));
      return 'Dart получил «$message»';
    });
  }

  @override
  void dispose() {
    _api.stopListening();
    super.dispose();
  }

  Future<void> _send() async {
    final message = 'Привет №${++_sent}';
    setState(() => _log.add('Dart → Kotlin: $message'));
    String line;
    try {
      // null приходит, если на другой стороне нет обработчика:
      // BasicMessageChannel не бросает MissingPluginException.
      final reply = await _api.send(message);
      line = reply == null ? 'Ответа нет' : 'Ответ: $reply';
    } catch (error) {
      line = describeChannelError(error);
    }
    if (!mounted) return;
    setState(() => _log.add(line));
  }

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'BasicMessageChannel',
      hint: 'Начать разговор может любая сторона.',
      children: [
        FilledButton(onPressed: _send, child: const Text('Отправить')),
        for (final line in _log) Text(line),
      ],
    );
  }
}
