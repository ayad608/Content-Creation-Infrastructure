#!/usr/bin/env bash
# توحيد مستوى الصوت على -14 LUFS (مستوى الريلز والشورتس)
# Usage: ./Scripts/normalize_audio.sh in.mp3 out.m4a
set -euo pipefail
. "$(dirname "$0")/lib.sh"; load_config
IN="${1:-}"; OUT="${2:-}"
[ -n "$IN" ] && [ -n "$OUT" ] || die "الاستخدام: normalize_audio.sh مدخل.mp3 خرج.m4a"
need_file "$IN"
NORM="$(tool VENV_LIGHT ffmpeg-normalize)"
ensure_out "$(dirname "$OUT")"
"$NORM" "$IN" -o "$OUT" -nt ebu -t "${LOUDNESS:--14}" -tp -1.0 -c:a aac -b:a 192k -f >/dev/null 2>&1 \
  || die "توحيد الصوت فشل. اتأكد إن ffmpeg متثبت وإن ملف الدخل سليم."
[ -s "$OUT" ] || die "التوحيد فشل. اتأكد إن ffmpeg متثبت."
echo "تم: $OUT"
