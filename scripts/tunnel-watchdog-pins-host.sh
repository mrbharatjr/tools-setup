#!/bin/bash
# Serve the Pinterest pin PNGs from a local static dir over a public cloudflared quick tunnel.
# Mirrors the activepieces tunnel pattern (setsid nohup, restart on failure).
set -u

TUNNEL_DIR="$(cd "$(dirname "$0")" && pwd)"
LOG="$TUNNEL_DIR/cloudflared.log"
URL_FILE="$TUNNEL_DIR/url.txt"
PNG_DIR="/data/home/.nanobot/workspace/ai-digital-income/pinterest-marketing/pins/images-png"
PORT=8899

cleanup_dead() {
  # restart the http server if it is gone
  if ! ss -tlnp 2>/dev/null | grep -q ":${PORT} "; then
    echo "[$(date -Is)] restarting http server on ${PORT}" >> "$LOG"
    ( setsid nohup python3 -m http.server "$PORT" --bind 127.0.0.1 --directory "$PNG_DIR" >> "$LOG" 2>&1 & )
    sleep 1
  fi
}

ensure_tunnel() {
  if ! ss -tlnp 2>/dev/null | grep -q ":8080 "; then :; fi
  local alive
  alive=$(pgrep -f "cloudflared tunnel.*--url http://127.0.0.1:${PORT}" || true)
  if [ -z "$alive" ]; then
    echo "[$(date -Is)] restarting cloudflared tunnel for ${PORT}" >> "$LOG"
    ( setsid nohup /tmp/cloudflared tunnel --no-autoupdate --url "http://127.0.0.1:${PORT}" >> "$LOG" 2>&1 & )
  fi
  if [ -s "$URL_FILE" ]; then
    tail -50 "$LOG" | grep -oE 'https://[a-z0-9-]+\.trycloudflare\.com' | tail -1 > "$URL_FILE"
  fi
}

while true; do
  cleanup_dead
  ensure_tunnel
  sleep 20
done
