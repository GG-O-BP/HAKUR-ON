#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
set -eu
cd "$(dirname "$0")/.."
export XDG_DATA_HOME="$PWD/.tools/export_home/data"
export XDG_CONFIG_HOME="$PWD/.tools/export_home/config"
export XDG_CACHE_HOME="$PWD/.tools/export_home/cache"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
export JAVA_HOME="${JAVA_HOME:-$(dirname "$(dirname "$(readlink -f "$(command -v java)")")")}"
cfg="$XDG_CONFIG_HOME/godot"
templates="$XDG_DATA_HOME/godot/export_templates/4.6.1.stable"
mkdir -p "$cfg" "$templates" dist/linux
for template in linux_release.x86_64 android_debug.apk;do
  test -f "$templates/$template" || unzip -oj .tools/templates.zip "templates/$template" -d "$templates"
done
if [[ ! -f "$cfg/debug.keystore" ]];then
  keytool -genkeypair -keystore "$cfg/debug.keystore" -storepass android -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 -validity 9999 -dname "CN=Android Debug,O=Android,C=US" >/dev/null
fi
cat >"$cfg/editor_settings-4.6.tres" <<EOF
[gd_resource type="EditorSettings" format=3]
[resource]
export/android/java_sdk_path = "$JAVA_HOME"
export/android/android_sdk_path = "$ANDROID_HOME"
export/android/debug_keystore = "$cfg/debug.keystore"
export/android/debug_keystore_user = "androiddebugkey"
export/android/debug_keystore_pass = "android"
EOF
# Include the license, matching sources URL and third-party notices in both builds.
mkdir assets/credits
trap 'rm -f assets/credits/*.txt && rmdir assets/credits' EXIT
cp LICENSE assets/credits/MPL-2.0.txt
cp NOTICE.txt docs/licenses/*.txt assets/credits/
LANG=en_US.UTF-8 .tools/godot --headless --export-release Linux >.tools/linux-export.log 2>&1
LANG=en_US.UTF-8 .tools/godot --headless --export-debug Android >.tools/android-export.log 2>&1
"$ANDROID_HOME/build-tools/36.0.0/apksigner" verify dist/HAKUR-ON-arm64.apk
