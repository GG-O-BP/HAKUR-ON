#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
# Short cuts on the beat from the verified in-engine capture.
set -euo pipefail
cd "$(dirname "$0")/.."
width=1600
out=dist/HAKUR-ON-Five-Mobile.mp4
cuts=(1:63:14 2:18:14 3:102:14 4:54:14 5:86:14)
if [[ ${1:-} == 4 ]];then
    out=dist/HAKUR-ON-Mobile-Highlights.mp4
    cuts=(4:12:2 4:23:4 4:38:4 4:54:14 4:70:2 4:100:3 4:121:7)
fi
seconds=0
parts=()
filters=''
join=''
i=0
for cut in "${cuts[@]}"; do
    IFS=: read -r match start duration <<<"$cut"
    input="dist/HAKUR-ON-Game$match-Mobile.mp4"
    if [[ $match == 4 ]];then input=dist/HAKUR-ON-Mobile.mp4;fi
    seconds=$((seconds+duration))
    parts+=(-threads 2 -ss "$start" -t "$duration" -i "$input")
    filters+="[$i:v]trim=end_frame=$((duration*60)),setpts=PTS-STARTPTS[v$i];"
    filters+="[$i:a]atrim=end_sample=$((duration*48000)),asetpts=PTS-STARTPTS,afade=t=in:ss=0:ns=2880,afade=t=out:ss=$((duration*48000-4800)):ns=4800[a$i];"
    join+="[v$i][a$i]"
    i=$((i+1))
done
.tools/ffmpeg -nostdin -y -loglevel error "${parts[@]}" \
  -filter_complex_threads 3 -filter_complex "$filters${join}concat=n=$i:v=1:a=1[v][sound];[v]scale=${width}:720:flags=lanczos[picture]" \
  -map '[picture]' -map '[sound]' -c:v libx264 -preset veryfast -crf 19 -pix_fmt yuv420p -threads 6 \
  -c:a aac -b:a 224k -movflags +faststart -metadata title='HAKUR:ON • 판 위의 비행' "$out"
.tools/venv/bin/python - "$out" "$width" "$seconds" <<'PY'
import av,sys
seconds=int(sys.argv[3])
with av.open(sys.argv[1]) as clip:
    stream=clip.streams.video[0]
    assert stream.codec_context.width==int(sys.argv[2]) and stream.codec_context.height==720
    assert stream.frames==seconds*60 and stream.average_rate==60
    assert sum(1 for frame in clip.decode(video=0))==seconds*60
    sound=clip.streams.audio[0]
    assert abs(float(sound.duration*sound.time_base)-seconds)<.03
    print(f'Highlights verified at {stream.codec_context.width}x720, 60fps, {seconds} seconds')
PY
.tools/venv/bin/python tests/cuts.py "$out" "${cuts[@]}"
