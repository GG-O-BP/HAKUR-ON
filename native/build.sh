#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
set -eu
cd "$(dirname "$0")/.."
G=.tools/godot-cpp
test -f "$G/SConstruct" || git clone --depth 1 --branch godot-4.5-stable https://github.com/godotengine/godot-cpp.git "$G"
SCONS="$(command -v scons || realpath .tools/venv/bin/scons)"
if ! [[ -f "$G/bin/libgodot-cpp.linux.template_release.x86_64.a" ]];then
  (cd "$G"; "$SCONS" -j6 platform=linux target=template_release build_profile=../../native/profile.json)
fi
mkdir -p bin
g++ -std=c++17 -O3 -fPIC -fvisibility=hidden -shared -I"$G"/include -I"$G"/gen/include -I"$G"/gdextension native/rhythm_kernel.cpp "$G"/bin/libgodot-cpp.linux.template_release.x86_64.a -o bin/librhythm.so -Wl,-z,defs -s
