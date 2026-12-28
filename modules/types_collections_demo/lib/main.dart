// ignore_for_file: avoid_print

import 'dart:collection';
import 'dart:convert';

void main() {
  objectAndDynamic();
  listMapSet();
  jsonExamples();
}

/// Object
/// Родительский класс для всех классов кроме null
/// имеет toString(), ==, hasCode(), runtimeType, noSuchMethod()
/// Если такого метода нет - покажет статическую ошибку, не скомпилируется
///
/// dynamic
/// Оператор отключающий статическую проверку, можно вызывать любые методы
///
/// Если такого метода нет - скомпилируется, но кинет ошибку noSuchMethodError в рантайме
///
void objectAndDynamic() {
  final Object a = A();
  dynamic b = A();

  /// Ошибка в статическом анализаторе, не скомпилируется
  // a.foo();

  /// Все номрально
  if (a is A) {
    a.foo();
  }

  /// Ошибка, при компиляции должно быть понятно что это A
  // b.foo();

  /// Все нормально
  if (b is A) {
    b.foo();
  }
}

class A {}

extension on A {
  void foo() {}
}
// endregion

// region Collections & Map
/// Iterable - abstract class, lazy список (при вызове .where(), .map(), .take() - лениво вычисляет снова), нет доступа по индексу
/// Чтобы получить все сразу - вызываем .toList(), .toSet()
/// Имеет итератор - обращается к элементами через moveNext()
///
/// List - упорядоченный список, доступ по индексу.
/// growable list имеет возможность увеличиваться (capacity >= length)
/// ungrowable list не имеет возможности увеличиваться (capacity = length)
///
/// Set - уникальный список (LinkedHashSet - дефолт). По hashCode смотрит список элементов, и ищет по == нужный объект
/// contains - O(1) - из за hashcode
///
/// Map - словарь key-value.
/// Вычисляется hashCode & бит маска (обычно размер таблицы - 1): bucket = hashCode & (indexSize - 1)
/// Если уже есть элемент - идет дальше:
/// bucket = (bucket + step) & (indexSize - 1)
void listMapSet() {
  iterableExamples();
  listExamples();
  setExamples();
  mapExamples();
}

void iterableExamples() {
  var calls = 0;
  final doubled = [1, 2, 3].map((e) {
    calls++;
    return e * 2;
  });

  /// 0 - map() ленивый, ещё ничего не посчитано
  print('calls: $calls');

  /// Каждый обход считает всё заново
  doubled.toList();
  doubled.toList();

  /// 6
  print('calls: $calls');

  /// Нужен результат несколько раз - один раз toList() и дальше работаем с ним
  final cached = doubled.toList();
  print(cached.first + cached.last);

  /// 9 - без новых вычислений
  print('calls: $calls');
}

void listExamples() {
  /// filled кладёт ОДИН и тот же объект во все ячейки
  final shared = List.filled(2, <int>[]);
  shared[0].add(1);

  /// [[1], [1]]
  print(shared);

  /// generate создаёт новый объект на каждую ячейку
  final separate = List.generate(2, (_) => <int>[]);
  separate[0].add(1);

  /// [[1], []]
  print(separate);

  /// unmodifiable - копия, UnmodifiableListView - обёртка над исходным списком
  final source = [1, 2];
  final copy = List<int>.unmodifiable(source);
  final view = UnmodifiableListView(source);
  source.add(3);

  /// [1, 2] [1, 2, 3]
  print('$copy $view');

  /// Менять длину списка во время обхода нельзя
  /// Dart VM бросит ошибку, а веб в debug может промолчать и пропустить элементы
  final numbers = [1, 2, 3, 4];
  try {
    for (final number in numbers) {
      if (number.isEven) numbers.remove(number);
    }
  } on ConcurrentModificationError catch (e) {
    print('Changed during iteration: $e');
  }

  /// Правильно - removeWhere
  final odd = [1, 2, 3, 4]..removeWhere((e) => e.isEven);

  /// [1, 3]
  print(odd);
}

void setExamples() {
  final a = {1, 2, 3};
  final b = {2, 3, 4};

  /// {1, 2, 3, 4} {2, 3} {1}
  print('${a.union(b)} ${a.intersection(b)} ${a.difference(b)}');

  /// Без == и hashCode сравнение идёт по ссылке: данные одинаковые, элемента два
  final plain = {PlainUser('apple'), PlainUser('apple')};

  /// 2
  print(plain.length);

  /// Изменяемое поле в hashCode: объект "теряется"
  /// Лежит в bucket по старому хешу, а ищем уже по новому
  final user = MutableUser('apple');
  final users = {user};
  user.name = 'banana';

  /// contains: false, remove: false, length: 1
  print(
    'contains: ${users.contains(user)}, '
    'remove: ${users.remove(user)}, '
    'length: ${users.length}',
  );

  /// Уникальность сломана: в Set два элемента, равных по ==
  users.add(MutableUser('banana'));

  /// length: 2, equal: true
  print('length: ${users.length}, equal: ${users.first == users.last}');
}

/// LinkedHashMap - дефолт для {}, порядок вставки, доступ в среднем O(1)
/// HashMap - порядок не гарантирован, доступ в среднем O(1)
/// SplayTreeMap - отсортирован по ключу, O(log n), вместо hashCode использует сравнение
void mapExamples() {
  final prices = {'banana': 2, 'apple': 1, 'cherry': 3};

  /// (banana, apple, cherry)
  print(prices.keys);

  /// (apple, banana, cherry)
  print(SplayTreeMap<String, int>.of(prices).keys);

  /// null по ключу = ключа нет ИЛИ значение null. Различает containsKey
  final ages = <String, int?>{'Alice': null};

  /// null null
  print('${ages['Alice']} ${ages['Bob']}');

  /// true false
  print('${ages.containsKey('Alice')} ${ages.containsKey('Bob')}');

  /// Ключ ищется по hashCode и ==, поэтому подойдёт другой, но равный объект
  final roles = {User(name: 'Alice', age: 30): 'admin'};

  /// admin
  print(roles[User(name: 'Alice', age: 30)]);

  /// Record сравнивается по значениям, List - по ссылке
  final byRecord = {(1, 2): 'found'};
  final byList = {
    [1, 2]: 'found',
  };

  /// found null
  print('${byRecord[(1, 2)]} ${byList[[1, 2]]}');

  /// update + ifAbsent - счётчик
  final counts = <String, int>{};
  for (final word in ['a', 'b', 'a']) {
    counts.update(word, (count) => count + 1, ifAbsent: () => 1);
  }

  /// {a: 2, b: 1}
  print(counts);

  groupTransactions();
}

/// Прикладная задача: траты по категориям, от большей суммы к меньшей
void groupTransactions() {
  const transactions = [
    Transaction(category: 'food', amount: 3000),
    Transaction(category: 'taxi', amount: 1500),
    Transaction(category: 'food', amount: 2000),
    Transaction(category: 'rent', amount: 90000),
  ];

  /// Один проход O(n). where() на каждую категорию дал бы O(n * k)
  final byCategory = <String, List<Transaction>>{};
  for (final transaction in transactions) {
    byCategory.putIfAbsent(transaction.category, () => []).add(transaction);
  }

  /// Map.map, в отличие от Iterable.map, не ленивый: сразу создаёт новую Map
  final totals = byCategory.map(
    (category, items) =>
        MapEntry(category, items.fold(0, (sum, item) => sum + item.amount)),
  );

  /// {food: 5000, taxi: 1500, rent: 90000}
  print(totals);

  /// Саму LinkedHashMap не отсортировать: сортируем entries и собираем новую
  final sorted = totals.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  /// {rent: 90000, food: 5000, taxi: 1500}
  print(Map.fromEntries(sorted));
}

// endregion Collections & Map

// region Dynamic vs static typing (JSON)
/// jsonDecode возвращает dynamic: компилятор не знает, что внутри.
/// Поэтому типы проверяем один раз на границе, дальше работаем с моделью
void jsonExamples() {
  /// Сервер прислал age строкой вместо числа
  final dynamic raw = jsonDecode('{"name": "Alice", "age": "30"}');

  /// Опечатка в ключе компилируется и молча даёт null
  print(raw['nmae']);

  /// Несуществующий метод тоже компилируется, но падает в рантайме
  try {
    raw.foo();
  } on NoSuchMethodError {
    print('NoSuchMethodError');
  }

  /// Неверный тип всплывает только при использовании, далеко от разбора
  try {
    print(raw['age'] + 1);
  } on TypeError {
    print('TypeError');
  }

  /// Типизированный разбор: ошибка сразу и с понятным текстом
  /// FormatException: Unexpected user: {name: Alice, age: 30}
  try {
    parseUser(raw);
  } on FormatException catch (e) {
    print(e);
  }

  /// User: Alice - 30
  final user = parseUser(jsonDecode('{"name": "Alice", "age": 30}'));
  print(user);

  /// Опечатка в поле модели - ошибка компиляции
  // print(user.nmae);

  /// Список из JSON - это List<dynamic>, даже если внутри одни строки
  final dynamic tags = jsonDecode('["a", "b"]');

  /// false
  print(tags is List<String>);

  /// Копия с проверкой типа каждого элемента
  final typedTags = List<String>.from(tags);

  /// A
  print(typedTags.first.toUpperCase());
}

/// Object?, а не dynamic: без проверки типа с ним ничего не сделать
User parseUser(Object? json) => switch (json) {
  {'name': final String name, 'age': final int age} => User(
    name: name,
    age: age,
  ),
  _ => throw FormatException('Unexpected user: $json'),
};
// endregion Dynamic vs static typing (JSON)

class User {
  final String name;
  final int age;

  new({required this.name, required this.age});

  @override
  int get hashCode => name.hashCode ^ age.hashCode;

  @override
  bool operator ==(Object other) {
    return other is User && other.name == name && other.age == age;
  }

  @override
  String toString() {
    return 'User: $name - $age';
  }
}

/// Без == и hashCode
class PlainUser {
  final String name;

  PlainUser(this.name);
}

/// Так делать нельзя: name меняется и участвует в hashCode
class MutableUser {
  String name;

  MutableUser(this.name);

  @override
  int get hashCode => name.hashCode;

  @override
  bool operator ==(Object other) => other is MutableUser && other.name == name;
}

class Transaction {
  final String category;
  final int amount;

  const Transaction({required this.category, required this.amount});
}
