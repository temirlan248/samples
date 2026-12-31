#!/usr/bin/env bash
# Проходит каждое демо на эмуляторе Android и записывает ролики:
#   recordings/<модуль>/<ролик>.mp4      видео
#   modules/<модуль>/docs/<ролик>.gif    GIF для README (нужен ffmpeg)
# Только часть роликов: bash tool/record_demos.sh animations
# Цель 6 консольная: сохраняется её вывод.
set -uo pipefail
cd "$(dirname "$0")/.."

sdk="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
adb="$sdk/platform-tools/adb"
out="$PWD/recordings"
log="$PWD/build/record.log"
mkdir -p "$out" build

find_emulator() {
  "$adb" devices | awk '$1 ~ /^emulator-/ && $2 == "device" {print $1; exit}'
}

serial="$(find_emulator)"
if [ -z "$serial" ]; then
  avd="$("$sdk/emulator/emulator" -list-avds | grep -v '^INFO' | head -1)"
  if [ -z "$avd" ]; then
    echo 'Эмулятора нет. Создайте его в Android Studio: Tools → Device Manager.'
    exit 1
  fi
  echo "Запускаю эмулятор $avd…"
  "$sdk/emulator/emulator" -avd "$avd" > "$PWD/build/emulator.log" 2>&1 &
  for _ in $(seq 1 90); do
    serial="$(find_emulator)"
    if [ -n "$serial" ] && [ "$("$adb" -s "$serial" shell getprop \
      sys.boot_completed < /dev/null | tr -d '\r')" = 1 ]; then
      break
    fi
    sleep 2
  done
fi
if [ -z "$serial" ]; then
  echo "Эмулятор не запустился, см. $PWD/build/emulator.log"
  exit 1
fi

fvm flutter pub get || exit 1
fvm dart run modules/types_collections_demo/lib/main.dart \
  > "$out/6_types_collections.txt" 2>&1
echo "Записываю на $serial. Первая сборка может занять несколько минут."

make_gif() {
  local video="$1" gif="$2"
  mkdir -p "$(dirname "$gif")"
  # Своя палитра на ролик: без неё цвета GIF заметно портятся.
  ffmpeg -v error -y -ss 1 -i "$video" -vf \
    'fps=12,scale=320:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=128[p];[b][p]paletteuse=dither=bayer' \
    "$gif" < /dev/null
}

# Половина размера экрана: полный кодировщик эмулятора не принимает,
# а запасной 720x1280 добавляет чёрные поля.
size="$("$adb" -s "$serial" shell wm size < /dev/null | tr -d '\r' |
  awk -F'[ x]' '/size/ {w = $(NF - 1); h = $NF}
    END {printf "%dx%d", int(w / 4) * 2, int(h / 4) * 2}')"

filter=()
[ $# -gt 0 ] && filter=(--plain-name "$1")

fvm flutter test integration_test/demos_test.dart -d "$serial" \
  --reporter expanded ${filter[@]+"${filter[@]}"} 2>&1 | tee "$log" |
  while IFS= read -r line; do
    case "$line" in
      *REC_START:*)
        clip="${line##*REC_START:}"
        clip="${clip%%[!a-z0-9_/]*}"
        "$adb" -s "$serial" shell screenrecord --bit-rate 6000000 \
          --size "$size" /sdcard/demo.mp4 < /dev/null &
        recorder=$!
        ;;
      *REC_STOP:*)
        # INT, а не KILL: иначе файл останется без заголовка и не откроется.
        "$adb" -s "$serial" shell pkill -INT screenrecord < /dev/null
        wait "$recorder"
        video="$out/$clip.mp4"
        mkdir -p "$(dirname "$video")"
        if "$adb" -s "$serial" pull /sdcard/demo.mp4 "$video" \
          < /dev/null > /dev/null; then
          echo "Готово: $clip.mp4"
        else
          echo "Не удалось сохранить: $clip.mp4"
        fi
        "$adb" -s "$serial" shell rm -f /sdcard/demo.mp4 < /dev/null
        ;;
    esac
  done
status="${PIPESTATUS[0]}"
[ "$status" = 0 ] || echo "Не все сценарии прошли, см. $log"

if command -v ffmpeg > /dev/null; then
  for video in "$out"/*/*.mp4; do
    [ -e "$video" ] || continue
    module="$(basename "$(dirname "$video")")"
    make_gif "$video" "modules/$module/docs/$(basename "$video" .mp4).gif"
  done
  echo 'GIF лежат в modules/*/docs'
else
  echo 'ffmpeg не найден, GIF не созданы. Установка: brew install ffmpeg'
fi
exit "$status"
