#!/usr/bin/env bash
# تنظيف الضوضاء من الصوت باستخدام DeepFilterNet
# Usage: ./Audio/denoise.sh in.wav outdir
set -euo pipefail
. "$(dirname "$0")/../Scripts/lib.sh"; load_config
IN="${1:-}"; OUTDIR="${2:-out}"
[ -n "$IN" ] || die "الاستخدام: denoise.sh صوت.wav مجلد_الخرج"
need_file "$IN"
ensure_out "$OUTDIR"
DF="$(tool VENV_DF deepFilter)"
"$DF" "$IN" -o "$OUTDIR" || die "DeepFilterNet فشل. راجع docs/INSTALL_AR.md"
ls "$OUTDIR"/*.wav >/dev/null 2>&1 || die "مخرجش ملف صوت نضيف."
echo "تم: $OUTDIR"
