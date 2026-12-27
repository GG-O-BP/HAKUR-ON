#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
# Six cuts on the beat from the verified in-engine capture.
set -euo pipefail
cd "$(dirname "$0")/.."
input=dist/HAKUR-ON_Game4.mp4
parts=()
filters=''
join=''
i=0
for cut in 23:5 38:4 57:6 70:2 100:4 121:7; do
    start=${cut%:*}
    duration=${cut#*:}
    parts+=(-ss "$start" -t "$duration" -i "$input")
    filters+="[$i:v]trim=end_frame=$((duration*60)),setpts=PTS-STARTPTS[v$i];"
    filters+="[$i:a]atrim=end_sample=$((duration*48000)),asetpts=PTS-STARTPTS,afade=t=in:ss=0:ns=576,afade=t=out:ss=$((duration*48000-960)):ns=960[a$i];"
    join+="[v$i][a$i]"
    i=$((i+1))
done
.tools/ffmpeg -nostdin -y -loglevel error "${parts[@]}" \
  -filter_complex "$filters${join}concat=n=$i:v=1:a=1[v][sound];[v]scale=1280:720:flags=lanczos[picture]" \
  -map '[picture]' -map '[sound]' -c:v libx264 -preset veryfast -crf 21 -pix_fmt yuv420p -threads 6 \
  -c:a aac -b:a 224k -movflags +faststart -metadata title='HAKUR:ON • 판 위의 비행' dist/HAKUR-ON-Highlights.mp4
.tools/venv/bin/python - <<'PY'
import av
with av.open('dist/HAKUR-ON-Highlights.mp4') as clip:
    stream=clip.streams.video[0]
    assert stream.frames==28*60 and stream.average_rate==60
    assert sum(1 for frame in clip.decode(video=0))==28*60
    sound=clip.streams.audio[0]
    assert abs(float(sound.duration*sound.time_base)-28)<.03
    print('Highlights verified at 1280x720, 60fps, 28 seconds')
PY
