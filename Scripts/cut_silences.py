#!/usr/bin/env python3
"""قص فترات السكوت من ملف صوتي.
Cut silent parts from an audio file (replacement for auto-editor, which needs
glibc 2.38 and does not start on Ubuntu 22.04).

Usage: cut_silences.py in.wav out.wav [--noise=-45dB] [--min-sil=0.6] [--dry-run]
"""
import argparse
import json
import os
import re
import subprocess
import sys


def ar_err(msg):
    print("خطأ: " + msg, file=sys.stderr)
    sys.exit(1)


def main():
    ap = argparse.ArgumentParser(description="قص فترات السكوت من الصوت")
    ap.add_argument("src", nargs="?", help="ملف الصوت الأصلي")
    ap.add_argument("dst", nargs="?", help="ملف الصوت بعد القص")
    ap.add_argument("--noise", default="-35dB", help="حد الضوضاء اللي بيتحسب سكوت")
    ap.add_argument("--min-sil", default="0.35", help="أقل مدة سكوت بالثواني")
    ap.add_argument("--pad", type=float, default=0.06, help="هامش بسيط قبل وبعد الكلام")
    ap.add_argument("--dry-run", action="store_true", help="اعرض المقاسات من غير تنفيذ")
    a = ap.parse_args()
    if not a.src or not a.dst:
        ar_err("الاستخدام: cut_silences.py صوت_داخل.wav صوت_خارج.wav [--noise=-45dB] [--min-sil=0.6]")

    if not os.path.isfile(a.src):
        ar_err("ملف الصوت مش موجود: " + a.src)
    if subprocess.run(["ffmpeg", "-version"], capture_output=True).returncode != 0:
        ar_err("ffmpeg مش متثبت. راجع docs/INSTALL_AR.md")

    p = subprocess.run(
        ["ffmpeg", "-hide_banner", "-i", a.src, "-af",
         "silencedetect=noise=%s:d=%s" % (a.noise, a.min_sil), "-f", "null", "-"],
        capture_output=True, text=True)
    log = p.stderr
    m = re.search(r"Duration: (\d+):(\d+):([\d.]+)", log)
    if not m:
        ar_err("مش قادر أقرأ مدة الملف. اتأكد إن الملف صوت سليم: " + a.src)
    dur = int(m.group(1)) * 3600 + int(m.group(2)) * 60 + float(m.group(3))

    starts = [float(x) for x in re.findall(r"silence_start: ([\d.]+)", log)]
    ends = [float(x) for x in re.findall(r"silence_end: ([\d.]+)", log)]
    sil = list(zip(starts, ends if len(ends) == len(starts) else ends + [dur]))

    keep, cur = [], 0.0
    for s, e in sil:
        if s - cur > 0.05:
            keep.append((cur, s))
        cur = max(cur, e)
    if dur - cur > 0.05:
        keep.append((cur, dur))
    if not keep:
        ar_err("مالقيتش كلام في الملف. جرّب تخفّض حد الضوضاء: --noise=-45dB")
    keep = [(max(0, s - a.pad), min(dur, e + a.pad)) for s, e in keep]
    removed = dur - sum(e - s for s, e in keep)
    print(json.dumps({"المدة": round(dur, 2), "عدد_المقاطع": len(keep),
                      "ثواني_اتشالت": round(removed, 2)}, ensure_ascii=False))
    if a.dry_run:
        return

    parts, labels = [], []
    for i, (s, e) in enumerate(keep):
        parts.append("[0:a]atrim=start=%.3f:end=%.3f,asetpts=PTS-STARTPTS[a%d]" % (s, e, i))
        labels.append("[a%d]" % i)
    fc = ";".join(parts) + ";" + "".join(labels) + "concat=n=%d:v=0:a=1[out]" % len(keep)
    d = os.path.dirname(os.path.abspath(a.dst))
    os.makedirs(d, exist_ok=True)
    r = subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", a.src, "-filter_complex", fc,
                        "-map", "[out]", a.dst], capture_output=True, text=True)
    if r.returncode != 0:
        ar_err("ffmpeg فشل في القص: " + (r.stderr.strip()[:300] or "بدون تفاصيل"))
    print("تم: " + a.dst)


if __name__ == "__main__":
    main()
