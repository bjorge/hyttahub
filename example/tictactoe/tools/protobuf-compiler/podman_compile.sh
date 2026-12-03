#!/bin/bash
# Regenerates lib/proto from lib/models. Run from anywhere.
#
# Mounts this directory's compile_proto.sh over the copy baked into the image,
# so script changes take effect without rebuilding it.
set -e
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_DIR="$SCRIPT_DIR/../.."
HYTTAHUB_DIR="$APP_DIR/../.."
IMAGE_NAME="${IMAGE_NAME:-localhost/formproto-protobuf-compiler-image}"

if command -v podman >/dev/null 2>&1; then TOOL=podman
elif command -v docker >/dev/null 2>&1; then TOOL=docker
else echo "Error: neither podman nor docker found." >&2; exit 1
fi

INTERACTIVE_FLAG="-it"
[ -t 0 ] || INTERACTIVE_FLAG="-i"

$TOOL run --rm $INTERACTIVE_FLAG \
  --name tictactoe-protobuf-compiler-container \
  -v "$SCRIPT_DIR/compile_proto.sh:/workspace/compile_proto.sh:ro" \
  -v "$APP_DIR/lib/models:/workspace/proto_input:ro" \
  -v "$HYTTAHUB_DIR/lib/models:/workspace/hyttahub_models:ro" \
  -v "$APP_DIR/lib/proto:/workspace/flutter_output" \
  "$IMAGE_NAME" \
  /workspace/compile_proto.sh
