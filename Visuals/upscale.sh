#!/usr/bin/env bash
# تكبير صورة 4 أضعاف باستخدام Real-ESRGAN
# Usage: ./Visuals/upscale.sh image.png outdir
set -euo pipefail
. "$(dirname "$0")/../Scripts/lib.sh"; load_config
IN="${1:-}"; OUTDIR="${2:-out}"
[ -n "$IN" ] || die "الاستخدام: upscale.sh صورة.png مجلد_الخرج"
need_file "$IN"
ensure_out "$OUTDIR"
[ -n "${VENV_VISION:-}" ] || die "حدّد مسار VENV_VISION في config.env"
"$VENV_VISION/bin/python" "$(dirname "$0")/../Scripts/esrgan.py" "$IN" "$OUTDIR" \
  || die "Real-ESRGAN فشل. لو الرسالة Out of memory جرّب صورة أصغر."
echo "تم: $OUTDIR"
