---
name: webui-tunnel
description: Expose the nanobot Web UI (port 8765) through a fast public cloudflared tunnel and authenticate remote WebSocket clients with a token. Use when the user asks for a Web UI link, the tunnel is down/slow, or a remote client cannot connect.
---

# Web UI Tunnel + WebSocket Auth

## When to use

- User wants a public nanobot Web UI URL.
- Tunnel is down, slow, or failing.
- A remote WebSocket client needs authentication.

## Steps

1. Check the local UI: `curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8765` (expect 200).
2. Start `/tmp/cloudflared tunnel --url http://localhost:8765 --no-autoupdate` as a managed `exec_session`, never as a background process (background sessions may be killed and QUIC may time out). If missing, download the binary to `/tmp/cloudflared` and `chmod +x` it.
3. Take the `https://<random>.trycloudflare.com` URL from session output. Verify it with `curl -s -o /dev/null -w "%{http_code} %{time_total}\n" https://<url>/` (expect 200, ideally under 1s).
4. For remote WebSocket auth, read `tokenIssueSecret` from `~/.nanobot/config.json` locally and request a token: `curl -H "Authorization: Bearer <tokenIssueSecret>" https://<url>/auth/token`. Connect to `wss://<url>/?client_id=<id>&token=<token>`. Tokens are single-use and expire after 300s; request a fresh token for each connection. Do not include the secret in user-facing messages.
5. Share the verified URL and keep track of the managed session id if a restart may be needed.

## Notes

- Avoid localhost.run; its free tier has throttled the Web UI severely.
- `/webui/bootstrap` is localhost-only (403 through the tunnel); use `/auth/token`.
- Current WebSocket settings: host `127.0.0.1`, port `8765`, path `/`, token issue path `/auth/token`, token required, `allowFrom: ["*"]`, streaming enabled.
- Changes to `channels.websocket` in `~/.nanobot/config.json` require restarting the gateway; its config watcher only invalidates the LLM runtime.

## Output format

Report the tunnel URL, HTTP status and load time, token status when relevant, and the gateway restart action if configuration was changed.

## Example

```
$ curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8765
200
$ /tmp/cloudflared tunnel --url http://localhost:8765 --no-autoupdate
... https://<random>.trycloudflare.com
$ curl -s -o /dev/null -w "%{http_code} %{time_total}\n" https://<random>.trycloudflare.com/
200 0.45
```
