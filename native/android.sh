#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
set -eu
cd "$(dirname "$0")/.."
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
ndk="${NDK_VERSION:-27.3.13750724}"
G=.tools/godot-cpp
test -f "$G/SConstruct" || git clone --depth 1 --branch godot-4.5-stable https://github.com/godotengine/godot-cpp.git "$G"
SCONS="$(command -v scons || realpath .tools/venv/bin/scons)"
if ! [[ -f "$G/bin/libgodot-cpp.android.template_release.arm64.a" ]];then
  (cd "$G"; "$SCONS" -j6 platform=android arch=arm64 ndk_version="$ndk" target=template_release build_profile=../../native/profile.json)
fi
mkdir -p bin
cc="$ANDROID_HOME/ndk/$ndk/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android24-clang++"
"$cc" -std=c++17 -O3 -fPIC -fvisibility=hidden -shared -static-libstdc++ -I"$G"/include -I"$G"/gen/include -I"$G"/gdextension native/rhythm_kernel.cpp "$G"/bin/libgodot-cpp.android.template_release.arm64.a -o bin/librhythm.android.so -llog -Wl,-z,defs,-z,max-page-size=16384 -s
