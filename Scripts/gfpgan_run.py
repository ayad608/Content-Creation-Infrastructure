#!/usr/bin/env python3
"""ترميم الوجوه بـ GFPGAN v1.4 (من مستودع TencentARC الرسمي)."""
import os
import sys
import time


def ar_err(m):
    print("خطأ: " + m, file=sys.stderr)
    sys.exit(1)


try:
    import cv2
    from gfpgan import GFPGANer
except Exception:
    ar_err("مكتبات GFPGAN مش متثبتة. راجع docs/INSTALL_AR.md")

if len(sys.argv) < 3:
    ar_err("الاستخدام: gfpgan_run.py صورة.jpg خرج.png")
src, dst = sys.argv[1], sys.argv[2]
if not os.path.isfile(src):
    ar_err("الصورة مش موجودة: " + src)
os.makedirs(os.path.dirname(os.path.abspath(dst)), exist_ok=True)
img = cv2.imread(src, cv2.IMREAD_COLOR)
if img is None:
    ar_err("مش قادر أقرأ الصورة: " + src)

r = GFPGANer(
    model_path="https://github.com/TencentARC/GFPGAN/releases/download/v1.3.4/GFPGANv1.4.pth",
    upscale=2, arch="clean", channel_multiplier=2, bg_upsampler=None)
t0 = time.time()
try:
    _, _, out = r.enhance(img, has_aligned=False, only_center_face=False, paste_back=True)
except Exception as e:
    ar_err("الترميم فشل: " + str(e)[:200])
if out is None:
    ar_err("مالقيتش وش واضح في الصورة، فمفيش حاجة تترمم.")
cv2.imwrite(dst, out)
print("تم: %s في %.0f ثانية" % (dst, time.time() - t0))
