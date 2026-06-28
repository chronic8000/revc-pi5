#!/bin/bash
# Run native reVC fullscreen under Cage (Pi OS Lite kiosk).
LOG=/home/chronic/revc.log
echo "=== reVC launch $(date) ===" >> "$LOG"

export GDK_BACKEND=wayland
export WLR_DRM_DEVICES=/dev/dri/card1
export PULSE_SERVER=unix:/run/user/$(id -u)/pulse/native

if ! pactl info >/dev/null 2>&1; then
	systemctl --user start pulseaudio.service 2>>"$LOG" || pulseaudio --start 2>>"$LOG" || true
	sleep 1
fi

SINK=""
for i in $(seq 1 20); do
	SINK=$(pactl list sinks short 2>/dev/null | awk '/hdmi|0\.hdmi/ {print $2; exit}')
	[[ -n "$SINK" ]] && break
	sleep 0.5
done
if [[ -n "$SINK" ]]; then
	pactl set-default-sink "$SINK" >> "$LOG" 2>&1 || true
	pactl set-sink-mute "$SINK" 0 >> "$LOG" 2>&1 || true
	pactl set-sink-volume "$SINK" 100% >> "$LOG" 2>&1 || true
	export PULSE_SINK="$SINK"
fi

exec /usr/bin/revc-pi5 >> "$LOG" 2>&1
