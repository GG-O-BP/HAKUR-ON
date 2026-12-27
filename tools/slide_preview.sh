#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
# Real-time gestures and the ensuing landing, with the same framing as the replays.
set -euo pipefail
cd "$(dirname "$0")/.."
.tools/ffmpeg -nostdin -y -loglevel error \
  -threads 3 -ss 67.85 -t 2.5 -i dist/HAKUR-ON-Game1-Mobile.mp4 \
  -threads 3 -ss 106.50 -t 2.5 -i dist/HAKUR-ON-Game3-Mobile.mp4 \
  -filter_complex_threads 3 \
  -filter_complex '[0:v][1:v]concat=n=2:v=1:a=0,fps=16,scale=640:288:flags=lanczos,split[video][colors];[colors]palettegen=max_colors=160:stats_mode=diff[pal];[video][pal]paletteuse=dither=bayer:bayer_scale=4' \
  -loop 0 docs/shots/slide.gif
