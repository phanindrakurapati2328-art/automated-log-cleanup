
#!/bin/bash

LOG_DIR="/var/log/escbash-app/"

find "$LOG_DIR" -maxdepth 1 -type f -name "*.old" -delete

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Log cleanup completed"
