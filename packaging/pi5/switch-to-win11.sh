#!/bin/bash
# Stop reVC and restore Windows 11 kiosk.
set -euo pipefail
sudo systemctl stop revc-kiosk.service
sleep 2
sudo systemctl start win11-kiosk.service
echo "Windows 11 kiosk restarting on HDMI."
