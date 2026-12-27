#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p checks
touch checks/.gdignore
.tools/venv/bin/python tests/stage.py | tee checks/stage.log
.tools/venv/bin/python tests/camera.py | tee checks/camera.log
for path in kernel projection play;do
    .tools/godot --headless -s "tests/$path.gd" 2>&1 | tee "checks/$path.log"
    if grep -qE '(ERROR|WARNING):' "checks/$path.log"; then exit 1;fi
done
