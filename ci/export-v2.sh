#!/usr/bin/env bash
set -euo pipefail
out="$RUNNER_TEMP/results"
templates="$HOME/.local/share/godot/export_templates/4.7.2.stable"
mkdir -p "$templates" "$HOME/.config/godot"
curl -fLsS https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz -o "$RUNNER_TEMP/templates.tpz"
echo "f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011  $RUNNER_TEMP/templates.tpz" | sha256sum -c -
unzip -joq "$RUNNER_TEMP/templates.tpz" templates/android_release.apk templates/android_debug.apk -d "$templates"
export JAVA_HOME="$JAVA_HOME_17_X64"
export PATH="$JAVA_HOME/bin:$PATH"
B=$(find "$ANDROID_HOME/build-tools" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -1)
settings="$HOME/.config/godot/editor_settings-4.7.tres"
if [ ! -s "$settings" ]; then
  printf '[gd_resource type="EditorSettings" format=3]\n\n[resource]\n' > "$settings"
fi
sed -i '/^export\/android\/android_sdk_path =/d; /^export\/android\/java_sdk_path =/d' "$settings"
printf '\nexport/android/android_sdk_path = "%s"\nexport/android/java_sdk_path = "%s"\n' "$ANDROID_HOME" "$JAVA_HOME" >> "$settings"
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$RUNNER_TEMP/test.keystore"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER=androiddebugkey
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$(openssl rand -hex 16)"
echo "::add-mask::$GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD"
keytool -genkeypair -keystore "$GODOT_ANDROID_KEYSTORE_RELEASE_PATH" -storepass:env GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD -keypass:env GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Arther Test"
apk="$RUNNER_TEMP/TheArther-V2.apk"
godot47 --headless --export-release Android "$apk" >"$RUNNER_TEMP/export.log" 2>&1 || { tail -40 "$RUNNER_TEMP/export.log"; exit 1; }
if grep -E '^ERROR:|SCRIPT ERROR' "$RUNNER_TEMP/export.log"; then exit 1; fi
"$B/apksigner" verify --verbose "$apk" | tee "$out/verify-apk.log"
"$B/aapt" dump badging "$apk" | grep -E '^package:|^sdkVersion|^native-code|^targetSdkVersion' | tee -a "$out/verify-apk.log"
unzip -tq "$apk"
(cd "$RUNNER_TEMP" && sha256sum TheArther-V2.apk) | tee "$out/sha.txt"
echo 'EXPORT_DONE=yes' >> "$GITHUB_ENV"
