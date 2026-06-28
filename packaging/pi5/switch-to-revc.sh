#!/bin/bash
# Stop Windows 11 VM kiosk and start native GTA Vice City on HDMI.
set -euo pipefail
sudo systemctl stop win11-kiosk.service
sleep 2
sudo systemctl start revc-kiosk.service
echo "GTA Vice City starting on HDMI. Windows 11 VM is stopped (disk unchanged)."
echo "To return to Windows: sudo systemctl stop revc-kiosk && sudo systemctl start win11-kiosk"
