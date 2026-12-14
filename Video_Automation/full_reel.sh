#!/usr/bin/env bash
# خط الإنتاج كامل: صورة + نص → ريل عمودي بكابشن وصوت
# Usage: ./Video_Automation/full_reel.sh photo.jpg script.txt out/reel.mp4 [--audio صوت_جاهز.mp3] [--voice ar-EG-ShakirNeural]
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(dirname "$HERE")"
. "$ROOT/Scripts/lib.sh"; load_config

PHOTO="${1:-}"; SCRIPT="${2:-}"; OUT="${3:-}"; shift 3 2>/dev/null || true
AUDIO=""; VOICE="${VOICE:-ar-EG-ShakirNeural}"
while [ "$#" -gt 0 ]; do
  case "$1" in
    --audio) AUDIO="${2:-}"; shift 2 ;;
    --voice) VOICE="${2:-}"; shift 2 ;;
    *) die "خيار مش معروف: $1" ;;
  esac
done
[ -n "$PHOTO" ] && [ -n "$SCRIPT" ] && [ -n "$OUT" ] || die "الاستخدام: full_reel.sh صورة.jpg نص.txt خرج.mp4 [--audio صوت.mp3] [--voice اسم_الصوت]"
need_file "$PHOTO"; need_file "$SCRIPT"
need_cmd ffmpeg

WORK="${WORK_DIR:-$(dirname "$OUT")/work}"
ensure_out "$WORK"
echo "١/٦ الصوت"
if [ -n "$AUDIO" ]; then
  need_file "$AUDIO"; cp "$AUDIO" "$WORK/voice_raw.mp3"
else
  "$ROOT/Scripts/tts.sh" "$SCRIPT" "$WORK/voice_raw.mp3" "$VOICE"
fi

echo "٢/٦ توحيد الصوت"
"$ROOT/Scripts/normalize_audio.sh" "$WORK/voice_raw.mp3" "$WORK/voice_norm.m4a"

echo "٣/٦ قص السكوت"
"$ROOT/Scripts/cut_silences.sh" "$WORK/voice_norm.m4a" "$WORK/voice.wav"

echo "٤/٦ تفريغ التوقيتات"
"$ROOT/Scripts/transcribe.sh" "$WORK/voice.wav" "$WORK/asr"

echo "٥/٦ الكابشن"
"$ROOT/Scripts/captions.sh" "$WORK/asr/voice.json" "$SCRIPT" "$WORK/caps.ass" 3

echo "٦/٦ تجميع الفيديو"
"$HERE/vertical_from_photo.sh" "$PHOTO" "$WORK/voice.wav" "$WORK/caps.ass" "$OUT"

echo
echo "خلص: $OUT"
ffprobe -v error -show_entries format=duration:stream=width,height -of default=nw=1 "$OUT" 2>/dev/null || true
