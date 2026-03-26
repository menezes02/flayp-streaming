#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <image|video> <input-file>" >&2
  exit 1
fi

MODE="$1"
INPUT="$2"
OUTPUT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/output"
OUTPUT_TS="$OUTPUT_DIR/loop.ts"

mkdir -p "$OUTPUT_DIR"

case "$MODE" in
  image)
    ffmpeg -y \
      -loop 1 \
      -i "$INPUT" \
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
    ;;
  video)
    ffmpeg -y \
      -stream_loop -1 \
      -i "$INPUT" \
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
    ;;
  *)
    echo "Invalid mode: $MODE. Use image or video." >&2
    exit 1
    ;;
esac

echo "Created $OUTPUT_TS"
