#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
# Mobile artwork for the release page, sourced from the same touch replays.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p docs/shots
for k in "${@:-}";do
    case "$k" in
        1) t=69.62 ;;
        2) t=24.28 ;;
        3) t=108.28 ;;
        5) t=92.36 ;;
        *) echo "usage: tools/covers.sh 1 2 3 5" >&2; exit 2 ;;
    esac
    .tools/ffmpeg -nostdin -loglevel error -y -threads 3 -ss "$t" -i "dist/HAKUR-ON-Game$k-Mobile.mp4" -frames:v 1 -vf scale=1600:720:flags=lanczos -q:v 2 "docs/shots/mobile$k.jpg"
done
