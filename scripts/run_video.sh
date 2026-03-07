#!/bin/bash
ffmpeg -hide_banner -loglevel info \
  -re -f lavfi -i 'testsrc=size=1280x720:rate=30' \
  -vf "drawtext=fontfile=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf:text='%{localtime\:%T.%3N}':fontcolor=white:fontsize=96:box=1:boxcolor=black@0.8:boxborderw=10:x=(w-text_w)/2:y=(h-text_h)/2" \
  -map 0:v -c:v libx264 -preset ultrafast -tune zerolatency -b:v 2M -g 30 -f rtsp -rtsp_transport udp rtsp://mediamtx:8554/udp_stream \
  -map 0:v -c:v libx264 -preset ultrafast -tune zerolatency -b:v 2M -g 30 -f mpegts 'srt://mediamtx:8890?streamid=publish:srt_stream'
