# الرخص والمصادر — Licences and sources

كل أداة هنا مجانية ومفتوحة المصدر. الرخصة مأخوذة من بيانات الحزمة المثبتة نفسها (PyPI / npm / ملف LICENSE في المستودع الرسمي)، مش من الذاكرة.

| الأداة | النسخة المثبتة | الرخصة | المصدر الرسمي |
|---|---|---|---|
| edge-tts | 7.4.2 | LGPLv3 (ملف srt.py لوحده MIT) | https://github.com/rany2/edge-tts |
| WhisperX | 3.8.6 | BSD-2-Clause | https://github.com/m-bain/whisperX |
| faster-whisper | 1.2.1 | MIT | https://github.com/SYSTRAN/faster-whisper |
| موديلات Whisper (OpenAI) | small | MIT | https://github.com/openai/whisper |
| ffmpeg-normalize | 1.46.2 | MIT | https://github.com/slhck/ffmpeg-normalize |
| DeepFilterNet | 0.5.6 | MIT | https://github.com/Rikorose/DeepFilterNet |
| Demucs | 4.1.0 | MIT | https://github.com/facebookresearch/demucs |
| pyannote-audio | 4.0.7 | MIT (الموديلات محتاجة موافقة على شروط Hugging Face) | https://github.com/pyannote/pyannote-audio |
| MoviePy | 2.2.1 | MIT | https://github.com/Zulko/moviepy |
| rembg | 2.0.69 | MIT | https://github.com/danielgatis/rembg |
| onnxruntime | 1.23.2 | MIT | https://github.com/microsoft/onnxruntime |
| Real-ESRGAN | 0.3.0 | BSD-3-Clause | https://github.com/xinntao/Real-ESRGAN |
| GFPGAN | 1.3.8 | Apache-2.0 | https://github.com/TencentARC/GFPGAN |
| basicsr | 1.4.2 | Apache-2.0 | https://github.com/XPixelGroup/BasicSR |
| Motion Canvas | 3.17.2 | MIT | https://github.com/motion-canvas/motion-canvas |
| yt-dlp | 2026.10.21 | Unlicense (ملك عام) | https://github.com/yt-dlp/yt-dlp |
| auto-editor | 29.3.1 | Unlicense | https://github.com/WyattBlue/auto-editor |
| ffmpeg | 8.1.3 | GPL (النسخة المثبتة مبنية بـ libx264) | https://ffmpeg.org |
| coqui-tts (XTTS-v2) | 0.28.0 | كود: MPL-2.0 / موديل XTTS-v2: CPML (غير تجاري) | https://github.com/idiap/coqui-ai-TTS |

## ملاحظات على الرخصة

- **edge-tts** عميل غير رسمي لخدمة الكلام المجانية بتاعة مايكروسوفت. الأداة نفسها مفتوحة المصدر، بس الخدمة اللي بتتكلم معاها مش ملكنا ومسموح باستخدامها المجاني بشروط مايكروسوفت.
- **XTTS-v2**: رخصة الموديل CPML بتمنع الاستخدام التجاري. مش مثبت على الجهاز لأن الرام مش كفاية، بس لو حد ثبّته على جهاز تاني لازم يعرف ده.
- **pyannote**: الكود MIT، بس الموديلات محتاجة توافق على الشروط بحساب Hugging Face.
- **ffmpeg**: النسخة المثبتة هنا فيها libx264، وده بيخليها GPL. لو هتوزّع برنامج مبني عليها، خد بالك من شرط الـ GPL.
