#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
# Record frames directly from Godot. The capture clock never depends on GPU speed.
set -eu
cd "$(dirname "$0")/.."
fps=${FPS:-60}
jump=${JUMP:-0}
count=$((131*fps-jump))
start=$(awk "BEGIN {print $jump/$fps}")
out=${1:-dist/HAKUR-ON_Game4.mp4}
port=$(.tools/venv/bin/python -c 'import socket; s=socket.socket();s.bind(("127.0.0.1",0));print(s.getsockname()[1])')
cleanup() { if [[ -n ${encoder_pid:-} ]];then kill "$encoder_pid" 2>/dev/null || true;fi; }
trap cleanup EXIT
.tools/ffmpeg -loglevel warning -stats -y -f rawvideo -pix_fmt rgba -video_size 1600x900 -framerate "$fps" -i "tcp://127.0.0.1:$port?listen=1" \
  -ss "$start" -i .tools/master.wav -af 'apad=pad_dur=3' -c:a aac -b:a 256k -c:v libx264 -threads 6 -preset veryfast -crf 17 \
  -vf 'scale=in_range=full:out_range=tv:out_color_matrix=bt709,format=yuv420p' -colorspace bt709 -color_primaries bt709 -color_trc bt709 \
  -metadata title="HAKUR:ON  |  신의 한 수  •  제4국" -movflags +faststart "$out" >.tools/ffmpeg.log 2>&1 &
encoder_pid=$!
LANG=en_US.UTF-8 .tools/godot --rendering-driver opengl3 --display-driver x11 --audio-driver Dummy --position 4200,2300 --disable-vsync --resolution 1600x900 --fixed-fps "$fps" -- --movie="$port" --fps="$fps" --jump="$jump" >.tools/record.log 2>&1
wait "$encoder_pid"
encoder_pid=""
if grep -qE '(ERROR|WARNING):' .tools/record.log;then
    grep -m3 -A5 -E '(ERROR|WARNING):' .tools/record.log
    exit 1
fi
grep 'CAPTURE FINISHED' .tools/record.log
.tools/venv/bin/python - "$out" "$count" <<'PY'
import av,sys
with av.open(sys.argv[1]) as clip:
    stream=clip.streams.video[0]
    print("video",stream.codec_context.width,stream.codec_context.height,stream.frames,stream.average_rate)
    assert stream.frames==int(sys.argv[2]) and len(clip.streams.audio)==1
PY
