import 'dart:io';

import 'package:async_demo/src/file_reader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;

  setUp(() => directory = Directory.systemTemp.createTempSync('async_demo'));
  tearDown(() => directory.deleteSync(recursive: true));

  test('прогресс растёт от 0 до 1, файл читается частями', () async {
    final file = await createSampleFile(
      File('${directory.path}/sample.txt'),
      megabytes: 1,
    );

    final values = await readWithProgress(file)
        .map((progress) => progress.fraction)
        .toList();

    expect(values.first, 0);
    expect(values.last, 1);
    expect(values.length, greaterThan(2));
    expect(values, orderedEquals([...values]..sort()));
  });

  test('нет файла: ошибка приходит в стрим', () {
    expect(
      readWithProgress(File('${directory.path}/missing.txt')),
      emitsError(isA<FileSystemException>()),
    );
  });
}
