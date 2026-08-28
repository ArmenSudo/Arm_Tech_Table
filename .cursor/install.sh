#!/usr/bin/env bash
#
# Cloud Agent install script for the Arm_Tech_Table project.
#
# This project contains two AVR/Arduino applications that both target an
# ATmega328p (Arduino Uno):
#   * Joystick_code.ino  - the joystick controller sketch
#   * Table_code.rar      - GRBL CNC firmware, imported as an Arduino library
#                           and built through examples/grblUpload/grblUpload.ino
#
# The script installs the Arduino toolchain, the AVR core, and unpacks the
# GRBL sources into the Arduino sketchbook as a library named "grbl" so both
# applications can be compiled. It is idempotent and safe to re-run.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOCAL_BIN="$HOME/.local/bin"
mkdir -p "$LOCAL_BIN"
export PATH="$LOCAL_BIN:$PATH"

echo "==> Installing system packages (unrar)"
if ! command -v unrar-free >/dev/null 2>&1 && ! command -v unrar >/dev/null 2>&1; then
  sudo apt-get update -qq
  sudo apt-get install -y -qq unrar-free
fi

echo "==> Installing arduino-cli"
if ! command -v arduino-cli >/dev/null 2>&1; then
  curl -fsSL https://raw.githubusercontent.com/arduino/arduino-cli/master/install.sh \
    | BINDIR="$LOCAL_BIN" sh
fi

# Make arduino-cli discoverable in future interactive shells.
if ! grep -qs '.local/bin' "$HOME/.bashrc"; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
fi

echo "==> Installing AVR core (Arduino Uno / ATmega328p target)"
arduino-cli config init --overwrite >/dev/null 2>&1 || true
arduino-cli core update-index
arduino-cli core install arduino:avr

echo "==> Installing GRBL firmware as an Arduino library"
LIB_DIR="$HOME/Arduino/libraries"
mkdir -p "$LIB_DIR"
WORK="$(mktemp -d)"
(
  cd "$WORK"
  unrar-free -x "$REPO_ROOT/Table_code.rar" >/dev/null
)
rm -rf "$LIB_DIR/grbl"
cp -r "$WORK/Table_code" "$LIB_DIR/grbl"
rm -rf "$WORK"

echo "==> Environment ready"
arduino-cli version
echo "Installed cores:"
arduino-cli core list
echo "Installed libraries:"
arduino-cli lib list
