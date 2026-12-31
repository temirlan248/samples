import 'dart:io';

class ReadProgress {
  const ReadProgress({required this.readBytes, required this.totalBytes});

  final int readBytes;
  final int totalBytes;

  double get fraction => totalBytes == 0 ? 1 : readBytes / totalBytes;
}

/// Читает файл частями: в памяти только текущий кусок, а не весь файл.
/// Если подписку отменить, чтение остановится.
Stream<ReadProgress> readWithProgress(File file) async* {
  final total = await file.length();
  var read = 0;
  yield ReadProgress(readBytes: 0, totalBytes: total);
  await for (final chunk in file.openRead()) {
    read += chunk.length;
    yield ReadProgress(readBytes: read, totalBytes: total);
  }
}

/// Создаёт файл нужного размера, тоже частями.
Future<File> createSampleFile(File file, {required int megabytes}) async {
  final sink = file.openWrite();
  final chunk = List<int>.filled(1024 * 1024, 65);
  try {
    for (var i = 0; i < megabytes; i++) {
      sink.add(chunk);
      // Ждём записи, чтобы не копить весь файл в буфере.
      await sink.flush();
    }
  } finally {
    await sink.close();
  }
  return file;
}
