import 'dart:isolate';

/// Обычная синхронная функция: ничего не знает про изоляты.
int countPrimes(int from, int to) {
  var count = 0;
  for (var number = from; number <= to; number++) {
    if (isPrime(number)) count++;
  }
  return count;
}

bool isPrime(int number) {
  if (number < 2) return false;
  for (var divisor = 2; divisor * divisor <= number; divisor++) {
    if (number % divisor == 0) return false;
  }
  return true;
}

/// Четыре способа выполнить одну и ту же работу.
enum PrimeStrategy {
  mainIsolate('Главный изолят'),
  asyncOnly('async без изолята'),
  oneIsolate('Isolate.run'),
  fourIsolates('Четыре изолята');

  const PrimeStrategy(this.label);

  final String label;

  Future<int> count(int limit) => switch (this) {
    mainIsolate => Future.sync(() => countPrimes(2, limit)),
    asyncOnly => _countAsync(limit),
    oneIsolate => _countInIsolate(2, limit),
    fourIsolates => _countInFour(limit),
  };
}

/// async только разрешает await. Сам цикл всё равно идёт в главном изоляте.
Future<int> _countAsync(int limit) async {
  await Future<void>.delayed(Duration.zero);
  return countPrimes(2, limit);
}

/// Отдельная функция верхнего уровня: замыкание захватит только два числа.
/// Внутри State оно могло бы потянуть за собой весь виджет.
Future<int> _countInIsolate(int from, int to) =>
    Isolate.run(() => countPrimes(from, to));

/// Диапазон делится на четыре части. Большие числа проверяются дольше,
/// поэтому части неравные по работе и ускорение меньше четырёх раз.
Future<int> _countInFour(int limit) async {
  const parts = 4;
  final counts = await Future.wait([
    for (var i = 0; i < parts; i++)
      _countInIsolate(limit * i ~/ parts + 1, limit * (i + 1) ~/ parts),
  ]);
  return counts.fold<int>(0, (sum, count) => sum + count);
}
