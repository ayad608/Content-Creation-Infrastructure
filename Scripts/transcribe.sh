#!/usr/bin/env bash
# تفريغ الكلام مع توقيت كل كلمة باستخدام WhisperX (موديل small)
# Usage: ./Scripts/transcribe.sh voice.wav outdir
set -euo pipefail
. "$(dirname "$0")/lib.sh"; load_config
IN="${1:-}"; OUTDIR="${2:-}"
[ -n "$IN" ] && [ -n "$OUTDIR" ] || die "الاستخدام: transcribe.sh صوت.wav مجلد_الخرج"
need_file "$IN"
ensure_out "$OUTDIR"
WX="$(tool VENV_ASR whisperx)"
"$WX" "$IN" --model small --language ar --compute_type int8 --device cpu \
  --output_dir "$OUTDIR" --output_format json \
  || die "WhisperX فشل. لو الرسالة Out of memory: الموديل كبير على الرام، استخدم small فقط."
ls "$OUTDIR"/*.json >/dev/null 2>&1 || die "WhisperX مخرجش ملف json."
echo "تم: $OUTDIR"
