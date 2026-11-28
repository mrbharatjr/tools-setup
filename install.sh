#!/usr/bin/env bash
# Bootstrap the full stack on a fresh Debian 13 (trixie) VPS.
# Safe to re-run (idempotent-ish). Never writes real secrets — it generates
# random ones for you (shown once) or lets you supply them via env vars.
set -euo pipefail

echo "======================================================"
echo " nanobot + Activepieces + Tunnels — bootstrap"
echo "======================================================"

# ---------- 1. Base packages ----------
echo "[1/6] Installing base packages..."
sudo apt update -y
sudo apt install -y git python3 python3-pip curl ca-certificates openssl docker.io docker-compose-v2 jq

sudo systemctl enable --now docker || true

# ---------- 2. cloudflared ----------
if [ ! -x /tmp/cloudflared ]; then
  echo "[2/6] Downloading cloudflared..."
  curl -L -o /tmp/cloudflared \
    https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64
  chmod +x /tmp/cloudflared
else
  echo "[2/6] cloudflared already present"
fi

# ---------- 3. Activepieces compose ----------
AP_DIR="$(cd "$(dirname "$0")" && pwd)/activepieces"
cd "$AP_DIR"
[ -f .env ] || cp .env.example .env

if grep -q "REPLACE_WITH_32_HEX_CHARS" .env; then
  echo "[3/6] Generating random Activepieces secrets..."
  ENC=$(openssl rand -hex 16)
  JWT=$(openssl rand -hex 16)
  PASS=$(openssl rand -hex 16)
  sed -i "s/^AP_ENCRYPTION_KEY=.*/AP_ENCRYPTION_KEY=$ENC/" .env
  sed -i "s/^AP_JWT_SECRET=.*/AP_JWT_SECRET=$JWT/" .env
  sed -i "s/^AP_POSTGRES_PASSWORD=.*/AP_POSTGRES_PASSWORD=$PASS/" .env
  sed -i "s/^AP_API_KEY=.*/AP_API_KEY=$(openssl rand -hex 24)/" .env
  echo "  Generated encryption key, JWT secret, DB password (stored in .env)"
fi

echo "[4/6] Starting Activepieces containers..."
docker compose up -d
for i in $(seq 1 30); do
  if curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/ | grep -q 200; then
    echo "  Activepieces is UP on :8080"
    break
  fi
  sleep 2
done

# ---------- 4. Watchdogs ----------
SCRIPTS="$(cd "$(dirname "$0")" && pwd)/scripts"
echo "[5/6] Tunnel watchdogs are available at:"
ls -1 "$SCRIPTS/"*.sh

# ---------- 5. Final summary ----------
echo "[6/6] Done."
echo "------------------------------------------------------"
echo " NEXT STEPS (manual, must do):"
echo " 1. Web UI tunnel:  setsid nohup $SCRIPTS/tunnel-watchdog-webui.sh >/tmp/wd-webui.log 2>&1 &"
echo " 2. Activepieces:   setsid nohup $SCRIPTS/tunnel-watchdog-activepieces.sh >/tmp/wd-ap.log 2>&1 &"
echo " 3. Read docs/SETUP_GUIDE.md for nanobot install, Telegram pairing, MCP OAuth, TTS."
echo " 4. After starting the Activepieces tunnel, approve the MCP OAuth in the Web UI."
echo "------------------------------------------------------"
