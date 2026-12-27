#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

mkdir -p builds/linux builds/windows builds/android

echo "==> Importing Godot project assets..."
godot --headless --import --quit

echo "==> Exporting native Linux (x86_64) build..."
godot --headless --export-release "Linux" builds/linux/sunny_sprouts.x86_64

echo "==> Exporting native Windows (x86_64) build..."
godot --headless --export-release "Windows Desktop" builds/windows/SunnySprouts.exe

if command -v apksigner >/dev/null 2>&1 || [ -n "${ANDROID_HOME:-}" ]; then
  echo "==> Exporting Android (ARM64 APK) build..."
  godot --headless --export-debug "Android" builds/android/SunnySprouts.apk
else
  echo "==> Skipping Android APK export (Android SDK / apksigner not configured in PATH)."
  echo "    Open project in Godot Editor with Android SDK configured, or run:"
  echo "    godot --headless --export-debug \"Android\" builds/android/SunnySprouts.apk"
fi

ls -lh builds/linux builds/windows builds/android 2>/dev/null || true
