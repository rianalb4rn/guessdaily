#!/bin/bash
# Record the GuessDaily demo video: Xvfb + Chrome kiosk + ffmpeg x11grab.
# Two segments: (1) the live realm page on Onyx gnoweb, (2) the on-chain
# proof board (local HTML). Concatenated into demo.mp4.
set -u
cd ~/workspace/gnome-tavern
export NO_PROXY=localhost,127.0.0.1 no_proxy=localhost,127.0.0.1

REALM_URL="https://onyx.testnets.gno.land/r/g180rdcvad3u2ar2tnndmxx0ev72ut27zlnu3372/guessdaily"
# Sanity: the realm page must load before recording.
curl -s -m 20 "$REALM_URL" | grep -q "guessdaily" || { echo "REALM PAGE DID NOT LOAD"; exit 1; }

export DISPLAY=:99
Xvfb :99 -screen 0 1280x720x24 > /tmp/xvfb-guess.log 2>&1 &
sleep 2

record_segment() {
  local url="$1" out="$2" secs="$3"
  pkill -f "google-chrome" 2>/dev/null; sleep 1
  google-chrome --kiosk --no-sandbox --disable-gpu --disable-dev-shm-usage \
    --disable-features=Translate --no-first-run --user-data-dir=/tmp/chrome-profile-guess \
    --proxy-server="$https_proxy" \
    "$url" > /tmp/chrome-guess.log 2>&1 &
  sleep 5
  ffmpeg -y -f x11grab -video_size 1280x720 -framerate 15 -i :99 \
    -t "$secs" -c:v libx264 -preset veryfast -pix_fmt yuv420p "$out" > /tmp/ffmpeg-guess.log 2>&1
  echo "segment $out done"
}

record_segment "$REALM_URL" seg1.mp4 25
record_segment "file:///home/hatch/workspace/gnome-tavern/demo-board.html" seg2.mp4 30

pkill -f "google-chrome" 2>/dev/null; pkill -f "Xvfb :99" 2>/dev/null

# Concatenate.
printf "file 'seg1.mp4'\nfile 'seg2.mp4'\n" > concat.txt
ffmpeg -y -f concat -safe 0 -i concat.txt -c copy demo.mp4 > /tmp/ffmpeg-concat.log 2>&1
rm -f seg1.mp4 seg2.mp4 concat.txt
ls -l demo.mp4
ffprobe -v error -show_entries format=duration -of csv=p=0 demo.mp4
