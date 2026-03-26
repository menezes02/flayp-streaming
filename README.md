# Flayp Streaming

Flayp Streaming is a lightweight digital signage project built around FFmpeg and Docker to process and deliver media in a simple, reliable, and deployment-friendly Linux environment.

It reflects real deployment work and a practical infrastructure approach focused on stability, portability, and operational simplicity rather than tutorial-only code.

## Project Summary

Flayp Streaming packages a media processing and delivery workflow into a small Dockerized setup that can be deployed quickly and run predictably. The project uses FFmpeg to prepare loop-friendly media and stream it over UDP multicast, making it suitable for lightweight signage and controlled media delivery scenarios.

## What It Does

The remote setup works like this:

1. A source asset is prepared on the host.
2. FFmpeg converts that source into a loop-friendly MPEG-TS file.
3. A Docker container based on `jrottenberg/ffmpeg:4.4-ubuntu` mounts that `.ts` file read-only.
4. FFmpeg inside the container loops the file forever and multicasts it over UDP.

Current container behavior:

- Container name: `flayp-streaming`
- Image: `jrottenberg/ffmpeg:4.4-ubuntu`
- Mounted file: `output/loop.ts` -> `/video.ts`
- Output: `udp://239.10.10.11:1234?pkt_size=1316`

## Project Layout

- `assets/` holds your input media.
- `output/` holds generated transport-stream files.
- `scripts/generate-ts.sh` builds `output/loop.ts` from an image or MP4.
- `scripts/run-stream.sh` starts the multicast Docker container.
- `docker-compose.yml` runs the same stream through Compose.

## Change The Image

If you want to stream a different image:

1. Replace `assets/source.jpg` with your own image.
2. Run:

```bash
./scripts/generate-ts.sh image assets/source.jpg
./scripts/run-stream.sh
```

The image is not changed inside the container. The container only reads the generated `output/loop.ts` file. So the correct workflow is:

1. Change the source image.
2. Regenerate `output/loop.ts`.
3. Restart the streaming container.

## Change To A Video Instead

If you want to use an MP4 instead of a still image:

```bash
./scripts/generate-ts.sh video assets/source.mp4
./scripts/run-stream.sh
```

## Create A Video From A Single Image

Yes, that is possible. A single image can be turned into a normal MP4 video with FFmpeg, then streamed like any other video file.

Example:

```bash
ffmpeg -y \
  -loop 1 \
  -i assets/source.jpg \
  -t 10 \
  -vf "scale=1280:720,fps=25,format=yuv420p" \
  -c:v libx264 \
  -preset veryfast \
  output/from-image.mp4
```

What this does:

- `-loop 1` repeats the image as video frames.
- `-t 10` makes the output video 10 seconds long.
- `scale=1280:720,fps=25,format=yuv420p` makes the file more compatible for playback and streaming.
- `libx264` creates a standard H.264 MP4 file.

After that, you can stream the MP4 through this project:

```bash
./scripts/generate-ts.sh video output/from-image.mp4
./scripts/run-stream.sh
```

## Default Stream Settings

- Multicast IP: `239.10.10.11`
- UDP port: `1234`
- Packet size: `1316`
- Resolution: `1280x720`
- Frame rate: `25 fps`
- Video codec: `libx264`

These defaults match the final remote setup more closely than the older experiments in shell history.

## Streaming Approach Notes

This project follows a simple and stable workflow:

- First version: loop a single JPEG directly with FFmpeg.
- Later version: convert an image to MP4 and stream that.
- Final version: prebuild `loop.ts` and have Docker loop it with `-c copy`, which is simpler and more stable.

This repo follows the final approach.

## Requirements

- Docker
- FFmpeg on the host

## Quick Start

```bash
mkdir -p output
./scripts/generate-ts.sh image assets/source.jpg
./scripts/run-stream.sh
```

To stop the stream:

```bash
docker rm -f flayp-streaming
```
