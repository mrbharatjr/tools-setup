#!/usr/bin/env python3
"""TTS helper for nanobot — text ko Hindi female-voice MP3 mein badalta hai.

Usage:
    ./tts.py "कुछ भी हिंदी में"          # output: workspace/tts-output/auto_<timestamp>.mp3
    echo "text" | ./tts.py                # stdin se bhi chalta hai
    TTS_OUT=/tmp/x.mp3 ./tts.py "text"    # custom output path
Output (last line) = MP3 file path. Failure = exit 1 + TTS_FAIL on stderr.
"""
import os
import sys
import datetime

from gtts import gTTS

OUT_DIR = "/data/home/.nanobot/workspace/tts-output"


def main() -> int:
    if len(sys.argv) > 1:
        text = " ".join(sys.argv[1:]).strip()
    else:
        text = sys.stdin.read().strip()

    if not text:
        print("TTS_FAIL: empty text", file=sys.stderr)
        return 1

    out = os.environ.get("TTS_OUT") or os.path.join(
        OUT_DIR, "auto_%s.mp3" % datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
    )
    os.makedirs(os.path.dirname(out), exist_ok=True)

    try:
        gTTS(text=text, lang="hi").save(out)
    except Exception as e:  # network / google errors
        print("TTS_FAIL: %s" % e, file=sys.stderr)
        return 1

    print(out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
