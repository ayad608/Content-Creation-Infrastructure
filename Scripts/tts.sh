#!/usr/bin/env bash
# تحويل نص عربي لصوت مسموع باستخدام edge-tts
# Usage: ./Scripts/tts.sh script.txt out.mp3 [voice]
set -euo pipefail
. "$(dirname "$0")/lib.sh"; load_config
TEXT="${1:-}"; OUT="${2:-}"; VOICE="${3:-${VOICE:-ar-EG-ShakirNeural}}"
[ -n "$TEXT" ] || die "الاستخدام: tts.sh نص.txt خرج.mp3 [اسم الصوت]"
need_file "$TEXT"
[ -n "$OUT" ] || die "لازم تحدد اسم ملف الخرج، مثال: out.mp3"
EDGE="$(tool VENV_LIGHT edge-tts)"
ensure_out "$(dirname "$OUT")"
"$EDGE" --voice "$VOICE" --rate="${TTS_RATE:-+0%}" --pitch="${TTS_PITCH:-+0Hz}" \
  --file "$TEXT" --write-media "$OUT" \
  || die "edge-tts فشل. لو الرسالة فيها rate limit استنى دقيقة وجرب تاني، أو جرّب صوت تاني: ar-EG-SalmaNeural"
[ -s "$OUT" ] || die "edge-tts مخرجش ملف صوت. جرّب تاني بعد شوية."
echo "تم: $OUT"
