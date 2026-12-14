#!/usr/bin/env bash
# شيل خلفية صورة باستخدام rembg
# Usage: ./Visuals/remove_bg.sh image.jpg out.png
set -euo pipefail
. "$(dirname "$0")/../Scripts/lib.sh"; load_config
IN="${1:-}"; OUT="${2:-}"
[ -n "$IN" ] && [ -n "$OUT" ] || die "الاستخدام: remove_bg.sh صورة.jpg خرج.png"
need_file "$IN"
ensure_out "$(dirname "$OUT")"
RB="$(tool VENV_REMBG rembg)"
"$RB" i "$IN" "$OUT" || die "rembg فشل. أول مرة بينزّل موديل 176 ميجا، محتاج نت."
[ -s "$OUT" ] || die "مخرجش ملف صورة."
echo "تم: $OUT"
