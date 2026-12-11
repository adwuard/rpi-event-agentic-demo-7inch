#!/usr/bin/env bash
# Cross-builds the CES demo for Raspberry Pi (aarch64) in an amd64 container
# and leaves the deployable binary in <app>/dist/.
#
#   TUYAOPEN_SDK=/path/to/TuyaOpenSDK tools/pi_cross/build.sh
#
# The LINUX platform (pinned in platform/platform_config.yaml) is fetched by
# tos.py itself on first run, and the ARM GNU toolchain downloaded by the
# platform lands in <SDK>/platform/tools/.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
PROJ="$(cd "$HERE/../.." && pwd)"
APP="$PROJ/source/embedded"
SDK="${TUYAOPEN_SDK:-}"
if [ -z "$SDK" ]; then
    for cand in "$PROJ/../.." "$PROJ/../../.."; do
        if [ -d "$cand/TuyaOpenSDK/src" ]; then
            SDK="$(cd "$cand" && pwd)/TuyaOpenSDK"
            break
        fi
    done
fi
SDK="${SDK:-$(cd "$PROJ/../../.." && pwd)/TuyaOpenSDK}"
IMAGE=tuyaopen-pi-cross-build

[ -d "$SDK/src" ] || { echo "SDK not found at $SDK (set TUYAOPEN_SDK)" >&2; exit 1; }

docker build --platform linux/amd64 -t "$IMAGE" "$HERE"

docker run --rm --platform linux/amd64 \
    -v "$SDK":/sdk \
    -v "$APP":/app \
    -w /app \
    -u "$(id -u):$(id -g)" \
    -e HOME=/tmp \
    "$IMAGE" bash -c '
        set -e
        if ! cmp -s /app/app_default.config /app/config/RaspberryPi.config; then
            /venv/bin/python /sdk/tos.py config choice -c RaspberryPi
        fi
        /venv/bin/python /sdk/tos.py build
    '

echo "----- artifacts -----"
ls -la "$APP/dist"/* 2>/dev/null || ls -la "$APP/.build/bin"/* 2>/dev/null || true
