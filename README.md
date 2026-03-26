# Flayp Streaming

Flayp Streaming is a lightweight digital signage project built around FFmpeg and Docker to process and deliver media in a simple, reliable, and deployment-friendly Linux environment.

It reflects real deployment work and a practical infrastructure approach focused on stability, portability, and operational simplicity rather than tutorial-only code.

Demo included in the repository:

- [Watch the streaming demo](./streampromo.webm)

## Project Summary

Flayp Streaming packages media preparation and delivery into a small, repeatable Linux workflow. It uses FFmpeg to convert image or video assets into a loop-friendly transport stream and runs the stream inside Docker for simple deployment, predictable behavior, and low operational overhead.

## Supported Media

Flayp Streaming supports both:

- Still images such as JPG and PNG.
- Video files such as MP4.

An image can be converted into a short MP4 and then processed into the final transport-stream output. A video can go directly through the transport-stream generation workflow.

## Architecture

```mermaid
flowchart LR
    A[Source Media<br/>Image or MP4] --> B[FFmpeg Processing<br/>Create loopable media]
    B --> C[output/loop.ts<br/>MPEG-TS file]
    C --> D[Docker Container<br/>FFmpeg runtime]
    D --> E[UDP Multicast<br/>239.10.10.11:1234]
    E --> F[Signage Player<br/>Screen or Endpoint]
```

## Why This Project Matters

This project demonstrates production-minded infrastructure work rather than tutorial-only media scripting:

- Containerized deployment for repeatable setup across environments.
- FFmpeg-based media processing for practical signage and streaming workflows.
- Lightweight architecture that keeps runtime dependencies simple.
- Operational focus on reliability, portability, and easy redeployment.
- Clear relevance to Linux systems, media pipelines, and DevOps-style delivery.

## Recruiter Snapshot

Flayp Streaming shows hands-on experience with Dockerized media infrastructure, FFmpeg processing, Linux-based deployment, and practical service design. The emphasis is on building something small, stable, and usable in a real environment, not on overengineering a demo.

## Recruiter Highlights

- Built a lightweight media delivery workflow using Docker, FFmpeg, and Linux shell automation.
- Structured the project around repeatable deployment, predictable runtime behavior, and operational simplicity.
- Demonstrates practical infrastructure thinking across media processing, containerization, and service execution.

## Client Value

Flayp Streaming is designed around a straightforward business need: deliver media reliably with minimal setup complexity. It reduces deployment friction by packaging the runtime inside Docker and keeps maintenance simple by separating media preparation from streaming.

## Use Cases

- Digital signage deployments that need simple media playback pipelines.
- Internal display systems for offices, retail spaces, hospitality, or reception screens.
- Lightweight streaming environments where easy rollout and low maintenance matter.
- Controlled Linux-based media delivery setups for testing, demos, or operational displays.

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
- `scripts/image-to-video.sh` converts a single image into a standard MP4 file.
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

In image mode, the script now performs two steps automatically:

1. Convert the image into `output/from-image.mp4`.
2. Convert that MP4 into `output/loop.ts`.

The container does not read the image directly. It reads the generated transport-stream file. The workflow is:

1. Change the source image.
2. Regenerate the MP4 and TS outputs.
3. Restart the streaming container.

## Change To A Video Instead

If you want to use an MP4 instead of a still image:

```bash
./scripts/generate-ts.sh video assets/source.mp4
./scripts/run-stream.sh
```

## Create A Video From A Single Image

Yes. A single image can be turned into a standard MP4 file, then streamed like any other video source.

Use the helper script:

```bash
./scripts/image-to-video.sh assets/source.jpg output/from-image.mp4 10
```

This creates a 10-second MP4 from one image.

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

If you want to build the intermediate MP4 yourself first:

```bash
./scripts/image-to-video.sh assets/source.jpg output/from-image.mp4 10
./scripts/generate-ts.sh video output/from-image.mp4
./scripts/run-stream.sh
```

To stop the stream:

```bash
docker rm -f flayp-streaming
```
