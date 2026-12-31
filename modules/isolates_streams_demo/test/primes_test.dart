import 'package:flutter_test/flutter_test.dart';
import 'package:isolates_streams_demo/src/primes.dart';

void main() {
  for (final strategy in PrimeStrategy.values) {
    test('${strategy.label}: результат одинаковый', () async {
      expect(await strategy.count(1000), 168);
    });
  }
}
