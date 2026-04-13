#!/usr/bin/env bash
set -euo pipefail

# dev_full_setup_and_run.sh
# Full developer setup for Linux (Debian/Ubuntu-like) and run helper.
# What it does (best-effort, no sudo for some ops):
# 1. Installs Flutter (stable) to ~/flutter
# 2. Ensures OpenJDK is present (tries apt if sudo available)
# 3. Installs Android command-line tools into $HOME/Android/cmdline-tools
# 4. Installs Android SDK packages (platform-tools, platforms;android-33, build-tools)
# 5. Creates an AVD named 'dev_avd' (x86_64) if possible
# 6. Runs `flutter pub get` then `flutter run` on chosen target
# Usage: sudo not strictly required but recommended for some steps
#   ./dev_full_setup_and_run.sh [chrome|linux|android]

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
FLUTTER_DIR="$HOME/flutter"
ANDROID_HOME_DEFAULT="$HOME/Android"
CMDLINE_TOOLS_DIR="$ANDROID_HOME_DEFAULT/cmdline-tools"
SDKMANAGER="$CMDLINE_TOOLS_DIR/latest/bin/sdkmanager"
AVD_NAME="dev_avd"
TARGET_ARG="${1:-}" 
TARGET="${TARGET_ARG:-chrome}"

echo "Project: $PROJECT_DIR"
echo "Target: $TARGET"

if ! command -v git >/dev/null 2>&1; then
  echo "git not found. Please install git and re-run." >&2
  exit 1
fi

# 1) Flutter
if [ ! -d "$FLUTTER_DIR" ]; then
  echo "Cloning Flutter stable to $FLUTTER_DIR..."
  git clone -b stable https://github.com/flutter/flutter.git "$FLUTTER_DIR"
else
  echo "Flutter already exists, updating..."
  (cd "$FLUTTER_DIR" && git fetch --all && git checkout stable && git pull)
fi
export PATH="$FLUTTER_DIR/bin:$PATH"

# Add flutter to profile if missing
for p in "$HOME/.bashrc" "$HOME/.profile" "$HOME/.zshrc"; do
  if [ -f "$p" ] && ! grep -q "$FLUTTER_DIR/bin" "$p" ; then
    echo "export PATH=\"$FLUTTER_DIR/bin:\$PATH\"" >> "$p" || true
  fi
done

# 2) Java (OpenJDK)
if ! command -v java >/dev/null 2>&1; then
  echo "Java not found. Please install OpenJDK 11 or newer (e.g., openjdk-17) and re-run." >&2
  echo "On Debian/Ubuntu: sudo apt update && sudo apt install -y openjdk-17-jdk" >&2
  exit 1
else
  # check Java major version
  JAVA_VER_FULL=$(java -version 2>&1 | awk -F '"' '/version/ {print $2}') || JAVA_VER_FULL=""
  JAVA_MAJOR=$(echo "$JAVA_VER_FULL" | awk -F. '{print $1}')
  if [[ "$JAVA_MAJOR" == "1" ]]; then
    JAVA_MAJOR=$(echo "$JAVA_VER_FULL" | awk -F. '{print $2}')
  fi
  if [[ -z "$JAVA_MAJOR" || "$JAVA_MAJOR" -lt 11 ]]; then
    echo "Detected Java version: $JAVA_VER_FULL" >&2
    echo "Java 11+ is required. Install OpenJDK 11 or 17 and set JAVA_HOME." >&2
    echo "Example (Debian/Ubuntu): sudo apt update && sudo apt install -y openjdk-17-jdk" >&2
    exit 1
  fi
fi

# 3) Android cmdline tools
mkdir -p "$CMDLINE_TOOLS_DIR"
if [ ! -f "$CMDLINE_TOOLS_DIR/latest/bin/sdkmanager" ]; then
  echo "Downloading Android command-line tools..."
  TMPDIR=$(mktemp -d)
  cd "$TMPDIR"
  CLI_ZIP="commandlinetools-linux-9477386_latest.zip"
  curl -fLO "https://dl.google.com/android/repository/${CLI_ZIP}" || {
    echo "Failed to download Android command-line tools. Please download manually from https://developer.android.com/studio#cmdline-tools" >&2
    rm -rf "$TMPDIR"
    exit 1
  }
  unzip -q "$CLI_ZIP"
  # The zip extracts a 'cmdline-tools' folder; move contents under latest
  mkdir -p "$CMDLINE_TOOLS_DIR/latest"
  mv cmdline-tools/* "$CMDLINE_TOOLS_DIR/latest/" || true
  rm -rf "$TMPDIR"
fi

# Set Android env vars
export ANDROID_SDK_ROOT="$ANDROID_HOME_DEFAULT"
export ANDROID_HOME="$ANDROID_HOME_DEFAULT"
export PATH="$ANDROID_HOME_DEFAULT/platform-tools:$PATH"
export PATH="$CMDLINE_TOOLS_DIR/latest/bin:$PATH"

# 4) Install SDK packages
if [ -f "$SDKMANAGER" ]; then
  echo "Installing Android SDK packages (platform-tools, platform 33, build-tools 33.0.2)..."
  yes | "$SDKMANAGER" --sdk_root="$ANDROID_HOME_DEFAULT" "platform-tools" "platforms;android-33" "build-tools;33.0.2" "emulator" "system-images;android-33;google_apis;x86_64" || true
else
  echo "sdkmanager not found at $SDKMANAGER; please verify cmdline-tools installation." >&2
fi

# 5) Create AVD (requires avdmanager and emulator)
if command -v avdmanager >/dev/null 2>&1; then
  if ! avdmanager list avd | grep -q "$AVD_NAME"; then
    echo "Creating AVD $AVD_NAME..."
    echo "no" | avdmanager create avd -n "$AVD_NAME" -k "system-images;android-33;google_apis;x86_64" --force
  else
    echo "AVD $AVD_NAME already exists."
  fi
else
  echo "avdmanager not found; skipping AVD creation." >&2
fi

# 6) Flutter doctor + pub get + run
echo "Running flutter doctor..."
flutter doctor --android-licenses || true
flutter doctor

cd "$PROJECT_DIR"
flutter pub get

case "$TARGET" in
  android)
    echo "Starting Android emulator (if available) and running app..."
    if command -v emulator >/dev/null 2>&1; then
      echo "Launching emulator $AVD_NAME in background..."
      nohup emulator -avd "$AVD_NAME" -netfast >/dev/null 2>&1 &
      sleep 8
    else
      echo "emulator binary not found; ensure Android SDK emulator is installed and on PATH." >&2
    fi
    flutter devices
    flutter run -d android || flutter run
    ;;
  chrome)
    flutter run -d chrome
    ;;
  linux)
    flutter run -d linux
    ;;
  *)
    echo "Unknown target: $TARGET" >&2
    exit 2
    ;;
esac
