#!/usr/bin/env bash
set -euo pipefail

# dev_setup_and_run.sh
# Installs Flutter (stable) to ~/flutter if missing, updates PATH, runs flutter doctor,
# runs `flutter pub get` in the project, then runs `flutter run` on the chosen target.
# Usage: TARGET=<android|chrome|linux> ./dev_setup_and_run.sh [target]

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
FLUTTER_DIR="$HOME/flutter"
TARGET_ARG="${1:-}" 
TARGET_ENV="${TARGET:-}"
TARGET="${TARGET_ARG:-${TARGET_ENV:-chrome}}"

echo "Project: $PROJECT_DIR"
echo "Selected target: $TARGET"

if ! command -v git >/dev/null 2>&1; then
  echo "git is required but not installed. Install git and re-run." >&2
  exit 1
fi

if [ ! -d "$FLUTTER_DIR" ]; then
  echo "Cloning Flutter (stable) into $FLUTTER_DIR..."
  git clone -b stable https://github.com/flutter/flutter.git "$FLUTTER_DIR"
else
  echo "Flutter already cloned at $FLUTTER_DIR. Fetching latest stable..."
  (cd "$FLUTTER_DIR" && git fetch --all && git checkout stable && git pull)
fi

# Add flutter to PATH for current session
export PATH="$FLUTTER_DIR/bin:$PATH"

# Persist to shell profile if not already present
PROFILE_FILES=("$HOME/.bashrc" "$HOME/.profile" "$HOME/.zshrc")
for p in "${PROFILE_FILES[@]}"; do
  if [ -f "$p" ] && ! grep -q "$FLUTTER_DIR/bin" "$p" ; then
    echo "export PATH=\"$FLUTTER_DIR/bin:\$PATH\"" >> "$p" || true
  fi
done

echo "Running flutter doctor..."
flutter doctor

echo "Fetching project dependencies..."
cd "$PROJECT_DIR"
flutter pub get

echo "Starting the app on target: $TARGET"
case "$TARGET" in
  android)
    echo "Ensure an Android device or emulator is connected. Listing devices:"
    flutter devices
    flutter run -d "android" || flutter run
    ;;
  chrome)
    flutter run -d chrome
    ;;
  linux)
    flutter run -d linux
    ;;
  *)
    echo "Unknown target: $TARGET" >&2
    echo "Valid targets: android, chrome, linux" >&2
    exit 2
    ;;
esac
