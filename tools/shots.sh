#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
set -eu
cd "$(dirname "$0")/.."
mkdir -p "checks/$1"
LANG=en_US.UTF-8 .tools/godot --rendering-driver opengl3 --display-driver x11 --audio-driver Dummy --position 4200,2300 --disable-vsync --resolution 1600x720 --fixed-fps 60 -- --phone --match="${3:-4}" --shots="$2" --to="$PWD/checks/$1" >"checks/$1/log" 2>&1
if grep -m3 -i -A2 -E 'ERROR|warn|failed' "checks/$1/log";then exit 1;fi
tail -1 "checks/$1/log"
