# Fresh VPS Setup Guide — nanobot + Activepieces + Tunnels + TTS + MCP

This guide reproducibly installs the full stack used by Bharat's `nanobot` setup on a **new Debian 13 (trixie) VPS**. It mirrors exactly how the working server is configured.

Works for: Debian GNU/Linux 13, x86_64, Python 3.13, systemd (user), Docker Compose.

---

## 0. Overview of components
| Component | What it does | Local port |
|---|---|---|
| nanobot gateway | The AI agent brain (Telegram + WebSocket) | 18790 (gateway), 8765 (Web UI) |
| Activepieces | Workflow automation (Docker: app/worker/postgres/redis) | 8080 |
| cloudflared | Public HTTP tunnels (Web UI, Activepieces, PNG host) | — (quick tunnels) |
| gTTS | Hindi voice (MP3) for Telegram replies | — |
| GitHub CLI (gh) | Sync projects to GitHub | — |
| MCP (Activepieces) | Lets the agent drive Activepieces flows | via tunnel |

> Security note: All values that look like secrets here are **placeholders**. Never commit real secrets. Generate your own with `openssl rand -hex 16`.

---

## 1. Base packages
```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y git python3 python3-pip curl ca-certificates openssl docker.io docker-compose-v2
sudo systemctl enable --now docker
# cloudflared binary (quick tunnel)
curl -L -o /tmp/cloudflared https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64
chmod +x /tmp/cloudflared
```
Note: account-less "quick tunnels" (`trycloudflare.com`) have **no uptime guarantee**. For production, use a named tunnel with a fixed hostname instead (needs a Cloudflare account + domain).

---

## 2. Install nanobot gateway
Follow the official nanobot install (Python 3.13 venv). The gateway binary/package ships the built-in skills (my, cron, github, memory, etc.).

Key workspace layout (used throughout this repo):
```
/home/YOURUSER/.nanobot/workspace/   # agent workspace
/home/YOURUSER/.nanobot/config.json   # gateway config
/home/YOURUSER/.nanobot/pairing.json  # Telegram pairing
```

---

## 3. Telegram pairing
Create a bot with @BotFather, get the token, put it in `config.json` under `channels.telegram.token`. Pair a user so they can talk to the bot (the `pairing.json` holds approved user IDs and display names).

---

## 4. Activepieces (self-hosted) via Docker Compose
1. Copy `activepieces/.env.example` → `activepieces/.env` and fill in secrets:
   ```bash
   openssl rand -hex 16   # for AP_ENCRYPTION_KEY and AP_JWT_SECRET
   ```
2. `cd activepieces && docker compose up -d`
3. Verify: `curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8080/` → `200`
4. Backup script: run `./backup.sh` (dumps Postgres + config to `backups/<timestamp>/`).

---

## 5. Public tunnels (cloudflared)
Three separate quick tunnels, each with a watchdog:
- **Web UI** → `http://127.0.0.1:8765` (see `scripts/tunnel-watchdog-webui.sh`)
- **Activepieces** → `http://localhost:8080` (see `scripts/tunnel-watchdog-activepieces.sh`)
- **PNG host** (static files) → any free port, e.g. `8899` (see `scripts/tunnel-watchdog-pins-host.sh`)

The Activepieces watchdog **auto-updates** `AP_FRONTEND_URL` in `.env` and `mcpServers.activepieces.url` in `config.json` when the tunnel URL changes, then restarts `app` + the gateway. (It still requires a one-time MCP OAuth re-approval after a URL change — see §7.)

---

## 6. TTS (Hindi voice)
- Install: `pip install gTTS --break-system-packages` (binary lands at `/home/YOURUSER/.local/bin/gtts-cli`).
- Helper script: `skills/tts/tts.py` → `python3 skills/tts/tts.py "text"` writes an MP3 and prints its path.
- Rule: on Telegram replies, attach the Hindi voice MP3 via the `message` tool's `media`; if TTS fails, send text-only.

---

## 7. MCP: connect Activepieces to nanobot
1. Put `tools.mcpServers.activepieces` in `config.json`:
   ```json
   "activepieces": {
     "type": "streamableHttp",
     "auth": "oauth",
     "url": "https://<your-ap-tunnel>.trycloudflare.com/mcp/platform"
   }
   ```
2. Restart the gateway (`systemctl --user restart nanobot-gateway`).
3. **One-time user step**: open the Web UI → Apps → MCP → activepieces → **Connect** → sign in to Activepieces → select project → approve.
   This re-binds OAuth to the current tunnel URL. It must be repeated if the tunnel URL changes.

---

## 8. GitHub sync
- Install `gh` and authenticate: `gh auth login` (or use a fine-grained PAT with `repo` scope via `gh auth login --with-token`).
- Create a repo, add a remote, push. This repo's structure is the reference for how projects are organized.

---

## 9. Verifying the whole stack
```bash
curl -s -o /dev/null -w "AP %{http_code}\n" http://localhost:8080/
curl -s -o /dev/null -w "UI %{http_code}\n" http://localhost:8765/
# public tunnels should return 200 / 405 (streamable-http) from their URLs
```
Health summary to expect:
- Activepieces API → 200
- Docker containers: app/worker healthy, postgres/redis up
- Web UI → 200
- MCP tunnel → 405 on GET (correct for streamable-http; expects POST)

---

## 10. Backup & restore
- Activepieces: `activepieces/backup.sh` produces a DB dump + `.env` + compose snapshot. Restore by recreating volumes and importing the dump.
- nanobot config: keep a copy of `config.json` + `pairing.json` off-server (e.g. private GitHub).
- Workspace: the agent's project files are synced to GitHub (public/private per project).

---

## 11. Hardening reminders
- Keep `.env`, `config.json`, `pairing.json`, `auth/mcp.json` **out of git**.
- Rotate bot/API tokens if ever leaked.
- Prefer a named Cloudflare tunnel over quick tunnels for anything you depend on.
