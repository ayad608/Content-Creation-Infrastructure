#!/usr/bin/env bash
# يحوّل صورة أفقية لفيديو عمودي 1080x1920: الصورة في النص، وفوقها وتحت صورتها
# مموّهة ومغبّشة، مع زووم هادي وكابشن محروق.
# Usage: ./Video_Automation/vertical_from_photo.sh photo.jpg voice.wav caps.ass out.mp4 [مدة]
set -euo pipefail
. "$(dirname "$0")/../Scripts/lib.sh"; load_config
PHOTO="${1:-}"; AUDIO="${2:-}"; CAPS="${3:-}"; OUT="${4:-}"; DUR="${5:-}"
[ -n "$PHOTO" ] && [ -n "$AUDIO" ] && [ -n "$OUT" ] || die "الاستخدام: vertical_from_photo.sh صورة.jpg صوت.wav كابشن.ass خرج.mp4 [المدة]"
need_file "$PHOTO"; need_file "$AUDIO"
need_cmd ffmpeg
[ -f "$CAPS" ] || [ "$CAPS" = "none" ] || die "ملف الكابشن مش موجود: $CAPS (اكتب none لو مش عايز كابشن)"
if [ -z "$DUR" ]; then
  DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$AUDIO" 2>/dev/null) \
    || die "مش قادر أقرأ مدة الصوت. اتأكد إن الملف سليم."
fi
case "$DUR" in ''|*[!0-9.]*) die "المدة مش رقم صحيح: $DUR";; esac
W="${VIDEO_W:-1080}"; H="${VIDEO_H:-1920}"; FPS="${FPS:-30}"
ensure_out "$(dirname "$OUT")"

# نسبة الصورة الأصلية: الطول بعد ما العرض يبقى 1080
PH=$(ffprobe -v error -select_streams v:0 -show_entries stream=height -of csv=p=0 "$PHOTO") \
  || die "مش قادر أقرأ أبعاد الصورة: $PHOTO"
PW=$(ffprobe -v error -select_streams v:0 -show_entries stream=width -of csv=p=0 "$PHOTO")
FG_H=$(( W * PH / PW ))
Y_OFF=$(( (H - FG_H) / 2 ))

# قناع تلاشي للحواف (نعومة بين الصورة والبلور)
python3 - "$FG_H" "$W" <<'PY' || die "مش قادر أعمل قناع التلاشي (محتاج Pillow)."
import sys
from PIL import Image
h, w = int(sys.argv[1]), int(sys.argv[2])
feather = max(24, h // 12)
m = Image.new("L", (w, h), 0)
px = m.load()
for y in range(h):
    a = min(1.0, y / feather, (h - 1 - y) / feather)
    v = int(255 * a)
    for x in range(w):
        px[x, y] = v
m.save("/tmp/_cci_mask.png")
PY

CAPFILTER=""
[ "$CAPS" != "none" ] && CAPFILTER=",ass='$CAPS'"

ffmpeg -v error -y -loop 1 -framerate "$FPS" -t "$DUR" -i "$PHOTO" \
  -loop 1 -framerate "$FPS" -t "$DUR" -i /tmp/_cci_mask.png -i "$AUDIO" -filter_complex "
[0:v]split=2[bgs][fgs];
[bgs]scale=$W:$H,gblur=sigma=55,eq=brightness=-0.06:saturation=1.12[bg];
[fgs]scale=$W:-2,zoompan=z='1+0.13*on/($FPS*$DUR)':x='0.5*iw-(iw/zoom)/2':y='0.5*ih-(ih/zoom)/2':d=1:s=${W}x${FG_H}:fps=$FPS,format=rgba[fg];
[1:v]format=gray[mask];
[fg][mask]alphamerge[fgm];
[bg][fgm]overlay=0:${Y_OFF}:format=auto,eq=saturation=1.07:contrast=1.03:gamma=1.02${CAPFILTER},format=yuv420p[v];
[2:a]afade=t=in:st=0:d=0.3,afade=t=out:st=$(awk "BEGIN{printf \"%.2f\", $DUR-0.9}"):d=0.9,apad[a]" \
  -map "[v]" -map "[a]" -t "$DUR" -c:v libx264 -crf 18 -preset veryfast \
  -c:a aac -b:a 192k -ar 48000 "$OUT" \
  || die "تجميع الفيديو فشل. لو الرسالة عن ass اتأكد إن ملف الكابشن سليم."
[ -s "$OUT" ] || die "مخرجش ملف فيديو."
echo "تم: $OUT"
