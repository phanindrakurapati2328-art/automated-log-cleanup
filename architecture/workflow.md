# Automated Log Cleanup Workflow

This diagram shows the flow configured in this project.

```mermaid
flowchart TD
    A["Cron scheduler<br/>Daily at 02:00"] --> B["Run /root/bin/cleanup.sh"]
    B --> C["Search /var/log/escbash-app/"]
    C --> D["Match regular files named *.old"]
    D --> E["Delete matching old log files"]
    E --> F["Preserve app.log"]
    B --> G["Print timestamped status message"]
    G --> H["Append output to cleanup.log"]
    B -. "stderr is redirected too" .-> H
```

## Workflow explanation

1. **Schedule:** The root user's crontab is configured to start the script every day at 02:00.
2. **Execution:** Cron invokes `/root/bin/cleanup.sh`.
3. **Search:** The script uses `find` to inspect the target log directory, limited to its top level.
4. **Selection:** Only regular files matching `*.old` are selected.
5. **Cleanup:** Matching files are deleted. The active `app.log` does not match the pattern and is preserved.
6. **Logging:** The script prints a timestamped completion message. Cron's `>> cleanup.log 2>&1` configuration appends standard output and standard error to the same log file.

## Important verification note

The script was run manually and its output redirection was tested. The cron schedule was saved and checked with `crontab -l`; an actual scheduled 02:00 execution has not yet been independently observed.
