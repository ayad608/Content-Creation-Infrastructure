#!/usr/bin/env bash
# بناء كابشن متزامن من نص مكتوب + توقيتات WhisperX
# النص بيتكتب زي ما هو (مش تفريغ WhisperX) والتوقيت من الصوت
# Usage: ./Scripts/captions.sh asr.json script.txt caps.ass [عدد الكلمات في السطر]
set -euo pipefail
. "$(dirname "$0")/lib.sh"; load_config
J="${1:-}"; S="${2:-}"; OUT="${3:-}"; W="${4:-3}"
[ -n "$J" ] && [ -n "$S" ] && [ -n "$OUT" ] || die "الاستخدام: captions.sh تفريغ.json نص.txt كابشن.ass [3]"
need_file "$J"; need_file "$S"
ensure_out "$(dirname "$OUT")"
python3 "$(dirname "$0")/captions_from_script.py" "$J" "$S" "$OUT" --words "$W" \
  || die "بناء الكابشن فشل. اتأكد إن ملف التفريغ فيه كلمة start و end."
echo "تم: $OUT"
