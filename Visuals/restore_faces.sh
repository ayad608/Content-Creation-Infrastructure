#!/usr/bin/env bash
# ترميم الوجوه وتكبيرها باستخدام GFPGAN
# Usage: ./Visuals/restore_faces.sh photo.jpg out.png
set -euo pipefail
. "$(dirname "$0")/../Scripts/lib.sh"; load_config
IN="${1:-}"; OUT="${2:-}"
[ -n "$IN" ] && [ -n "$OUT" ] || die "الاستخدام: restore_faces.sh صورة.jpg خرج.png"
need_file "$IN"
[ -n "${VENV_VISION:-}" ] || die "حدّد مسار VENV_VISION في config.env"
ensure_out "$(dirname "$OUT")"
"$VENV_VISION/bin/python" "$(dirname "$0")/../Scripts/gfpgan_run.py" "$IN" "$OUT" \
  || die "GFPGAN فشل. لو مفيش وش واضح في الصورة الأداة مش هتشتغل."
[ -s "$OUT" ] || die "مخرجش ملف صورة."
echo "تم: $OUT"
