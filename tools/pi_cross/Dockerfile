# Cross-build image for Raspberry Pi (aarch64) targets.
#
# The TuyaOpen LINUX platform cross-compiles whenever the host is not the
# target device (no Raspberry Pi devicetree): it downloads the ARM GNU 14.2
# aarch64 toolchain and builds the app against the platform's prebuilt
# aarch64 libraries. Running this image as linux/amd64 (Rosetta on Apple
# Silicon) is exactly the x86_64 Linux host layout Tuya's CI uses, so only
# the host userland and the SDK's Python dependencies live here.
FROM debian:trixie-slim

ENV LANG=C.UTF-8 LC_ALL=C.UTF-8 DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
        build-essential ca-certificates git python3 python3-venv file xz-utils \
 && rm -rf /var/lib/apt/lists/*

RUN python3 -m venv /venv \
 && /venv/bin/pip install --no-cache-dir \
        click==8.1.8 click-option-group kconfiglib==14.1.0 \
        GitPython==3.1.50 PyYAML==6.0.2 requests pyserial cryptography \
        cmake ninja

ENV PATH=/venv/bin:$PATH
