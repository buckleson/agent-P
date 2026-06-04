#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVICE_FILE="$SCRIPT_DIR/agent-p-ui.service"

if [ ! -f "$SERVICE_FILE" ]; then
  echo "Error: agent-p-ui.service not found in $SCRIPT_DIR"
  exit 1
fi

echo "Installing agent-P UI service..."
echo "Make sure you've edited agent-p-ui.service with your username and paths first!"
echo ""

sudo cp "$SERVICE_FILE" /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable agent-p-ui
sudo systemctl start agent-p-ui
sudo systemctl status agent-p-ui
