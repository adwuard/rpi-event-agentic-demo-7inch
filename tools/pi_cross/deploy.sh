#!/usr/bin/env bash
# Deploys the cross-built binary to the Raspberry Pi and (re)starts it in the
# running desktop session. Usage: tools/pi_cross/deploy.sh [--no-run]
#
# Expects PI_HOST, PI_USER, PI_PASS (password auth via sshpass is required for
# unattended runs; otherwise plain ssh/scp will prompt).
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
PROJ="$(cd "$HERE/../.." && pwd)"
APP="$PROJ/source/embedded"
PI_HOST="${PI_HOST:-192.168.88.127}"
PI_USER="${PI_USER:-tuya}"
REMOTE_DIR="${REMOTE_DIR:-/home/tuya/ces_agent}"
BIN_NAME="${BIN_NAME:-app_QIO_0.1.0.bin}"

BIN="$(ls "$APP"/dist/*/"$BIN_NAME" 2>/dev/null | head -1 || true)"
[ -n "$BIN" ] || { echo "binary $BIN_NAME not found under $APP/dist" >&2; exit 1; }

SSH=(ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR)
SCP=(scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR)
if command -v sshpass >/dev/null 2>&1 && [ -n "${PI_PASS:-}" ]; then
    SSH=(sshpass -p "$PI_PASS" "${SSH[@]}")
    SCP=(sshpass -p "$PI_PASS" "${SCP[@]}")
fi

"${SSH[@]}" "$PI_USER@$PI_HOST" "mkdir -p '$REMOTE_DIR'"
"${SCP[@]}" "$BIN" "$PI_USER@$PI_HOST:$REMOTE_DIR/$BIN_NAME"
"${SSH[@]}" "$PI_USER@$PI_HOST" "chmod +x '$REMOTE_DIR/$BIN_NAME'"

[ "${1:-}" = "--no-run" ] && exit 0

# pkill/pgrep -f would match this very ssh command line; bracket the extension.
KILL_PAT="${BIN_NAME%.*}[.]${BIN_NAME##*.}"

"${SSH[@]}" "$PI_USER@$PI_HOST" "pkill -f '$KILL_PAT' 2>/dev/null; sleep 1; true"

# labwc spawns Xwayland on the first X11 client and its cold start (~4-5 s) can
# exceed the SDL display init wait in a cold session; trigger it first.
"${SSH[@]}" "$PI_USER@$PI_HOST" \
    "DISPLAY=:0 XAUTHORITY=/home/tuya/.Xauthority scrot -o /tmp/.ces_xwarm.png 2>/dev/null || true"

"${SSH[@]}" "$PI_USER@$PI_HOST" "\
    cd '$REMOTE_DIR' && \
    DISPLAY=:0 XAUTHORITY=/home/tuya/.Xauthority \
        setsid nohup './$BIN_NAME' > ces_run.log 2>&1 < /dev/null &"

"${SSH[@]}" "$PI_USER@$PI_HOST" "\
    sleep 5; pidof '$BIN_NAME' >/dev/null 2>&1 && echo running \
    || { echo 'not running'; tail -20 '$REMOTE_DIR/ces_run.log'; }"

echo "started; log: $REMOTE_DIR/ces_run.log"
