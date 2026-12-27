#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
set -eu
cd "$(dirname "$0")/.."
mkdir -p "checks/$1"
LANG=en_US.UTF-8 .tools/godot --rendering-driver opengl3 --display-driver x11 --audio-driver Dummy --position 4200,2300 --disable-vsync --resolution 1600x900 --fixed-fps 60 -- --shots="$2" --to="$PWD/checks/$1" >"checks/$1/log" 2>&1
grep -Ei 'Error|warn|SHOT|failed' "checks/$1/log" | head -36
