#!/usr/bin/env bash
# Форматирует и анализирует проект, запускает тесты всех модулей.
# Подробный вывод: build/check.log
set -uo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
log="$PWD/build/check.log"
: > "$log"
failed=0

step() {
  local name="$1"
  shift
  printf '\n=== %s\n' "$name" >> "$log"
  if "$@" >> "$log" 2>&1; then
    echo "ок      $name"
  else
    echo "ОШИБКА  $name"
    failed=1
  fi
}

test_in() {
  (cd "$1" && fvm flutter test)
}

step 'pub get' fvm flutter pub get
step 'format' fvm dart format lib test integration_test modules
step 'analyze' fvm flutter analyze
step 'test: samples' test_in .
for module in demo_kit async_demo isolates_streams_demo animations_demo \
  inherited_widget_demo platform_channels_demo; do
  step "test: $module" test_in "modules/$module"
done
step 'типы и коллекции' fvm dart run modules/types_collections_demo/lib/main.dart
step 'сборка Android' fvm flutter build apk --debug

echo "Подробности: $log"
exit "$failed"
