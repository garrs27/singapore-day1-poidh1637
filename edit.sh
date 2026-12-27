#!/usr/bin/env bash
set -euo pipefail
mkdir -p clips out
dl(){ curl -sL --retry 3 "https://drive.usercontent.google.com/download?export=download&confirm=t&id=$1" -o "clips/$2"; ls -la "clips/$2"; }
dl 1ErogcFMDRa4SFPbCYyplq_PLE2SiGnLV hook.mov
dl 1F-GeSx75dPpkzovP3iA9UVvTUmMCEOjg wing.mov
dl 12LRtRBYwd1D0cW9KFJnJ2jZbpuGoYK-Z arrive.mov
dl 1Q-UFiNzSAgdPtScwmzxl-_UP24DAZuEa map.mov
dl 1p0SdYUDp-Lh16khOHCRQrRptq0Hh9zjA train.mov
dl 1NT5HbLgBVd1QmkEdOJIPjg6Vwiwz9gMY bowl.mov
for f in clips/*.mov; do echo "== $f"; ffprobe -v error -show_entries format=duration -show_entries stream=width,height,codec_type -of csv "$f" || true; done
FONT=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
seg(){ # in start dur out line1 line2 fontsize y
  VF="scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,fps=30,drawtext=fontfile=$FONT:text='$5':fontsize=$7:fontcolor=white:borderw=6:bordercolor=black@0.85:x=(w-text_w)/2:y=$8"
  [ -n "$6" ] && VF="$VF,drawtext=fontfile=$FONT:text='$6':fontsize=$7:fontcolor=white:borderw=6:bordercolor=black@0.85:x=(w-text_w)/2:y=$8+$7+18"
  ffmpeg -y -v error -ss "$2" -t "$3" -i "clips/$1" -vf "$VF" -an -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p "out/$4"
}
seg hook.mov   0.3 2.2 s1.mp4 'HALFWAY AROUND' 'THE WORLD...' 72 220
seg wing.mov   0.5 2.0 s2.mp4 'one flight' '' 76 1560
seg arrive.mov 0.5 2.0 s3.mp4 'touchdown, Singapore' '' 68 1560
seg map.mov    0.5 1.8 s4.mp4 'one MRT map' '' 76 1560
seg train.mov  0.5 2.0 s5.mp4 'one ride across the city' '' 64 1560
seg bowl.mov   0.5 2.8 s6.mp4 '...for THIS bowl.' 'Day 1, done.' 76 220
printf "file 's1.mp4'\nfile 's2.mp4'\nfile 's3.mp4'\nfile 's4.mp4'\nfile 's5.mp4'\nfile 's6.mp4'\n" > out/list.txt
ffmpeg -y -v error -f concat -safe 0 -i out/list.txt -c copy out/video_silent.mp4
# original synth music: warm chord plucks (C-Am-F-G), generated, no samples
ffmpeg -y -v error -f lavfi -i "aevalsrc=0.22*sin(2*PI*261.63*t)*exp(-2*mod(t\,3.2))+0.18*sin(2*PI*329.63*t)*exp(-2*mod(t+0.8\,3.2))+0.18*sin(2*PI*392*t)*exp(-2*mod(t+1.6\,3.2))+0.15*sin(2*PI*523.25*t)*exp(-2*mod(t+2.4\,3.2))+0.10*sin(2*PI*130.81*t):s=44100:d=12.8" -af "afade=t=in:d=0.3,afade=t=out:st=11.8:d=1.0,alimiter=limit=0.9" out/music.wav
ffmpeg -y -v error -i out/video_silent.mp4 -i out/music.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 160k -shortest out/singapore-day1-poidh1637.mp4
ffmpeg -y -v error -ss 1.0 -i out/singapore-day1-poidh1637.mp4 -frames:v 1 -q:v 3 out/poster.jpg
ffprobe -v error -show_entries format=duration,size -show_entries stream=width,height,codec_type -of default=noprint_wrappers=1 out/singapore-day1-poidh1637.mp4
