#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
# Keep the reduced-motion cover and the short README loop tied to the recorded gestures.
set -euo pipefail
cd "$(dirname "$0")/.."
movie=dist/HAKUR-ON-Mobile.mp4
.tools/ffmpeg -nostdin -loglevel error -y -ss 13.05 -i "$movie" -frames:v 1 -vf scale=1600:720:flags=lanczos -q:v 2 docs/shots/touch.jpg
.tools/ffmpeg -nostdin -loglevel error -y \
  -ss 12 -t 1.5 -i "$movie" -ss 25 -t 1.5 -i "$movie" -ss 59 -t 2.5 -i "$movie" \
  -filter_complex '[0:v][1:v][2:v]concat=n=3:v=1:a=0,fps=14,scale=640:288:flags=lanczos,split[video][colors];[colors]palettegen=max_colors=144:stats_mode=diff[p];[video][p]paletteuse=dither=bayer:bayer_scale=4' \
  -loop 0 docs/shots/touch.gif
