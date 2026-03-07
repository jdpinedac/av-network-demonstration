# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.0.1] - 2026-03-07

### Added

- Dual video streaming (UDP/RTSP + SRT) via FFmpeg with H.264 encoding
- WebRTC playback through [MediaMTX](https://github.com/bluenviron/mediamtx) media server
- Custom video input support via `media/` folder with automatic detection and infinite looping
- Test pattern (SMPTE bars) as default fallback when no custom video is provided
- Local time clock overlay in the top-left corner of both streams
- Interactive demo control panel (`demo-control.sh`) with 7 preset impairment levels
- Configurable packet loss injection script (`inject_loss.sh`) with adjustable percentage
- Configurable jitter injection script (`inject_jitter.sh`) with adjustable delay and variance
- Network restoration script (`clear_network.sh`)
- Docker Compose orchestration with isolated `av-net` bridge network
- CI/CD pipeline with Hadolint, ShellCheck, Docker Compose validation, and image build
- Dependabot configuration for Docker and GitHub Actions dependencies
- Mermaid architecture diagram in README
- MIT License

### Technical Details

- Base image: Ubuntu 24.04 with FFmpeg, iproute2, and tzdata
- Video encoding: libx264 ultrafast/zerolatency at 2 Mbps, 1280x720, 30fps
- Network impairments applied via `tc netem` with `NET_ADMIN` capability
- Timezone configured via `TZ=America/Bogota` environment variable
- FFmpeg `filter_complex` with `split` filter ensures both streams receive identical video

[0.0.1]: https://github.com/jdpinedac/av-network-demonstration/releases/tag/v0.0.1
