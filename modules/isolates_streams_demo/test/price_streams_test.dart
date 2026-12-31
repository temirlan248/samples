import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:isolates_streams_demo/src/price_streams.dart';

void main() {
  test('ошибка в середине не закрывает стрим', () {
    final lines = Stream.fromIterable(['1.5', 'abc', '2']);

    expect(
      parsePrices(lines),
      emitsInOrder([1.5, emitsError(isFormatException), 2.0, emitsDone]),
    );
  });

  test('cancelOnError отменяет подписку на первой ошибке', () async {
    final values = <double>[];
    final failed = Completer<Object>();

    parsePrices(Stream.fromIterable(['1', 'abc', '2']))
        .listen(values.add, onError: failed.complete, cancelOnError: true);

    expect(await failed.future, isFormatException);
    await pumpEventQueue();
    expect(values, [1.0]);
  });

  test('single-subscription нельзя слушать дважды', () async {
    final stream = countdown(3, step: Duration.zero);

    expect(await stream.toList(), [3, 2, 1]);
    expect(() => stream.listen(null), throwsStateError);
  });

  group('PriceFeed', () {
    test('два слушателя получают одни и те же события', () async {
      final feed = PriceFeed(interval: const Duration(milliseconds: 10));
      addTearDown(feed.dispose);

      final results = await Future.wait([
        feed.prices.take(2).toList(),
        feed.prices.take(2).toList(),
      ]);

      expect(results, [
        [101, 102],
        [101, 102],
      ]);
    });

    test('таймер работает, только пока есть слушатели', () async {
      final feed = PriceFeed();
      addTearDown(feed.dispose);
      expect(feed.isRunning, isFalse);

      final first = feed.prices.listen(null);
      final second = feed.prices.listen(null);
      expect(feed.isRunning, isTrue);

      await first.cancel();
      expect(feed.isRunning, isTrue);

      await second.cancel();
      expect(feed.isRunning, isFalse);
    });

    test('dispose закрывает стрим', () async {
      final feed = PriceFeed();
      final done = expectLater(feed.prices, emitsDone);

      await feed.dispose();
      await done;
    });
  });
}
