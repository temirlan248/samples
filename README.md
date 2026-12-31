# samples

Демо-проекты по целям ИПР. У каждого модуля свой README: критерии приёмки, где их смотреть и что могут спросить.

| Цель | Модуль |
|---|---|
| 1. Async | `modules/async_demo` |
| 2. Изоляты и стримы | `modules/isolates_streams_demo` |
| 3. Анимации | `modules/animations_demo` |
| 4. InheritedWidget и DI | `modules/inherited_widget_demo` |
| 5. Platform channels | `modules/platform_channels_demo` |
| 6. Типы и коллекции | `modules/types_collections_demo` (консольное) |

Проверка всего сразу: `bash tool/check.sh`. Подробный вывод будет в `build/check.log`.

## Ролики

- Видео: `recordings/<модуль>/<ролик>.mp4`.
- GIF для README: `modules/<модуль>/docs/<ролик>.gif`. По нажатию на GIF открывается видео.
- Вывод цели 6: `recordings/6_types_collections.txt`.

Записать заново: `bash tool/record_demos.sh`. Скрипт проходит все демо на эмуляторе Android и перезаписывает видео и GIF (для GIF нужен ffmpeg). Только часть: `bash tool/record_demos.sh animations`. Сценарии в `integration_test/demos_test.dart`.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
