import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'global_errors.dart';
import 'load_error.dart';
import 'posts_api.dart';

/// Что показать: нормальный ответ или одну из ошибок.
enum Scenario {
  success('Успех', 'Код 200 и правильный JSON'),
  empty('Пусто', 'Код 200 и пустой список: это не ошибка'),
  notFound('404', 'Сервер ответил, но такого адреса нет'),
  serverError('500', 'Сервер сломался, повтор может помочь'),
  timeout('Таймаут', 'Сервер думает 5 секунд, мы ждём одну'),
  badJson('Не JSON', 'Код 200, но внутри HTML-страница'),
  offline('Нет сети', 'Соединиться не удалось'),
  internet('Интернет', 'Запрос к jsonplaceholder.typicode.com');

  const Scenario(this.label, this.explanation);

  final String label;
  final String explanation;

  Future<List<Post>> load(PostsApi api) => switch (this) {
    success => api.fetchPosts(),
    empty => api.fetchPosts(userId: 999),
    notFound => api.fetchFrom(api.baseUri.replace(path: '/no-such-path')),
    serverError => api.fetchFrom(api.baseUri.replace(path: '/broken')),
    timeout => api.fetchFrom(
      api.baseUri.replace(path: '/slow'),
      timeout: const Duration(seconds: 1),
    ),
    badJson => api.fetchFrom(api.baseUri.replace(path: '/html')),
    // На этом порту никто не слушает: соединение отклоняется сразу.
    offline => api.fetchFrom(Uri.http('127.0.0.1:1')),
    internet => api.fetchFrom(
      PostsApi.publicUri.replace(path: '/users/1/posts'),
    ),
  };
}

sealed class _PostsState {
  const _PostsState();
}

class _Loading extends _PostsState {
  const _Loading();
}

class _Loaded extends _PostsState {
  const _Loaded(this.posts, this.elapsed);

  final List<Post> posts;
  final Duration elapsed;
}

class _Failed extends _PostsState {
  const _Failed(this.error, this.elapsed);

  final LoadError error;
  final Duration elapsed;
}

class PostsTab extends StatefulWidget {
  const PostsTab({super.key, required this.api});

  final PostsApi api;

  @override
  State<PostsTab> createState() => _PostsTabState();
}

class _PostsTabState extends State<PostsTab> {
  Scenario _scenario = Scenario.success;
  _PostsState _state = const _Loading();
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  void _select(Scenario scenario) {
    setState(() {
      _scenario = scenario;
      _state = const _Loading();
    });
    unawaited(_load());
  }

  Future<void> _load() async {
    final requestId = ++_requestId;
    final stopwatch = Stopwatch()..start();
    _PostsState state;
    try {
      final posts = await _scenario.load(widget.api);
      state = _Loaded(posts, stopwatch.elapsed);
    } on LoadError catch (error) {
      state = _Failed(error, stopwatch.elapsed);
    }
    // Ответ устарел, если экран закрыли или уже выбрали другой сценарий.
    if (!mounted || requestId != _requestId) return;
    setState(() => _state = state);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Wrap(
            spacing: 8,
            children: [
              for (final scenario in Scenario.values)
                ChoiceChip(
                  label: Text(scenario.label),
                  selected: scenario == _scenario,
                  onSelected: (_) => _select(scenario),
                ),
            ],
          ),
        ),
        Text(_scenario.explanation),
        const SizedBox(height: 8),
        Expanded(
          child: switch (_state) {
            _Loading() => const Center(child: CircularProgressIndicator()),
            _Loaded(:final posts, :final elapsed) => _Success(posts, elapsed),
            _Failed(:final error, :final elapsed) => _Failure(
              error: error,
              elapsed: elapsed,
              onRetry: () => _select(_scenario),
            ),
          },
        ),
        const _GlobalErrorBar(),
      ],
    );
  }
}

class _Success extends StatelessWidget {
  const _Success(this.posts, this.elapsed);

  final List<Post> posts;
  final Duration elapsed;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ListTile(
          leading: const Icon(Icons.check_circle, color: Color(0xFF2E7D32)),
          title: Text(posts.isEmpty ? 'Постов нет' : 'Успех: ${posts.length}'),
          subtitle: Text('Ответ за ${elapsed.inMilliseconds} мс'),
        ),
        for (final post in posts)
          ListTile(leading: Text('${post.id}'), title: Text(post.title)),
      ],
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({
    required this.error,
    required this.elapsed,
    required this.onRetry,
  });

  final LoadError error;
  final Duration elapsed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Icon(Icons.error, size: 48, color: colors.error),
          Text(error.message, style: Theme.of(context).textTheme.titleMedium),
          Text('${error.name} через ${elapsed.inMilliseconds} мс'),
          FilledButton(onPressed: onRetry, child: const Text('Повторить')),
        ],
      ),
    );
  }
}

/// Ошибка, которую намеренно никто не ловит.
class _GlobalErrorBar extends StatelessWidget {
  const _GlobalErrorBar();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: ValueListenableBuilder(
        valueListenable: lastGlobalError,
        builder: (context, error, child) => ListTile(
          title: const Text('Глобальный обработчик'),
          subtitle: Text(error ?? 'Ошибок не было'),
          trailing: child,
        ),
        child: OutlinedButton(
          onPressed: () =>
              unawaited(Future<void>.error(StateError('Future без catch'))),
          child: const Text('Бросить'),
        ),
      ),
    );
  }
}
