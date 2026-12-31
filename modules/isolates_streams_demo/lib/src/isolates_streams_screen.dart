import 'dart:async';

import 'package:demo_kit/demo_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'price_streams.dart';
import 'prime_worker.dart';
import 'primes.dart';

class IsolatesStreamsScreen extends StatelessWidget {
  const IsolatesStreamsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Изоляты и стримы')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _CompareSection(),
          _WorkerSection(),
          _BroadcastSection(),
          _SingleSection(),
        ],
      ),
    );
  }
}

/// Одна и та же работа четырьмя способами, с замером пауз между кадрами.
class _CompareSection extends StatefulWidget {
  const _CompareSection();

  @override
  State<_CompareSection> createState() => _CompareSectionState();
}

class _CompareSectionState extends State<_CompareSection>
    with SingleTickerProviderStateMixin {
  static const _limit = 15000000;

  late final FrameProbe _probe;
  final _reports = <PrimeStrategy, FrameReport>{};
  bool _running = false;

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

  Future<void> _run(PrimeStrategy strategy) async {
    setState(() => _running = true);
    final report = await _probe.measure(() => strategy.count(_limit));
    if (!mounted) return;
    setState(() {
      _running = false;
      _reports[strategy] = report;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Кто выполняет расчёт',
      hint: 'Следите за индикатором: на главном изоляте он замрёт.',
      children: [
        const PulseIndicator(),
        Wrap(
          spacing: 8,
          children: [
            for (final strategy in PrimeStrategy.values)
              OutlinedButton(
                onPressed: _running ? null : () => _run(strategy),
                child: Text(strategy.label),
              ),
          ],
        ),
        for (final MapEntry(key: strategy, value: report) in _reports.entries)
          FrameReportTile(name: 'Итог: ${strategy.label}', report: report),
      ],
    );
  }
}

class _WorkerSection extends StatefulWidget {
  const _WorkerSection();

  @override
  State<_WorkerSection> createState() => _WorkerSectionState();
}

class _WorkerSectionState extends State<_WorkerSection> {
  StreamSubscription<WorkerEvent>? _subscription;
  double _progress = 0;
  String _status = 'Не запущен';

  void _start(int limit) {
    setState(() {
      _progress = 0;
      _status = 'Считаем…';
    });
    _subscription = PrimeWorker(limit).events.listen(
      (event) => setState(() {
        switch (event) {
          case WorkerProgress(:final fraction):
            _progress = fraction;
          case WorkerDone(:final primes):
            _status = 'Простых чисел: $primes';
        }
      }),
      onError: (Object error) => setState(() => _status = 'Ошибка: $error'),
      onDone: () => setState(() => _subscription = null),
    );
  }

  void _cancel() {
    unawaited(_subscription?.cancel());
    setState(() {
      _subscription = null;
      _status = 'Отменено';
    });
  }

  @override
  void dispose() {
    // Без отмены изолят досчитает до конца уже без экрана.
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final running = _subscription != null;
    return DemoSection(
      title: 'Isolate.spawn и порты',
      hint: 'Долгая работа с прогрессом и отменой.',
      children: [
        LinearProgressIndicator(value: _progress),
        Text(_status),
        Wrap(
          spacing: 8,
          children: [
            FilledButton(
              onPressed: running ? _cancel : () => _start(15000000),
              child: Text(running ? 'Отменить' : 'Посчитать'),
            ),
            OutlinedButton(
              onPressed: running ? null : () => _start(-1),
              child: const Text('Ошибка в изоляте'),
            ),
          ],
        ),
      ],
    );
  }
}

class _BroadcastSection extends StatefulWidget {
  const _BroadcastSection();

  @override
  State<_BroadcastSection> createState() => _BroadcastSectionState();
}

class _BroadcastSectionState extends State<_BroadcastSection> {
  final _feed = PriceFeed();
  bool _first = false;
  bool _second = false;

  @override
  void dispose() {
    unawaited(_feed.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Broadcast: два слушателя',
      hint: 'Оба получают одну и ту же цену. Без слушателей таймер стоит.',
      children: [
        SwitchListTile(
          title: _first ? _Price(_feed) : const Text('Слушатель 1'),
          value: _first,
          onChanged: (value) => setState(() => _first = value),
        ),
        SwitchListTile(
          title: _second ? _Price(_feed) : const Text('Слушатель 2'),
          value: _second,
          onChanged: (value) => setState(() => _second = value),
        ),
      ],
    );
  }
}

/// StreamBuilder сам подписывается и сам отменяет подписку.
class _Price extends StatelessWidget {
  const _Price(this.feed);

  final PriceFeed feed;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: feed.prices,
      builder: (context, snapshot) =>
          Text(snapshot.hasData ? 'Цена: ${snapshot.data}' : 'Ждём цену…'),
    );
  }
}

class _SingleSection extends StatefulWidget {
  const _SingleSection();

  @override
  State<_SingleSection> createState() => _SingleSectionState();
}

class _SingleSectionState extends State<_SingleSection> {
  StreamSubscription<int>? _subscription;
  String _status = 'Отсчёт не запущен';
  String _error = '';

  void _start() {
    unawaited(_subscription?.cancel());
    final stream = countdown(5);
    _subscription = stream.listen(
      (value) => setState(() => _status = 'Осталось: $value'),
      onDone: () => setState(() => _status = 'Стрим закрыт'),
    );
    String message;
    try {
      stream.listen(null);
      message = '';
    } on StateError catch (error) {
      message = 'Второй listen: ${error.message}';
    }
    setState(() => _error = message);
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Single-subscription',
      hint: 'Слушатель один, второй listen бросает StateError.',
      children: [
        Text(_status),
        if (_error.isNotEmpty) Text(_error),
        FilledButton(onPressed: _start, child: const Text('Запустить')),
      ],
    );
  }
}
