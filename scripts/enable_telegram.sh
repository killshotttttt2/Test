#!/bin/bash
# Enable Telegram by editing OpenClaw config

CONFIG_FILE="/root/.openclaw/openclaw.json"
BACKUP_FILE="/root/.openclaw/openclaw.json.backup"

# Backup original config
cp "$CONFIG_FILE" "$BACKUP_FILE"

# Use Python to enable Telegram (enabled: false -> true)
python3 << 'PYTHON_EOF'
import json
import sys

with open(sys.argv[1], 'r') as f:
    config = json.load(f)

# Enable telegram
if 'telegram' in config:
    config['telegram']['enabled'] = True
    config['telegram']['dmPolicy'] = 'open'
    config['telegram']['groupPolicy'] = 'allowlist'

with open(sys.argv[1], 'w') as f:
    json.dump(config, f, indent=2)

print("Telegram enabled successfully")
PYTHON_EOF

"$CONFIG_FILE" "$CONFIG_FILE"

echo "✅ Telegram enabled in OpenClaw config"
echo ""
echo "Next steps:"
echo "1. Test by sending: openclaw channels status"
echo "2. Test message: openclaw message 'Test from Discord to Telegram' --channel telegram"
echo "3. To make Telegram primary: Adjust delivery settings"
