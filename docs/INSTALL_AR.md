# التسطيب خطوة بخطوة

الشرح ده مكتوب لجهاز Linux (Ubuntu 22.04). لو على ويندوز، الأوامر بتتغير، بس الفكرة نفسها.

## ١. الأساسيات

```bash
sudo apt update
sudo apt install -y ffmpeg python3 python3-venv python3-pip git curl
# Node لو هتستخدم Motion Canvas
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
sudo apt install -y nodejs
```

اتأكد إنهم شغالين:

```bash
ffmpeg -version
python3 --version
node --version
```

## ٢. مجلدات الأدوات (venv لكل مجموعة)

بنفصل الأدوات في مجلدات عشان كل واحدة تاخد نسختها من المكتبات، ومحدش يخرب على التاني.

```bash
mkdir -p ~/venvs && cd ~/venvs

# الصوت الخفيف
python3 -m venv light
./light/bin/pip install edge-tts ffmpeg-normalize yt-dlp

# التفريغ (بياخد وقت في التحميل، torch كبير)
python3 -m venv asr
./asr/bin/pip install --index-url https://download.pytorch.org/whl/cpu torch torchaudio
./asr/bin/pip install whisperx

# تنضيف الصوت — لازم torch 2.1.2 تحديداً
python3 -m venv df
./df/bin/pip install --index-url https://download.pytorch.org/whl/cpu "torch==2.1.2" "torchaudio==2.1.2"
./df/bin/pip install deepfilternet

# فصل الصوت
python3 -m venv demucs
./demucs/bin/pip install --index-url https://download.pytorch.org/whl/cpu torch torchaudio
./demucs/bin/pip install demucs numpy

# الصور
python3 -m venv rembg
./rembg/bin/pip install "rembg[cli,cpu]"

python3 -m venv vision
./vision/bin/pip install --index-url https://download.pytorch.org/whl/cpu torch torchvision
./vision/bin/pip install realesrgan gfpgan
```

## ٣. إصلاحين معروفين بعد التسطيب

**أ) basicsr مع torchvision الجديد**

```bash
cat > ~/venvs/vision/lib/python3.10/site-packages/torchvision/transforms/functional_tensor.py <<'PY'
from torchvision.transforms.functional import rgb_to_grayscale  # noqa
PY
```

**ب) ffmpeg-normalize محتاج ffmpeg في PATH** — لو الرسالة "ffmpeg not found"، ثبّت ffmpeg الأول.

## ٤. الإعدادات

```bash
cp config.env.example config.env
nano config.env   # عدّل مسارات الـ venv لو مختلفة
```

## ٥. اختبار سريع

```bash
echo "شوف السما، الشمس بتغيب على القاهرة." > /tmp/test.txt
./Scripts/tts.sh /tmp/test.txt /tmp/test.mp3
ffprobe /tmp/test.mp3
```

لو طلع ملف صوت، يبقى كل حاجة تمام.
