import 'dart:async';
import 'dart:convert';
import 'dart:io' show IOException;

import 'package:http/http.dart' as http;

import 'load_error.dart';

class Post {
  const Post({required this.id, required this.title});

  final int id;
  final String title;

  static Post fromJson(Object? json) => switch (json) {
    {'id': final int id, 'title': final String title} => Post(
      id: id,
      title: title,
    ),
    _ => throw FormatException('Неожиданный пост: $json'),
  };
}

class PostsApi {
  PostsApi(
    this._client, {
    required this.baseUri,
    this.timeout = const Duration(seconds: 10),
  });

  /// Публичный тестовый API с тем же форматом ответа.
  static final publicUri = Uri.https('jsonplaceholder.typicode.com');

  final http.Client _client;
  final Uri baseUri;
  final Duration timeout;

  Future<List<Post>> fetchPosts({int userId = 1}) => fetchFrom(
    baseUri.replace(path: '/posts', queryParameters: {'userId': '$userId'}),
  );

  /// Любой адрес: так экран показывает разные ошибки.
  /// Всё, что может пойти не так, превращается в [LoadError].
  Future<List<Post>> fetchFrom(Uri uri, {Duration? timeout}) async {
    try {
      // timeout прекращает ожидание, но сам запрос не отменяет.
      final response = await _client.get(uri).timeout(timeout ?? this.timeout);
      if (response.statusCode != 200) throw HttpFailure(response.statusCode);

      final json = jsonDecode(response.body);
      if (json is! List) throw const FormatException('Ожидали список');
      return json.map(Post.fromJson).toList();
    } on TimeoutException {
      throw const RequestTimeout();
    } on http.ClientException {
      throw const NoConnection();
    } on IOException {
      // Например, ошибка TLS: http не оборачивает её в ClientException.
      throw const NoConnection();
    } on FormatException {
      throw const BadResponse();
    }
  }

  /// Следующий запрос стартует после ответа на предыдущий.
  Future<int> loadSequentially(List<int> userIds) async {
    var count = 0;
    for (final userId in userIds) {
      count += (await fetchPosts(userId: userId)).length;
    }
    return count;
  }

  /// Все запросы стартуют сразу. Если один упал, `Future.wait` вернёт ошибку,
  /// но остальные запросы не отменятся.
  Future<int> loadInParallel(List<int> userIds) async {
    final results = await Future.wait([
      for (final userId in userIds) fetchPosts(userId: userId),
    ]);
    return results.fold<int>(0, (sum, posts) => sum + posts.length);
  }
}
