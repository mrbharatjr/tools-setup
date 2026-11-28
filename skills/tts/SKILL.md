# TTS (Text-to-Speech) Skill

Hindi voice (MP3) बनाने के लिए gTTS use करें। Bharat के लिए Hindi female-voice output बनता है।

## कब use करें
- जब user बोली/आवाज़ (voice) माँगे।
- जब Telegram या किसी channel पर voice message भेजना हो।
- जब app/Web UI के लिए audio clip बनानी हो।

## कैसे use करें

### 1. MP3 बनाएँ
```bash
/data/home/.local/bin/gtts-cli --lang hi "नमस्ते Bharat, मैं आपका सहायक हूँ।" --output /tmp/out.mp3
```
(नोट: `gtts-cli` `/data/home/.local/bin/` में है, PATH में नहीं — पूरा path use करें।)
या Python में:
```python
from gtts import gTTS
gTTS(text="नमस्ते Bharat", lang="hi").save("/tmp/out.mp3")
```

- Hindi के लिए `--lang hi` (female voice default)।
- English के लिए `--lang en`.
- अगर फिर भी न चले: `pip install gTTS --break-system-packages` (install होने पर binary `/data/home/.local/bin/gtts-cli` पर आता है)।

### 2. Voice भेजें (Telegram या channel पर)
- पहले MP3 बनाएँ (ऊपर की तरह)।
- फिर `message` tool से `media` में MP3 path भेजें (channel `telegram` जब चाहिए)।

### 3. Output फाइलें
- अस्थायी: `/tmp/`
- Permanent save: `workspace/tts-output/` में (नाम साफ़ रखें, e.g. `meri_awaaz.mp3`)

## नोट
- गTTS को internet चाहिए; अगर नेटवर्क fail हो तो error आएगा — उस स्थिति में बताएँ।
- पहले से बनी फाइल: `workspace/meri_awaaz.mp3` (Hindi female voice)।
- Demo: `workspace/tts-output/` में test clips सुरक्षित रहती हैं।

## Auto-voice नियम (Telegram)
- Bharat की पसंद (Nov 27): Telegram पर हर जवाब के साथ Hindi voice भी जाए। नियम `USER.md` → “Voice replies (Telegram)” में है।
- Helper script: `skills/tts/tts.py` (usage: `python3 skills/tts/tts.py "text"` → output path stdout; `TTS_OUT` से custom path)।
