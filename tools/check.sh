#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p checks
touch checks/.gdignore
.tools/venv/bin/python tests/stage.py | tee checks/stage.log
.tools/venv/bin/python tests/camera.py | tee checks/camera.log
for path in kernel projection play flick selection;do
    .tools/godot --headless -s "tests/$path.gd" -- --phone 2>&1 | tee "checks/$path.log"
    if grep -qE '(ERROR|WARNING):' "checks/$path.log"; then exit 1;fi
done
for path in direction routes;do
    for game in 1 2 3 4 5;do
        .tools/godot --headless -s "tests/$path.gd" -- --phone --match="$game" 2>&1 | tee "checks/$path$game.log"
        if grep -qE '(ERROR|WARNING):' "checks/$path$game.log";then exit 1;fi
    done
done
for game in 1 2 3 4 5;do
    .tools/godot --headless -s tests/aspects.gd -- --touch-window --match="$game" 2>&1 | tee "checks/aspect$game.log"
    if grep -qE '(ERROR|WARNING):' "checks/aspect$game.log";then exit 1;fi
    .tools/godot --headless -s tests/phone.gd -- --phone --match="$game" 2>&1 | tee "checks/g$game.log"
    if grep -qE '(ERROR|WARNING):' "checks/g$game.log";then exit 1;fi
done
.tools/venv/bin/python tests/cycle.py | tee checks/cycle.log
