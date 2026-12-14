#!/usr/bin/env bash
# فصل الصوت لكلام وموسيقى باستخدام Demucs
# Usage: ./Audio/stems.sh audio.mp3 outdir
set -euo pipefail
. "$(dirname "$0")/../Scripts/lib.sh"; load_config
IN="${1:-}"; OUTDIR="${2:-out}"
[ -n "$IN" ] || die "الاستخدام: stems.sh صوت.mp3 مجلد_الخرج"
need_file "$IN"
ensure_out "$OUTDIR"
DM="$(tool VENV_DEMUCS demucs)"
"$DM" --two-stems=vocals -n htdemucs -o "$OUTDIR" "$IN" \
  || die "Demucs فشل. على جهاز بنواة واحدة العملية بتاخد وقت، استنى."
echo "تم: $OUTDIR"
