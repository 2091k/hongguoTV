#!/usr/bin/env bash
set -euo pipefail
repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Uploads and some git clients drop the wrapper's exec bit; restore it so the
# direct invocation below works on Linux runners and local shells alike.
chmod +x "$repo_dir/kotlin-tv/gradlew" 2>/dev/null || true
if [[ -z "${JAVA_HOME:-}" ]]; then
  for native_jdk in "$HOME"/.cache/hongguotv/toolchain/jdk-17*/Contents/Home; do
    if [[ -x "$native_jdk/bin/java" ]]; then export JAVA_HOME="$native_jdk"; break; fi
  done
fi
if [[ -z "${ANDROID_HOME:-}" && -d "$HOME/.cache/hongguotv/android-sdk" ]]; then
  export ANDROID_HOME="$HOME/.cache/hongguotv/android-sdk"
fi
# Single release artifact: the universal Android 5 compatibility build
# (minSdk 21, FFmpeg AAC decoder for API 21-22, installs on every device
# from Android 5 upward, including Android 6+ ARM32/ARM64/x86/x86_64).
"$repo_dir/kotlin-tv/gradlew" -p kotlin-tv :core:test :app:testDebugUnitTest :app:lintRelease :app:assembleRelease -PlegacyAudio=true --console=plain
python3 "$repo_dir/kotlin-tv/tools/verify_audio_packages.py" release
mkdir -p "$repo_dir/outputs"
native_version="${HONGGUOTV_VERSION_NAME:-$(sed -n 's/.*versionName = .*?: "\([^"]*\)".*/\1/p' "$repo_dir/kotlin-tv/app/build.gradle.kts")}"
[[ "$native_version" =~ ^[0-9][0-9A-Za-z.+-]*$ ]] || { echo "Invalid version" >&2; exit 1; }
cp "$repo_dir/kotlin-tv/app/build/outputs/apk/release/app-release.apk" "$repo_dir/outputs/hongguotv-kotlin-$native_version-android5.apk"
