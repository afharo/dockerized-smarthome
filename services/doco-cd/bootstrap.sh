#! /bin/sh
# Creates the doco-cd container on the server. Run it once; from then on, doco-cd updates itself from this repo.
# Usage: ./bootstrap.sh /absolute/path/to/data-dir [target]
# With a target, it deploys .doco-cd.<target>.yml instead of .doco-cd.yml (the LLM server uses `llm`).

set -eu

DATA_DIR="${1:?Usage: $0 /absolute/path/to/data-dir [target]}"
TARGET="${2:-}"
HERE=$(cd "$(dirname "$0")" && pwd -P)
IMAGE=$(sed -n 's/^ *image: *//p' "$HERE/compose.yml")

if ! grep -qx "DATA_DIR=$DATA_DIR" "$DATA_DIR/doco-cd/host.env"; then
  echo "$DATA_DIR/doco-cd/host.env must exist and contain DATA_DIR=$DATA_DIR" >&2
  exit 1
fi

POLL_CONFIG="- url: https://github.com/afharo/dockerized-smarthome.git
  reference: main"
if [ -n "$TARGET" ]; then
  POLL_CONFIG="$POLL_CONFIG
  target: $TARGET"
fi

docker volume create doco-cd_data > /dev/null

docker run --rm \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v doco-cd_data:/data \
  -v "$DATA_DIR/doco-cd:/config:ro" \
  -e TZ=Europe/Madrid \
  -e SELF_UPDATE_ENABLED=true \
  -e POLL_CONFIG="$POLL_CONFIG" \
  "$IMAGE" apply-self --bootstrap
