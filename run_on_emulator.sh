#!/usr/bin/env bash
# Build, install and launch TTS Compare on the emulator.
#
# Usage:
#   ./run_on_emulator.sh                  # device 127.0.0.1:6555, port 8025
#   ./run_on_emulator.sh 127.0.0.1:6555 8025

set -e

export PATH="$HOME/flutter/bin:$HOME/Android/Sdk/platform-tools:$PATH"

DEVICE="${1:-127.0.0.1:6555}"
API_PORT="${2:-8025}"
cd "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Forwarding tcp:$API_PORT into $DEVICE"
adb -s "$DEVICE" reverse "tcp:$API_PORT" "tcp:$API_PORT" || true

echo "Building debug APK for the emulator (x64 only, faster)…"
flutter build apk --debug --target-platform android-x64

echo "Installing…"
adb -s "$DEVICE" install -r build/app/outputs/flutter-apk/app-debug.apk

echo "Launching…"
adb -s "$DEVICE" shell am start -n com.example.tts_final_project/.MainActivity

echo
echo "Done. If Supertonic says it cannot reach the server, start it with:"
echo "  /run/media/mtaha/6F7D-A4C5/Mahmoud/New_TTS/supertonic_test/run_final_api.sh $API_PORT"
