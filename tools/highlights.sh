#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
# Short cuts on the beat from the verified in-engine capture.
set -euo pipefail
cd "$(dirname "$0")/.."
input=dist/HAKUR-ON_Game4.mp4
out=dist/HAKUR-ON-Highlights.mp4
width=1280
cuts=(23:5 38:4 57:6 70:2 100:4 121:7)
if [[ ${PHONE:-0} == 1 ]];then
    input=dist/HAKUR-ON-Mobile.mp4
    out=dist/HAKUR-ON-Mobile-Highlights.mp4
    width=1600
    cuts=(12:2 23:4 38:4 57:6 70:2 100:3 121:7)
fi
parts=()
filters=''
join=''
i=0
for cut in "${cuts[@]}"; do
    start=${cut%:*}
    duration=${cut#*:}
    parts+=(-ss "$start" -t "$duration" -i "$input")
    filters+="[$i:v]trim=end_frame=$((duration*60)),setpts=PTS-STARTPTS[v$i];"
    filters+="[$i:a]atrim=end_sample=$((duration*48000)),asetpts=PTS-STARTPTS,afade=t=in:ss=0:ns=576,afade=t=out:ss=$((duration*48000-960)):ns=960[a$i];"
    join+="[v$i][a$i]"
    i=$((i+1))
done
.tools/ffmpeg -nostdin -y -loglevel error "${parts[@]}" \
  -filter_complex "$filters${join}concat=n=$i:v=1:a=1[v][sound];[v]scale=${width}:720:flags=lanczos[picture]" \
  -map '[picture]' -map '[sound]' -c:v libx264 -preset veryfast -crf 21 -pix_fmt yuv420p -threads 6 \
  -c:a aac -b:a 224k -movflags +faststart -metadata title='HAKUR:ON • 판 위의 비행' "$out"
.tools/venv/bin/python - "$out" "$width" <<'PY'
import av,sys
with av.open(sys.argv[1]) as clip:
    stream=clip.streams.video[0]
    assert stream.codec_context.width==int(sys.argv[2]) and stream.codec_context.height==720
    assert stream.frames==28*60 and stream.average_rate==60
    assert sum(1 for frame in clip.decode(video=0))==28*60
    sound=clip.streams.audio[0]
    assert abs(float(sound.duration*sound.time_base)-28)<.03
    print(f'Highlights verified at {stream.codec_context.width}x720, 60fps, 28 seconds')
PY
