#!/usr/bin/env bash
# قص فترات السكوت من الصوت (بديل auto-editor اللي مش بيشتغل على الجهاز ده)
# Usage: ./Scripts/cut_silences.sh in.m4a out.wav
set -euo pipefail
. "$(dirname "$0")/lib.sh"; load_config
IN="${1:-}"; OUT="${2:-}"
[ -n "$IN" ] && [ -n "$OUT" ] || die "الاستخدام: cut_silences.sh مدخل.m4a خرج.wav"
need_file "$IN"
ensure_out "$(dirname "$OUT")"
python3 "$(dirname "$0")/cut_silences.py" "$IN" "$OUT" --noise=-45dB --min-sil=0.6 \
  || die "قص السكوت فشل. اتأكد إن ffmpeg شغال."
[ -s "$OUT" ] || die "مخرجش ملف. جرّب تغيّر حساسية السكوت: --noise=-40dB"
echo "تم: $OUT"
