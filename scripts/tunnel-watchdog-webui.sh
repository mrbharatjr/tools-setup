#!/bin/bash
# Keeps a cloudflared quick tunnel to the nanobot Web UI (8765) alive.
# Writes the current public URL to webui-url.txt
DIR="/data/home/.nanobot/workspace/tunnel"
LOG="$DIR/cloudflared.log"
URLFILE="$DIR/webui-url.txt"
BIN="/tmp/cloudflared"

[ -x "$BIN" ] || { echo "cloudflared binary missing at $BIN" >&2; exit 1; }

while true; do
  : > "$LOG"
  "$BIN" tunnel --no-autoupdate --url http://127.0.0.1:8765 --protocol http2 >> "$LOG" 2>&1 &
  PID=$!
  # wait for URL to appear
  for i in $(seq 1 60); do
    U=$(grep -oE 'https://[a-z0-9-]+\.trycloudflare\.com' "$LOG" | head -1)
    [ -n "$U" ] && { echo "$U" > "$URLFILE"; echo "$(date -Is) url=$U" >> "$DIR/history.log"; break; }
    sleep 1
  done
  wait $PID
  echo "$(date -Is) tunnel exited, restarting in 5s" >> "$DIR/history.log"
  sleep 5
done
