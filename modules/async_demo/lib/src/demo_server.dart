import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// HTTP-сервер внутри приложения.
///
/// Запросы к нему настоящие: сокет, код ответа, тело, таймаут. Но результат
/// не зависит от интернета, прокси и чужого API, поэтому демо повторяемо.
class DemoServer {
  DemoServer._(this._server);

  final HttpServer _server;

  /// Порт 0: свободный порт выберет система.
  static Future<DemoServer> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) => unawaited(_respond(request)));
    return DemoServer._(server);
  }

  Uri get uri => Uri.http('127.0.0.1:${_server.port}');

  Future<void> close() => _server.close(force: true);

  static Future<void> _respond(HttpRequest request) async {
    final response = request.response;
    try {
      // Обычная задержка сети, чтобы было видно загрузку.
      await Future<void>.delayed(const Duration(milliseconds: 500));
      switch (request.uri.path) {
        case '/posts':
          final userId = request.uri.queryParameters['userId'] ?? '1';
          response.headers.contentType = ContentType.json;
          response.write(jsonEncode(_posts(userId)));
        case '/slow':
          await Future<void>.delayed(const Duration(seconds: 5));
          response.write('[]');
        case '/html':
          response.headers.contentType = ContentType.html;
          response.write('<html>Технические работы</html>');
        case '/broken':
          response.statusCode = HttpStatus.internalServerError;
        default:
          response.statusCode = HttpStatus.notFound;
      }
      await response.close();
    } on IOException {
      // Клиент закрыл соединение, не дождавшись ответа.
    }
  }

  static List<Map<String, Object>> _posts(String userId) => [
    if (userId != '999')
      for (var i = 1; i <= 5; i++)
        {'id': i, 'title': 'Пост $i пользователя $userId'},
  ];
}
