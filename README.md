# Tools Setup

A reusable **setup kit** for spinning up the full nanobot stack on a fresh VPS — the exact stack used for Bharat's server.

## What's inside
- `docs/SETUP_GUIDE.md` — step-by-step fresh-VPS guide (nanobot, Activepieces, tunnels, TTS, MCP, GitHub).
- `scripts/` — cloudflared tunnel watchdogs (Web UI, Activepieces, PNG host) + Activepieces backup.
- `activepieces/` — `docker-compose.yml` + `.env.example` + `backup.sh`.
- `skills/` — TTS helper (`tts.py`) and Web UI tunnel skill.
- `agent-files/` — SOUL/USER/AGENTS/HEARTBEAT/MEMORY templates (placeholder/example; sanitized, no secrets).
- `prompts/` — prompt-override docs.

## Important
- **No real secrets/tokens live in this repo.** All values in templates are placeholders — generate your own.
- Quick tunnels are fine for experiments; use a named Cloudflare tunnel for anything you rely on.
- After an Activepieces tunnel URL change, a one-time MCP OAuth re-approval is required (see guide §7).

## Quick start
Read `docs/SETUP_GUIDE.md` first. Copy templates into the target workspace, fill secrets, then bring services up per the guide.
