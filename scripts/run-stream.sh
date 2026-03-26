#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TS_FILE="$PROJECT_DIR/output/loop.ts"

if [[ ! -f "$TS_FILE" ]]; then
  echo "Missing $TS_FILE" >&2
  echo "Run ./scripts/generate-ts.sh first." >&2
  exit 1
fi

docker rm -f flayp-streaming >/dev/null 2>&1 || true

docker run -d \
  --name flayp-streaming \
  --network host \
  --restart unless-stopped \
  -v "$TS_FILE:/video.ts:ro" \
  jrottenberg/ffmpeg:4.4-ubuntu \
  -re \
  -stream_loop -1 \
  -i /video.ts \
  -c copy \
  -mpegts_flags +resend_headers \
  -f mpegts \
  "udp://239.10.10.11:1234?pkt_size=1316"

echo "Streaming loop.ts to udp://239.10.10.11:1234?pkt_size=1316"
