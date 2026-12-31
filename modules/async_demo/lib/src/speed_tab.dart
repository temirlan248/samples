import 'package:material_ui/material_ui.dart';

import 'load_error.dart';
import 'posts_api.dart';

/// Одни и те же пять запросов: по очереди и сразу все.
class SpeedTab extends StatefulWidget {
  const SpeedTab({super.key, required this.api});

  final PostsApi api;

  @override
  State<SpeedTab> createState() => _SpeedTabState();
}

class _SpeedTabState extends State<SpeedTab> {
  static const _userIds = [1, 2, 3, 4, 5];

  bool _running = false;
  String _result = 'Пять запросов по 500 мс каждый';

  Future<void> _measure() async {
    setState(() => _running = true);
    String result;
    try {
      // Прогрев: иначе первый замер включит установку соединения.
      await widget.api.fetchPosts();
      final sequential = await _time(
        () => widget.api.loadSequentially(_userIds),
      );
      final parallel = await _time(() => widget.api.loadInParallel(_userIds));
      final ratio = (sequential / parallel).toStringAsFixed(1);
      result =
          'По очереди: $sequential мс\n'
          'Future.wait: $parallel мс\n'
          'Быстрее в $ratio раза';
    } on LoadError catch (error) {
      result = error.message;
    }
    if (!mounted) return;
    setState(() {
      _running = false;
      _result = result;
    });
  }

  Future<int> _time(Future<void> Function() action) async {
    final stopwatch = Stopwatch()..start();
    await action();
    return stopwatch.elapsedMilliseconds;
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          if (_running)
            const CircularProgressIndicator()
          else
            Text(_result, style: Theme.of(context).textTheme.titleMedium),
          FilledButton(
            onPressed: _running ? null : _measure,
            child: const Text('Сравнить'),
          ),
        ],
      ),
    );
  }
}
