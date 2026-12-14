#!/usr/bin/env python3
"""بناء كابشن متزامن من نص مكتوب باستخدام توقيتات WhisperX.
Build ASS captions from a KNOWN script, timed by WhisperX word timings.
النص اللي بيتكتب في الفيديو هو نصك، مش تفريغ WhisperX.

Usage: captions_from_script.py asr.json script.txt out.ass [--words 3] [--size 74] [--margin-v 320]
"""
import json, os, sys, argparse, re


def ar_err(msg):
    print("خطأ: " + msg, file=sys.stderr)
    sys.exit(1)

def ts(t):
    h = int(t // 3600); m = int(t % 3600 // 60); s = t % 60
    return f"{h}:{m:02d}:{s:05.2f}"

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("json_in"); ap.add_argument("script"); ap.add_argument("ass_out")
    ap.add_argument("--words", type=int, default=3)
    ap.add_argument("--size", type=int, default=74)
    ap.add_argument("--margin-v", type=int, default=320)
    ap.add_argument("--font", default="Noto Sans Arabic")
    a = ap.parse_args()

    for f in (a.json_in, a.script):
        if not os.path.isfile(f):
            ar_err("الملف مش موجود: " + f)
    try:
        data = json.load(open(a.json_in, encoding="utf-8"))
    except Exception:
        ar_err("ملف التفريغ مش JSON سليم: " + a.json_in)
    script = open(a.script, encoding="utf-8").read().strip()
    if not script:
        ar_err("ملف النص فاضي: " + a.script)
    sentences = [s.strip() for s in re.split(r"(?<=[.!?؟])\s+", script) if s.strip()]
    segs = [s for s in data.get("segments", []) if s.get("text", "").strip()]
    if not segs:
        ar_err("ملف التفريغ مفيهوش كلام. جرّب WhisperX على ملف صوت فيه كلام واضح.")

    if len(sentences) == len(segs):
        spans = [(s["start"], s["end"], sent) for s, sent in zip(segs, sentences)]
    else:
        # one big segment: cut the sentence boundaries at the largest pauses
        words = [w for sg in segs for w in sg.get("words", []) if "start" in w]
        spans = []
        if len(sentences) > 1 and len(words) > len(sentences) * 2:
            gaps = sorted(((words[i + 1]["start"] - words[i]["end"], i)
                           for i in range(len(words) - 1)), reverse=True)
            cuts = sorted(i for _, i in gaps[:len(sentences) - 1])
            edges = [words[0]["start"]] + [words[c]["end"] for c in cuts] + [words[-1]["end"]]
            for k, sent in enumerate(sentences):
                spans.append((edges[k], edges[k + 1], sent))
        else:
            spans = [(segs[0]["start"], segs[-1]["end"], script)]

    # best case: script and ASR have the same word count -> map word i to word i
    asr_words = [w for sg in segs for w in sg.get("words", []) if "start" in w]
    script_words = [w for t in spans for w in t[2].split()]
    if len(asr_words) == len(script_words) and script_words:
        timed_all = [(asr_words[i]["start"], asr_words[i]["end"], script_words[i])
                     for i in range(len(script_words))]
        cues, cur = [], []
        for i, w in enumerate(timed_all):
            cur.append(w)
            ends_sentence = w[2][-1:] in ".!?؟"
            if len(cur) >= a.words or ends_sentence:
                cues.append((cur[0][0], cur[-1][1], " ".join(c[2] for c in cur)))
                cur = []
        if cur:
            cues.append((cur[0][0], cur[-1][1], " ".join(c[2] for c in cur)))
        emit(cues, a); print(f"{len(cues)} cues (1:1 word mapping)"); return

    cues = []
    for t0, t1, text in spans:
        words = text.split()
        if not words:
            continue
        weights = [len(w) + 1 for w in words]
        total = sum(weights)
        acc = 0.0
        timed = []
        for w, wt in zip(words, weights):
            s = t0 + (t1 - t0) * acc / total
            acc += wt
            e = t0 + (t1 - t0) * acc / total
            timed.append((s, e, w))
        for i in range(0, len(timed), a.words):
            chunk = timed[i:i + a.words]
            cues.append((chunk[0][0], chunk[-1][1], " ".join(c[2] for c in chunk)))

    emit(cues, a)
    print(f"{len(cues)} cues, {len(spans)} sentences matched")


def fix_short(cues, min_dur=0.75):
    out = []
    for c in cues:
        if out and (c[1] - c[0]) < min_dur:
            p = out[-1]
            out[-1] = (p[0], max(p[1], c[1]), p[2] + " " + c[2])
        else:
            out.append(c)
    for i in range(len(out) - 1):
        s0, e0, t0 = out[i]
        if e0 - s0 < min_dur and out[i + 1][0] > s0:
            out[i] = (s0, min(out[i + 1][0], s0 + min_dur), t0)
    return out


def emit(cues, a):
    cues = fix_short(cues)
    out = [f"""[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 0
ScaledBorderAndShadow: yes

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: AR,{a.font},{a.size},&H00FFFFFF,&H000000FF,&H00000000,&H90000000,-1,0,0,0,100,100,0,0,1,4,2,2,70,70,{a.margin_v},1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text"""]
    for s, e, t in cues:
        t = t.replace("{", "(").replace("}", ")")
        out.append(f"Dialogue: 0,{ts(s)},{ts(e)},AR,,0,0,0,,{t}")
    open(a.ass_out, "w", encoding="utf-8").write("\n".join(out) + "\n")

if __name__ == "__main__":
    main()
