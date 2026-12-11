#!/bin/sh
# Installs the CES demo launcher icon on the Raspberry Pi desktop.
# Run ON the Pi as the desktop user (also when preparing the golden image):
#   sh desktop_install.sh [icon.png] [app_dir]
# The icon is optional when one is already installed at ~/.local/share/icons/ces_agent.png.

set -eu

ICON_SRC="${1:-}"
APP_DIR="${2:-$HOME/ces_agent}"
BIN="app_QIO_0.1.0.bin"
ICON_DIR="$HOME/.local/share/icons"
ICON="$ICON_DIR/ces_agent.png"
RUNNER="$APP_DIR/run_ces_demo.sh"
DESKTOP_DIR="$(xdg-user-dir DESKTOP 2>/dev/null || true)"
[ -n "$DESKTOP_DIR" ] || DESKTOP_DIR="$HOME/Desktop"
DESKTOP_FILE="$DESKTOP_DIR/Tuya AI Agent.desktop"

mkdir -p "$ICON_DIR" "$DESKTOP_DIR" "$APP_DIR"
if [ -n "$ICON_SRC" ] && [ -f "$ICON_SRC" ]; then
    cp "$ICON_SRC" "$ICON"
fi

cat > "$RUNNER" <<EOF
#!/bin/sh
# Double-click launcher: restarts the demo app and keeps a log next to the binary.
cd "$APP_DIR" || exit 1
pkill -f 'app_QIO_0.1.0[.]bin' 2>/dev/null
sleep 0.5
setsid nohup ./"$BIN" > ces_run.log 2>&1 < /dev/null &
EOF
chmod +x "$RUNNER"

cat > "$DESKTOP_FILE" <<EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=Tuya AI Agent
Comment=CES demo: hold Enter to talk
Exec=$RUNNER
Path=$APP_DIR
Icon=$ICON
Terminal=false
StartupNotify=false
Categories=Utility;
EOF
chmod +x "$DESKTOP_FILE"
gio set "$DESKTOP_FILE" metadata::trusted true 2>/dev/null || true

echo "installed: $DESKTOP_FILE"
echo "runner:    $RUNNER"
