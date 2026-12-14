#!/usr/bin/env bash
# لصق أكتر من فيديو ورا بعض (بنفس المقاس والصوت)
# Usage: ./Video_Automation/concat.sh out.mp4 a.mp4 b.mp4 [c.mp4 ...]
set -euo pipefail
. "$(dirname "$0")/../Scripts/lib.sh"; load_config
OUT="${1:-}"; shift || true
[ -n "$OUT" ] && [ "$#" -ge 2 ] || die "الاستخدام: concat.sh خرج.mp4 فيديو1.mp4 فيديو2.mp4 ..."
for f in "$@"; do need_file "$f"; done
need_cmd ffmpeg
args=(); for f in "$@"; do args+=(-i "$f"); done
n=$#
inputs=""; for i in $(seq 0 $((n-1))); do inputs="${inputs}[$i:v][$i:a]"; done
ensure_out "$(dirname "$OUT")"
ffmpeg -v error -y "${args[@]}" -filter_complex "${inputs}concat=n=$n:v=1:a=1[v][a]" \
  -map "[v]" -map "[a]" -c:v libx264 -crf 18 -preset veryfast -c:a aac -b:a 192k "$OUT" \
  || die "اللصق فشل. اتأكد إن كل الفيديوهات بنفس المقاس ونفس عدد قنوات الصوت."
echo "تم: $OUT"
