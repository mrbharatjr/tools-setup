#!/bin/bash
# Activepieces tunnel watchdog
# Keeps a single cloudflared quick tunnel to Activepieces (localhost:8080) alive.
# When the tunnel URL changes, updates both Activepieces .env (AP_FRONTEND_URL)
# and Nanobot config.json (mcpServers.activepieces.url) and restarts services.
BIN="/tmp/cloudflared"
TUNNEL_DIR="/data/home/.nanobot/workspace/tunnel/activepieces"
LOG="$TUNNEL_DIR/cloudflared.log"
URLFILE="$TUNNEL_DIR/activepieces-url.txt"
HISTORY="$TUNNEL_DIR/history.log"
AP_DIR="/data/home/.nanobot/workspace/activepieces"
AP_ENV="$AP_DIR/.env"
NB_CONFIG="/data/home/.nanobot/config.json"

[ -x "$BIN" ] || { echo "cloudflared binary missing" >&2; exit 1; }

apply_config() {
  local url="$1"
  # Update Activepieces .env AP_FRONTEND_URL
  if [ -f "$AP_ENV" ] && grep -q "^AP_FRONTEND_URL=" "$AP_ENV"; then
    sed -i "s|^AP_FRONTEND_URL=.*|AP_FRONTEND_URL=${url}|" "$AP_ENV"
    echo "$(date -Is) updated AP_FRONTEND_URL -> $url" >> "$HISTORY"
  fi
  # Update Nanobot config.json mcpServers.activepieces.url
  if [ -f "$NB_CONFIG" ]; then
    local mcp_url="${url}/mcp/platform"
    python3 -c "
import json,sys
p='$NB_CONFIG'
d=json.load(open(p))
ap=d['tools']['mcpServers'].get('activepieces')
if ap is None:
    d['tools']['mcpServers']['activepieces']={'type':'streamableHttp','auth':'oauth'}
    ap=d['tools']['mcpServers']['activepieces']
ap['url']='$mcp_url'
ap['type']='streamableHttp'
ap['auth']='oauth'
json.dump(d,open(p,'w'),indent=2,ensure_ascii=False)
print('mcp url updated')
" >> "$HISTORY" 2>&1
  fi
  # Restart Activepieces app and nanobot gateway to pick up new config
  (cd "$AP_DIR" && docker compose restart app) >> "$HISTORY" 2>&1
  export XDG_RUNTIME_DIR=/run/user/1000
  export DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/1000/bus"
  systemctl --user restart nanobot-gateway >> "$HISTORY" 2>&1
  echo "$(date -Is) services restarted after url change" >> "$HISTORY"
}

while true; do
  : > "$LOG"
  "$BIN" tunnel --no-autoupdate --url http://localhost:8080 >> "$LOG" 2>&1 &
  PID=$!
  CURRENT_URL=""
  [ -f "$URLFILE" ] && CURRENT_URL=$(cat "$URLFILE" 2>/dev/null)
  # wait for URL to appear
  for i in $(seq 1 60); do
    U=$(grep -oE 'https://[a-z0-9-]+\.trycloudflare\.com' "$LOG" | head -1)
    if [ -n "$U" ]; then
      echo "$U" > "$URLFILE"
      if [ "$U" != "$CURRENT_URL" ]; then
        echo "$(date -Is) url changed: $CURRENT_URL -> $U" >> "$HISTORY"
        apply_config "$U"
      else
        echo "$(date -Is) url stable: $U" >> "$HISTORY"
      fi
      break
    fi
    sleep 1
  done
  wait $PID
  echo "$(date -Is) tunnel exited, restarting in 5s" >> "$HISTORY"
  sleep 5
done
