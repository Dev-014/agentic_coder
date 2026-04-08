#!/bin/bash

set -e

# Resolve automation root (absolute, safe)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AUTOMATION_ROOT="$(dirname "$SCRIPT_DIR")"

PATCH_FILE="$AUTOMATION_ROOT/patches/$(basename $1)"
CONFIG_FILE="$SCRIPT_DIR/config.env"
LOG_FILE="$AUTOMATION_ROOT/logs/clawbot.log"

echo "=== ClawBot APPLIER started at $(date) ===" >> $LOG_FILE

if [ ! -f "$PATCH_FILE" ]; then
  echo "Patch file not found: $PATCH_FILE" >> "$LOG_FILE"
  exit 1
fi

if [ ! -f "$CONFIG_FILE" ]; then
  echo "Config file missing" >> "$LOG_FILE"
  exit 1
fi

# Load config
source "$CONFIG_FILE"

if [ -z "$BACKEND_JAVA_PATH" ]; then
  echo "BACKEND_JAVA_PATH not set in config" >> "$LOG_FILE"
  exit 1
fi

cd "$BACKEND_JAVA_PATH"

# Safety: must be git repo
if [ ! -d ".git" ]; then
  echo "Backend path is not a git repository" >> "$LOG_FILE"
  exit 1
fi

# Dry-run check
if ! git apply --check "$PATCH_FILE"; then
  echo "Patch failed dry-run check" >> "$LOG_FILE"
  exit 1
fi

echo "Patch dry-run successful" >> "$LOG_FILE"

# Apply patch
git apply "$PATCH_FILE"
git add .
git commit -m "ClawBot applied patch: $(basename "$PATCH_FILE")"

echo "Patch applied and committed successfully" >> "$LOG_FILE"
echo "=== ClawBot APPLIER finished at $(date) ===" >> "$LOG_FILE"

