#!/bin/bash
#
# Runs inside the protobuf compiler container (see README).
#
# ./proto_input      this app's .proto files
# ./hyttahub_models  (optional) hyttahub's lib/models, so app protos can
#                    `import "optimistic_replay.proto";` and friends
# ./flutter_output   generated Dart, i.e. lib/proto
set -e

HYTTAHUB_MODELS=./hyttahub_models

HYTTAHUB_PROTO_PATH=()
if [ -d "$HYTTAHUB_MODELS" ]; then
  HYTTAHUB_PROTO_PATH=(--proto_path="$HYTTAHUB_MODELS")
fi

# The app's own directory comes first, so a local file always wins over a
# hyttahub file of the same name. Only the app's files are generated; imported
# hyttahub files are not, so no duplicate Dart classes are produced.
protoc --dart_out=grpc:./flutter_output \
  --proto_path=./proto_input \
  "${HYTTAHUB_PROTO_PATH[@]}" \
  --proto_path="$(dirname "$(which protoc)")/../include" \
  ./proto_input/*.proto

# protoc_plugin emits imports relative to the proto path, so an import of
# hyttahub's optimistic_replay.proto comes out as
#   import 'optimistic_replay.pb.dart' as $0;
# which does not exist in this package. Point every import of a hyttahub-only
# file at the library's generated code instead, so there is exactly one Dart
# class per message.
if [ -d "$HYTTAHUB_MODELS" ]; then
  for proto in "$HYTTAHUB_MODELS"/*.proto; do
    name=$(basename "$proto" .proto)
    [ -e "./proto_input/$name.proto" ] && continue
    for ext in pb pbenum pbjson; do
      sed -i \
        "s#import '$name\.$ext\.dart'#import 'package:hyttahub/proto/$name.$ext.dart'#g" \
        ./flutter_output/*.dart
    done
  done
fi
