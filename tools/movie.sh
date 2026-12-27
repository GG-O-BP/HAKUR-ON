#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
# Fixed music clock and native 20:9 output. No desktop capture.
set -euo pipefail
cd "$(dirname "$0")/.."
k=${1:-4}
[[ "$k" =~ ^[12345]$ ]] || exit 2
base=dist/HAKUR-ON-Game$k-Mobile
stem=.tools/master$k.wav
if [[ $k == 4 ]];then base=dist/HAKUR-ON-Mobile; stem=.tools/master.wav;fi
out=${2:-$base.mp4}
mkdir -p checks/capture dist
log=checks/capture/game$k
test -s "$stem"
port=$(.tools/venv/bin/python -c 'import socket; s=socket.socket();s.bind(("127.0.0.1",0));print(s.getsockname()[1])')
cleanup() { if [[ -n ${encoder_pid:-} ]];then kill "$encoder_pid" 2>/dev/null || true;fi; }
trap cleanup EXIT
.tools/ffmpeg -nostdin -loglevel warning -stats -y -f rawvideo -pix_fmt rgba -video_size 2400x1080 -framerate 60 -i "tcp://127.0.0.1:$port?listen=1" \
  -i "$stem" -af 'apad=pad_dur=3' -c:a aac -b:a 256k -c:v libx264 -threads 6 -preset superfast -crf 18 \
  -vf 'scale=in_range=full:out_range=tv:out_color_matrix=bt709,format=yuv420p' -colorspace bt709 -color_primaries bt709 -color_trc bt709 \
  -metadata title="HAKUR:ON  •  제${k}국  •  모바일 터치 시연" -movflags +faststart "$out" >"$log.encoder" 2>&1 &
encoder_pid=$!
LANG=en_US.UTF-8 .tools/godot --rendering-driver opengl3 --display-driver x11 --audio-driver Dummy --position 4200,2300 --disable-vsync --resolution 1600x720 --fixed-fps 60 -- --phone --match="$k" --movie="$port" --fps=60 >"$log.log" 2>&1
wait "$encoder_pid"
encoder_pid=""
if grep -m3 -A3 -E '(ERROR|WARNING):' "$log.log";then exit 1;fi
grep -E 'FLICKS|TOUCH REPLAY|CAPTURE FINISHED' "$log.log"
.tools/venv/bin/python - "$out" "$k" <<'PY'
import json,av,sys
meta=json.load(open('assets/stage/match'+sys.argv[2]+'.json'))
with av.open(sys.argv[1]) as clip:
    v=clip.streams.video[0]
    print("video",v.codec_context.width,v.codec_context.height,v.frames,v.average_rate)
    assert v.frames==round((meta['duration']+3)*60) and len(clip.streams.audio)==1
PY
