/// Все ошибки загрузки, которые различает экран.
sealed class LoadError implements Exception {
  const LoadError();

  /// Имя для экрана. Не runtimeType: в релизе с обфускацией оно изменится.
  String get name => switch (this) {
    NoConnection() => 'NoConnection',
    RequestTimeout() => 'RequestTimeout',
    HttpFailure() => 'HttpFailure',
    BadResponse() => 'BadResponse',
  };

  String get message => switch (this) {
    NoConnection() => 'Нет соединения с сервером',
    RequestTimeout() => 'Сервер не ответил вовремя',
    HttpFailure(:final statusCode) when statusCode >= 500 =>
      'Сервер временно недоступен ($statusCode)',
    HttpFailure(:final statusCode) => 'Запрос отклонён ($statusCode)',
    BadResponse() => 'Сервер прислал неожиданный ответ',
  };
}

class NoConnection extends LoadError {
  const NoConnection();
}

class RequestTimeout extends LoadError {
  const RequestTimeout();
}

class HttpFailure extends LoadError {
  const HttpFailure(this.statusCode);

  final int statusCode;
}

class BadResponse extends LoadError {
  const BadResponse();
}
