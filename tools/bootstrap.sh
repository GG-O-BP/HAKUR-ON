#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
set -eu
cd "$(dirname "$0")/.."
mkdir -p .tools checks dist
touch .tools/.gdignore checks/.gdignore dist/.gdignore
uv venv --allow-existing --python 3.12 .tools/venv
uv pip install --python .tools/venv/bin/python -r tools/requirements.txt
ln -sf "$(.tools/venv/bin/python -c 'import imageio_ffmpeg; print(imageio_ffmpeg.get_ffmpeg_exe())')" .tools/ffmpeg
if [[ ! -d .tools/YuE ]];then
  git clone --quiet https://github.com/multimodal-art-projection/YuE.git .tools/YuE
  git -C .tools/YuE checkout -q 1116bea76032bee5668e5f097294d082fa0b84f0
fi
base=https://github.com/godotengine/godot/releases/download/4.6.1-stable
if ! [[ -x .tools/godot ]];then
  curl -fsSL "$base/Godot_v4.6.1-stable_linux.x86_64.zip" -o .tools/godot.zip
  unzip -o .tools/godot.zip -d .tools
  ln -sf Godot_v4.6.1-stable_linux.x86_64 .tools/godot
fi
if [[ ${1:-} == --templates && ! -e .tools/templates.zip ]];then
  curl -fsSL "$base/Godot_v4.6.1-stable_export_templates.tpz" -o .tools/templates.zip
fi
.tools/godot --headless --editor --import
