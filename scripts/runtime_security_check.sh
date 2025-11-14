#!/usr/bin/env bash
# Simulate runtime security checks for a running container
set -euo pipefail

REPORT_DIR="reports"
REPORT_FILE="$REPORT_DIR/runtime_check.txt"
mkdir -p "$REPORT_DIR"
: > "$REPORT_FILE"

# Check if running as root user
if [ "$(id -u)" -eq 0 ]; then
  echo "FAIL: container is running as root user" >> "$REPORT_FILE"
fi

# Check for capabilities in /proc/self/status (very basic check for privileged containers)
if grep -qi "cap_sys_admin" /proc/self/status 2>/dev/null; then
  echo "FAIL: container appears to have broad kernel capabilities (possible privileged container)" >> "$REPORT_FILE"
fi

# Check if file system is read-only (mount point '/'): simple heuristic
if mount | grep -E " / " | grep -q "\(ro"; then
  : # filesystem is read-only; OK
else
  echo "WARN: root filesystem is not mounted read-only" >> "$REPORT_FILE"
fi

# Scan environment variables for potential secrets
for envvar in $(env); do
  if echo "$envvar" | grep -Eiq '(SECRET|PASSWORD|TOKEN)='; then
    echo "WARN: possible secret found in environment: $envvar" >> "$REPORT_FILE"
  fi
done

echo "Runtime security checks completed" >> "$REPORT_FILE"
