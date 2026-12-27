#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
# Half-speed view of the first launch and landing in Game 1.
set -euo pipefail
cd "$(dirname "$0")/.."
.tools/ffmpeg -nostdin -loglevel error -y -threads 3 -ss 8.32 -t 1.66 \
  -i dist/HAKUR-ON-Game1-Mobile.mp4 -filter_complex_threads 3 \
  -filter_complex '[0:v]setpts=2*(PTS-STARTPTS),fps=18,scale=720:324:flags=lanczos,split[video][colors];[colors]palettegen=max_colors=144:stats_mode=diff[p];[video][p]paletteuse=dither=bayer:bayer_scale=4' \
  -loop 0 docs/shots/flick.gif
