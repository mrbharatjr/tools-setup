# How to Run — Tools Setup (fresh VPS)

Straightforward, plain-language steps to bring everything up on a new VPS.

## Step 1 — Get the repo
```bash
git clone https://github.com/mrbharatjr/tools-setup.git
cd tools-setup
```

## Step 2 — One-command bootstrap
```bash
bash install.sh
```
This automatically:
- Installs base packages (git, python3, Docker, etc.)
- Downloads the `cloudflared` binary
- Prepares Activepieces `docker-compose.yml` + `.env` (generates random secrets for you)
- Starts the Activepieces containers (`docker compose up -d`)
- Verifies the app comes up on `:8080`

## Step 3 — Start public tunnels (manual)
```bash
setsid nohup scripts/tunnel-watchdog-webui.sh >/tmp/wd-webui.log 2>&1 &
setsid nohup scripts/tunnel-watchdog-activepieces.sh >/tmp/wd-ap.log 2>&1 &
```

## Step 4 — Things the machine cannot do (your part)
- Install the nanobot gateway and create `config.json`
- Add your Telegram bot token
- Approve the Activepieces MCP OAuth via the Web UI
- Install TTS (`pip install gTTS`)

## Full guide
`docs/SETUP_GUIDE.md` has the detailed step-by-step for everything.

## Bottom line
`install.sh` handles the machine part; the rest (bot token, OAuth approval) is manual because it needs login to your accounts.
