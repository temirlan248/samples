# InheritedWidget и DI: цель 4 ИПР

| Критерий | Где |
|---|---|
| InheritedWidget | `app_config.dart`, вкладка «Основа» |
| DI через Provider | `accounts.dart`: `AccountsRepository` → `AccountsNotifier` |
| Подмена в тесте | `test/accounts_test.dart`, `FakeAccountsRepository` |
| Кто перестроился | счётчики `build: N` |
| Другие виды | `InheritedModel` («Аспекты»), `InheritedNotifier` («Notifier») |
| Документ о решениях | `DECISIONS.md` |

Запуск: `fvm flutter run` из корня, затем «InheritedWidget и DI». Тесты: `fvm flutter test` из папки модуля.

## 1. Подписка и чтение

<a href="../../recordings/inherited_widget_demo/basics.mp4"><img src="docs/basics.gif" width="280" alt="Смена знака валюты и пополнение счёта"></a>

| Действие | `AppConfig.of` | `AppConfig.read` | `watch` | `select` |
|---|---|---|---|---|
| Сменили знак валюты | строится | нет, **показывает старое** | строится | нет |
| Пополнили счёт | нет | нет | строится | нет |

**Почему так.** `dependOnInheritedWidgetOfExactType` не только находит виджет, но и записывает контекст в список подписчиков. `getInheritedWidgetOfExactType` только находит. Поэтому `read` не узнаёт об изменении.

**Почему это быстро.** У каждого элемента есть таблица «тип → InheritedElement». Поиск O(1), без подъёма по дереву.

**К чему приводит ошибка.**
- `read` в `build`: на экране старые данные, пока виджет не перестроит кто-то другой. Ошибка плавающая, её трудно поймать.
- `watch` в обработчике нажатия: Provider бросит ошибку, подписка вне `build` не имеет смысла.
- `watch` на всё состояние ради одного поля: лишние перестроения. Для этого есть `select`.

**Почему `_Body` не строится.** Он `const`: при `setState` приходит тот же объект, и Flutter пропускает поддерево. Перестраиваются только подписчики.

Переключатель меняет только знак валюты, без пересчёта по курсу.

## 2. Аспекты: InheritedModel

<a href="../../recordings/inherited_widget_demo/aspects.mp4"><img src="docs/aspects.gif" width="280" alt="Смена баланса не перестраивает имя"></a>

**Зачем.** Обычный `InheritedWidget` уведомляет всех подписчиков, даже если их поле не менялось. `InheritedModel` позволяет подписаться на часть.

**Как работает, два шага.**
1. `updateShouldNotify`: изменилось ли хоть что-нибудь. Решает, уведомлять ли вообще.
2. `updateShouldNotifyDependent`: изменилось ли то, на что подписан конкретный виджет.

**Где это уже есть.** `MediaQuery.sizeOf(context)`. С `MediaQuery.of(context).size` виджет перестраивается и при появлении клавиатуры, хотя размер экрана прежний.

## 3. InheritedNotifier

<a href="../../recordings/inherited_widget_demo/notifier.mp4"><img src="docs/notifier.gif" width="280" alt="Корзина через InheritedNotifier и через setState"></a>

Сверху число меняется через `ValueNotifier`: строится один виджет. Снизу через `setState` родителя: строятся оба, хотя соседу число не нужно.

**Почему.** `InheritedNotifier` сам слушает notifier и помечает только подписчиков. `setState` помечает родителя, и он создаёт заново всех детей, которые не `const`. Provider с `ChangeNotifier` построен на той же идее.

## 4. Ловушки

<a href="../../recordings/inherited_widget_demo/traps.mp4"><img src="docs/traps.gif" width="280" alt="Ближайший AppConfig, неверный context, didChangeDependencies"></a>

**Побеждает ближайший.** Вложенный `AppConfig` перекрывает внешний. Так `Theme` меняет цвета у части экрана.

**Не тот context.** Поиск идёт только вверх. `context` из `build` принадлежит виджету, который сам создаёт `AppConfig`, то есть стоит выше него. Отсюда `ProviderNotFoundException` или `Scaffold.of() called with a context that does not contain a Scaffold`. Решение: `Builder` или отдельный виджет.

**initState и didChangeDependencies.** `initState` вызывается один раз, поэтому подписываться в нём нельзя: в debug будет ошибка. `didChangeDependencies` вызывается сразу после `initState` и потом при каждом изменении зависимости. Здесь место, например, для повторной загрузки при смене языка.

## 5. DI

`AccountsNotifier` получает `AccountsRepository` через конструктор и не знает, какая реализация внутри. Выбор сделан в одном месте, в `InheritedWidgetScreen`.

**К чему приводит, если создать репозиторий внутри notifier.** Тест пойдёт в настоящую сеть, а замена реализации потребует правки бизнес-логики. В `accounts_test.dart` вместо этого подставлен фейк.
