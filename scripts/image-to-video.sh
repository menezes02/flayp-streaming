#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 || $# -gt 3 ]]; then
  echo "Usage: $0 <input-image> <output-mp4> [duration-seconds]" >&2
  exit 1
fi

INPUT_IMAGE="$1"
OUTPUT_MP4="$2"
DURATION="${3:-10}"

mkdir -p "$(dirname "$OUTPUT_MP4")"

ffmpeg -y \
  -loop 1 \
  -i "$INPUT_IMAGE" \
  -t "$DURATION" \
  -vf "scale=1280:720,fps=25,format=yuv420p" \
  -c:v libx264 \
  -preset veryfast \
  "$OUTPUT_MP4"

echo "Created $OUTPUT_MP4"
