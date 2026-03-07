#!/bin/bash

# Check if a custom video exists in /media/
VIDEO_FILE=$(find /media -maxdepth 1 -type f \( -name "*.mp4" -o -name "*.mkv" -o -name "*.avi" -o -name "*.mov" -o -name "*.ts" \) 2>/dev/null | head -1)

if [ -n "$VIDEO_FILE" ]; then
  echo "Using custom video: $VIDEO_FILE"
  INPUT=(-stream_loop -1 -re -i "$VIDEO_FILE")
else
  echo "No video found in /media/, using test pattern"
  INPUT=(-re -f lavfi -i "testsrc=size=1280x720:rate=30")
fi

ffmpeg -hide_banner -loglevel info \
  "${INPUT[@]}" \
  -filter_complex "[0:v]scale=1280:720,drawtext=fontfile=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf:text='%{localtime\:%T}':fontcolor=white:fontsize=36:box=1:boxcolor=black@0.8:boxborderw=5:x=10:y=10,split=2[udp][srt]" \
  -map "[udp]" -c:v libx264 -preset ultrafast -tune zerolatency -b:v 2M -g 30 -f rtsp -rtsp_transport udp rtsp://mediamtx:8554/udp_stream \
  -map "[srt]" -c:v libx264 -preset ultrafast -tune zerolatency -b:v 2M -g 30 -f mpegts 'srt://mediamtx:8890?streamid=publish:srt_stream'
