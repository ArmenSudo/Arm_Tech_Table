#!/usr/bin/env bash
#
# Compile both applications in this repository for the Arduino Uno
# (ATmega328p). Requires the toolchain installed by .cursor/install.sh.
#
# Override the target board with:  FQBN=arduino:avr:nano ./build.sh
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"
FQBN="${FQBN:-arduino:avr:uno}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="$HOME/Arduino/libraries"

echo "==> Target board: $FQBN"

echo
echo "==> Building joystick controller (Joystick_code.ino)"
JOY_DIR="$(mktemp -d)/Joystick_code"
mkdir -p "$JOY_DIR"
cp "$REPO_ROOT/Joystick_code.ino" "$JOY_DIR/"
arduino-cli compile --fqbn "$FQBN" "$JOY_DIR"

echo
echo "==> Building GRBL table firmware (grblUpload.ino)"
arduino-cli compile --fqbn "$FQBN" "$LIB_DIR/grbl/examples/grblUpload"

echo
echo "==> Both applications compiled successfully"
