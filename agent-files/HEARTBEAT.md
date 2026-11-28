# Heartbeat Tasks

<!--
This file is checked periodically by your nanobot agent. When nanobot gateway starts with gateway.heartbeat.enabled=true, it automatically registers a protected heartbeat cron job that reads this file.

Use this file for background checks with flexible timing that should stay quiet unless there is something useful to report. For a specified time or interval, including recurring reminders such as "every day at 8am", use the cron tool instead. Heartbeat does not guarantee that schedule. Regular cron jobs normally deliver each run's result back to their saved chat/session.

If this file has no tasks (only headers and comments), the agent will skip it. Completed tasks should be deleted, not kept - heartbeat only reads "Active Tasks".
-->

## Active Tasks

<!-- Add your periodic tasks below this line -->

- Web UI tunnel watchdog: run `pgrep -f "watchdog.sh" >/dev/null || (cd /data/home/.nanobot/workspace/tunnel && setsid nohup ./watchdog.sh > watchdog.out 2>&1 < /dev/null &)`. Then check `curl -s -o /dev/null -w "%{http_code}" $(cat /data/home/.nanobot/workspace/tunnel/webui-url.txt)/` — if it is not 200, wait 15s and retry once. Stay silent when the tunnel is healthy; report only if it was restarted or is still failing, including the current URL.

