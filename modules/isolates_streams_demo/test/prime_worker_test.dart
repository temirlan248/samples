import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:isolates_streams_demo/src/prime_worker.dart';

void main() {
  test('прогресс, результат, закрытие стрима', () async {
    final worker = PrimeWorker(100);

    await expectLater(
      worker.events,
      emitsInOrder([
        isA<WorkerProgress>(),
        emitsThrough(isA<WorkerDone>().having((e) => e.primes, 'primes', 25)),
        emitsDone,
      ]),
    );
    await worker.exited;
  });

  test('отмена подписки останавливает изолят', () async {
    // Без отмены такой расчёт шёл бы минутами.
    final worker = PrimeWorker(1000000000);
    final subscription = worker.events.listen(null);

    await Future<void>.delayed(const Duration(milliseconds: 100));
    await subscription.cancel();

    await worker.exited.timeout(const Duration(seconds: 5));
  });

  test('ошибка в изоляте приходит в стрим, затем стрим закрывается', () {
    expect(
      PrimeWorker(-1).events,
      emitsInOrder([
        // Через порт ошибка приходит текстом, а не исходным объектом.
        emitsError(contains('limit')),
        emitsDone,
      ]),
    );
  });

  test('Isolate.run для разовой задачи без прогресса', () async {
    final sum = await Isolate.run(() {
      var sum = 0;
      for (var i = 1; i <= 1000; i++) {
        sum += i;
      }
      return sum;
    });

    expect(sum, 500500);
  });
}
