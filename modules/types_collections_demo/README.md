# Типы и коллекции: цель 6 ИПР

Консольное демо, весь код в `lib/main.dart`. Ожидаемый вывод указан в комментариях над `print`.

| Критерий | Функция |
|---|---|
| `dynamic` и `Object` | `objectAndDynamic`, `jsonExamples` |
| List, Set, Map | `listExamples`, `setExamples`, `mapExamples` |
| Прикладная задача | `groupTransactions` |
| Уникальность в Set | `listMapSet`, `setExamples` |
| Динамическая и статическая типизация | `jsonExamples`, `parseUser` |

Запуск из папки модуля:

```bash
fvm dart run lib/main.dart
```

Запускать нужно в Dart VM. В вебе изменение списка во время обхода может не бросить ошибку.
