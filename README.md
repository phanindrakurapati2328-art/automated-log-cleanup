# Automated Log Cleanup with Bash and Cron

## Project Overview

This project automates the removal of old rotated application log files on a Linux server. A Bash script searches a designated application log directory for files ending in `.old`, deletes those files, and prints a timestamped completion message. Cron is configured to run the script every day at 2:00 AM and append its output and errors to a dedicated cleanup log.

The goal is to reduce manual log maintenance while preserving the active application log.

## Problem Statement

The application server's log directory can accumulate old rotated logs over time. If they are not removed, they consume disk space and may contribute to disk-capacity issues. Manual cleanup is easy to forget, so the task is automated with Bash and Cron.

## Objectives

- Remove only old rotated log files matching `*.old`.
- Preserve the active `app.log`.
- Run cleanup automatically every day at 2:00 AM.
- Record script output and errors in `cleanup.log`.
- Verify the script and scheduled configuration.

## Environment

- Linux (implemented and tested in an Ubuntu environment running through WSL)
- Bash
- Cron
- Root privileges for the target `/var/log` and `/root/bin` paths

## Project Files

```text
automated-log-cleanup/
├── README.md
├── cleanup.sh
├── cron-job.txt
├── architecture/
│   └── workflow.md
└── docs/
    └── testing.md
```

- `cleanup.sh`: Bash script that removes matching old log files and prints a timestamped status line.
- `cron-job.txt`: Cron schedule and output-redirection configuration.
- `README.md`: Project explanation, setup, and validation steps.

## Project Documentation

Use these supporting documents to explore the implementation:

- [Workflow architecture](./architecture/workflow.md): visual flow of the Cron-triggered cleanup process.
- [Testing and validation](./docs/testing.md): test cases, commands, observed results, and the remaining scheduled-run verification.


On the Linux machine, the script is installed at `/root/bin/cleanup.sh`. In this repository, it is stored at the project root for version control.

## Log Directory Setup

The target directory is:

```text
/var/log/escbash-app/
```

The test setup used these files:

```text
app.log
app.log.1.old
app.log.2.old
app.log.3.old
```

The active `app.log` must remain after cleanup. Files ending in `.old` are the cleanup targets.

## Bash Script

The script in [cleanup.sh](./cleanup.sh):

```bash
#!/bin/bash

LOG_DIR="/var/log/escbash-app/"

find "$LOG_DIR" -maxdepth 1 -type f -name "*.old" -delete

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Log cleanup completed"
```

### How it works

1. `#!/bin/bash` runs the script using Bash.
2. `LOG_DIR` stores the directory to scan.
3. `find "$LOG_DIR"` searches inside that directory.
4. `-maxdepth 1` limits the search to the directory itself, not its subdirectories.
5. `-type f` matches regular files.
6. `-name "*.old"` selects files whose names end in `.old`.
7. `-delete` deletes the matching files.
8. `date '+%Y-%m-%d %H:%M:%S'` creates a consistently formatted timestamp for the completion message.

The script does not match `app.log`, so the active log is preserved.

## Cron Schedule

The configuration in [cron-job.txt](./cron-job.txt):

```cron
0 2 * * * /root/bin/cleanup.sh >> /var/log/escbash-app/cleanup.log 2>&1
```

This schedules the script to run every day at 2:00 AM according to the Linux host's local time.

| Cron field | Value | Meaning |
|---|---:|---|
| Minute | `0` | At minute zero |
| Hour | `2` | At 2 AM |
| Day of month | `*` | Every day of the month |
| Month | `*` | Every month |
| Day of week | `*` | Every day of the week |

### Output redirection

- `>>` appends standard output to `cleanup.log` rather than replacing existing content.
- `2>&1` redirects standard error to the same destination as standard output.

The cleanup log is created separately with:

```bash
touch /var/log/escbash-app/cleanup.log
```

## Implementation and Validation

The following commands were used during implementation and testing.

### 1. Create the directory and sample logs

```bash
mkdir -p /var/log/escbash-app
echo "service started" > /var/log/escbash-app/app.log
echo "old entries" > /var/log/escbash-app/app.log.1.old
echo "old entries" > /var/log/escbash-app/app.log.2.old
echo "old entries" > /var/log/escbash-app/app.log.3.old
```

### 2. Install and make the script executable

```bash
mkdir -p /root/bin
chmod +x /root/bin/cleanup.sh
```

### 3. Check Bash syntax

```bash
bash -n /root/bin/cleanup.sh
```

No output from this command indicates that Bash did not report a syntax error.

### 4. Run the script manually

```bash
/root/bin/cleanup.sh
```

### 5. Verify the files

```bash
ls -lh /var/log/escbash-app/
cat /var/log/escbash-app/app.log
find /var/log/escbash-app/ -maxdepth 1 -type f -name "*.old"
```

Expected result after cleanup:
- `app.log` remains.
- No files matching `*.old` remain in the target directory.
- The active log still contains its original content.

### 6. Verify Cron configuration and service

```bash
crontab -l
systemctl status cron
```

The crontab should show the daily 2:00 AM entry, and the Cron service should be active.

### 7. Test output logging manually

```bash
/root/bin/cleanup.sh >> /var/log/escbash-app/cleanup.log 2>&1
tail -n 2 /var/log/escbash-app/cleanup.log
```

A successful test prints a timestamped line similar to:

```text
[2026-12-03 11:29:51] Log cleanup completed
```

## Test Results

The implementation was manually tested in Ubuntu:

- Bash syntax check completed without reporting an error.
- The cleanup script removed the matching `.old` files.
- The active `app.log` was preserved.
- The script printed a timestamped completion message.
- The cron entry was saved and verified using `crontab -l`.
- The Cron service was checked and reported active.
- Manual output redirection to `cleanup.log` was tested, and timestamped entries were observed.

**Scheduling note:** The cron entry is configured for daily execution at 2:00 AM. The manual run and manual log-redirection test were verified; an actual execution by Cron at the scheduled time has not yet been independently observed.

## Troubleshooting Notes

- **Permission denied:** Confirm the script is executable with `chmod +x /root/bin/cleanup.sh` and that it is run with permissions to access the target directory.
- **Script does not run:** Check its syntax with `bash -n /root/bin/cleanup.sh`.
- **No files are deleted:** Confirm the directory path and check whether files actually match the `*.old` pattern.
- **Cron entry is missing:** Run `crontab -l` for the account that owns the scheduled job. This project configures the root user's crontab.
- **No scheduled output appears:** Check that the Cron service is active and inspect `/var/log/escbash-app/cleanup.log` after the scheduled time.
- **Output is overwritten:** Use `>>` to append rather than `>` to overwrite.

## Skills Demonstrated

- Linux filesystem and log-directory management
- Bash scripting
- File discovery with `find`
- Linux file permissions
- Cron scheduling
- Standard output and standard error redirection
- Basic script validation and troubleshooting

## Possible Improvements

For a production deployment, this script could be extended with configurable retention periods, safer error handling, disk-usage monitoring, and alerting. Those enhancements are not part of the current implementation.
