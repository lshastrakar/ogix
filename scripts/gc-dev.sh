#!/bin/bash

# 1. Kill existing Chrome Dev instances to avoid profile conflicts
echo "Closing existing Chrome Dev instances..."
pkill -f "Google Chrome Dev" || true

# 2. Define a custom data directory (Mandatory for 2026 security)
# This prevents the 404 error and protects your main profile.
DEBUG_PROFILE="$HOME/tmp/chrome_dev_debug"
mkdir -p "$DEBUG_PROFILE"

# 3. Detect OS and set path
if [[ "$OSTYPE" == "darwin"* ]]; then
    CHROME_PATH="/Applications/Google Chrome Dev.app/Contents/MacOS/Google Chrome Dev"
else
    CHROME_PATH="google-chrome-unstable" # Standard Linux name for Dev
fi

# 4. Launch Chrome with required 2026 flags
echo "Launching Chrome Dev on port 9222..."
"$CHROME_PATH" \
  --remote-debugging-port=9222 \
  --user-data-dir="$DEBUG_PROFILE" \
  --remote-allow-origins="*" \
  --no-first-run \
  --no-default-browser-check &

