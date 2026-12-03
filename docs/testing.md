# Testing and Validation

This document records the checks performed for the Automated Log Cleanup project.

## Test environment

- Operating environment: Ubuntu running through WSL
- Shell: Bash
- Scheduled account: root
- Target directory: `/var/log/escbash-app/`
- Script location on the Linux environment: `/root/bin/cleanup.sh`

## Test cases

| ID | Test | Command or action | Expected result | Recorded result |
|---|---|---|---|---|
| TC-01 | Script syntax | `bash -n /root/bin/cleanup.sh` | No syntax error is reported | Passed; command returned without a syntax error |
| TC-02 | Script permissions | `ls -l /root/bin/cleanup.sh` | Execute permission is present | Passed; executable permission was observed |
| TC-03 | Remove rotated logs | Run `/root/bin/cleanup.sh` with sample `.old` files present | Matching `.old` files are deleted | Passed; the old sample files were removed |
| TC-04 | Preserve active log | `cat /var/log/escbash-app/app.log` | Active log remains and contains its original content | Passed; `service started` remained |
| TC-05 | Cron configuration | `crontab -l` | Daily 02:00 schedule is listed | Passed; configured entry was displayed |
| TC-06 | Cron service status | `systemctl status cron` | Cron service is active | Passed; service was reported active |
| TC-07 | Output redirection | Run script with `>> cleanup.log 2>&1`, then inspect with `tail` | Timestamped output is appended to cleanup.log | Passed; timestamped completion lines were observed |

## Commands used

### Syntax validation

```bash
bash -n /root/bin/cleanup.sh
```

### Check executable permissions

```bash
ls -l /root/bin/cleanup.sh
```

### Run cleanup manually

```bash
/root/bin/cleanup.sh
```

### Verify that old files are gone

```bash
find /var/log/escbash-app/ -maxdepth 1 -type f -name "*.old"
```

Expected: no matching file paths are printed after a successful cleanup.

### Verify that the active log remains

```bash
cat /var/log/escbash-app/app.log
```

Recorded content:

```text
service started
```

### Verify Cron configuration

```bash
crontab -l
```

Expected entry:

```cron
0 2 * * * /root/bin/cleanup.sh >> /var/log/escbash-app/cleanup.log 2>&1
```

### Verify Cron service

```bash
systemctl status cron
```

The service was reported active during the implementation checks.

### Verify output logging

```bash
/root/bin/cleanup.sh >> /var/log/escbash-app/cleanup.log 2>&1
tail -n 2 /var/log/escbash-app/cleanup.log
```

A successful manual logging test produced timestamped output similar to:

```text
[2026-12-03 11:26:21] Log cleanup completed
[2026-12-03 11:29:51] Log cleanup completed
```

## Scheduling verification limitation

The cron expression was saved in the root user's crontab and verified using `crontab -l`. The Cron service was also checked and reported active.

The script was manually executed, and manual output redirection to `cleanup.log` was tested successfully. An actual execution initiated by Cron at the scheduled 02:00 time has not yet been independently observed. Therefore, the scheduled execution itself is configured but not yet marked as end-to-end verified.

## Result summary

The manual functional checks passed:

- Bash syntax validation
- Executable permission check
- Deletion of files matching `*.old`
- Preservation of `app.log`
- Cron entry verification
- Cron service status check
- Manual output and error redirection test

