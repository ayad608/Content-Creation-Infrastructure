#!/usr/bin/env python3
"""تكبير صورة 4x بموديل Real-ESRGAN x4plus (من مستودع xinntao الرسمي)."""
import os
import sys
import time


def ar_err(m):
    print("خطأ: " + m, file=sys.stderr)
    sys.exit(1)


try:
    import cv2
    from basicsr.archs.rrdbnet_arch import RRDBNet
    from realesrgan import RealESRGANer
except Exception:
    ar_err("مكتبات Real-ESRGAN مش متثبتة. راجع docs/INSTALL_AR.md")

if len(sys.argv) < 3:
    ar_err("الاستخدام: esrgan.py صورة.png مجلد_الخرج")
src, outdir = sys.argv[1], sys.argv[2]
if not os.path.isfile(src):
    ar_err("الصورة مش موجودة: " + src)
os.makedirs(outdir, exist_ok=True)
img = cv2.imread(src, cv2.IMREAD_UNCHANGED)
if img is None:
    ar_err("مش قادر أقرأ الصورة: " + src)

model = RRDBNet(num_in_ch=3, num_out_ch=3, num_feat=64, num_block=23, num_grow_ch=32, scale=4)
up = RealESRGANer(
    scale=4,
    model_path="https://github.com/xinntao/Real-ESRGAN/releases/download/v0.1.0/RealESRGAN_x4plus.pth",
    model=model, tile=128, tile_pad=10, pre_pad=0, half=False)
t0 = time.time()
try:
    out, _ = up.enhance(img, outscale=4)
except Exception as e:
    ar_err("التكبير فشل (غالباً الذاكرة): " + str(e)[:200])
dst = os.path.join(outdir, os.path.splitext(os.path.basename(src))[0] + "_4x.png")
cv2.imwrite(dst, out)
print("تم: %s (%dx%d في %.0f ثانية)" % (dst, out.shape[1], out.shape[0], time.time() - t0))
