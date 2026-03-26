#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <image|video> <input-file>" >&2
  exit 1
fi

MODE="$1"
INPUT="$2"
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUTPUT_DIR="$PROJECT_DIR/output"
OUTPUT_TS="$OUTPUT_DIR/loop.ts"

mkdir -p "$OUTPUT_DIR"

build_ts_from_video() {
  local input_file="$1"

  ffmpeg -y \
    -stream_loop -1 \
    -i "$input_file" \
    -vf "scale=1280:720,fps=25,format=yuv420p" \
    -c:v libx264 \
    -preset slow \
    -profile:v high \
    -level 4.0 \
    -b:v 2M \
    -maxrate 2M \
    -bufsize 4M \
    -g 50 \
    -keyint_min 50 \
    -sc_threshold 0 \
    -flags +cgop \
    -t 300 \
    -f mpegts \
    "$OUTPUT_TS"
}

case "$MODE" in
  image)
    TEMP_MP4="$OUTPUT_DIR/from-image.mp4"

    ffmpeg -y \
      -loop 1 \
      -i "$INPUT" \
      -t 10 \
      -vf "scale=1280:720,fps=25,format=yuv420p" \
      -c:v libx264 \
      -preset veryfast \
      "$TEMP_MP4"

    build_ts_from_video "$TEMP_MP4"
    echo "Created $TEMP_MP4"
    ;;
  video)
    build_ts_from_video "$INPUT"
    ;;
  *)
    echo "Invalid mode: $MODE. Use image or video." >&2
    exit 1
    ;;
esac

echo "Created $OUTPUT_TS"
