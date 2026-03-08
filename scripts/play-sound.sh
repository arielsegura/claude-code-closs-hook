#!/usr/bin/env bash
set -euo pipefail

EVENT="${1:-}"
[[ -z "$EVENT" ]] && exit 0

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ROOT="$(dirname "$SCRIPT_DIR")"
CONFIG="${PLUGIN_ROOT}/config/sound-map.json"
[[ ! -f "$CONFIG" ]] && exit 0

TIMESTAMP_FILE="/tmp/closs-prompt-ts"

# Read _min_seconds from config (default 0 = always play)
MIN_SECONDS=$(python3 -c "
import json
try:
    data = json.load(open('${CONFIG}'))
    print(int(data.get('_min_seconds', 0)))
except Exception:
    print(0)
")

# On UserPromptSubmit: record the timestamp
if [[ "$EVENT" == "UserPromptSubmit" ]]; then
  date +%s > "$TIMESTAMP_FILE"
fi

# For non-UserPromptSubmit events: check elapsed time against threshold
if [[ "$EVENT" != "UserPromptSubmit" && "$MIN_SECONDS" -gt 0 ]]; then
  if [[ -f "$TIMESTAMP_FILE" ]]; then
    PROMPT_TS=$(cat "$TIMESTAMP_FILE")
    NOW=$(date +%s)
    ELAPSED=$(( NOW - PROMPT_TS ))
    if [[ "$ELAPSED" -lt "$MIN_SECONDS" ]]; then
      exit 0
    fi
  else
    # No timestamp recorded yet — skip sound
    exit 0
  fi
fi

SOUND_FILE=$(python3 -c "
import json, sys
try:
    data = json.load(open('${CONFIG}'))
    print(data.get('${EVENT}', ''))
except Exception:
    print('')
")
[[ -z "$SOUND_FILE" ]] && exit 0

SOUND_PATH="${PLUGIN_ROOT}/sounds/${SOUND_FILE}"
[[ ! -f "$SOUND_PATH" ]] && exit 0

if command -v afplay &>/dev/null; then
  afplay "$SOUND_PATH" &>/dev/null &
  disown $!
elif command -v mpg123 &>/dev/null; then
  mpg123 --quiet "$SOUND_PATH" &>/dev/null &
  disown $!
fi
exit 0
