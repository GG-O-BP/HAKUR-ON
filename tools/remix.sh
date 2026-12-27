#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
set -euo pipefail
cd "$(dirname "$0")/.."
PY=.tools/venv/bin/python
"$PY" tools/compose.py
"$PY" tools/flight.py
"$PY" tools/mix.py
"$PY" tools/spectrum.py
.tools/godot --headless --editor --import
