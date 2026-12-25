#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
export PATH="$HOME/.pub-cache/bin:$PATH"

backups=lib/modules/more/data_and_storage/providers/proto
for filename in proto/*.proto; do
    protoc --experimental_allow_proto3_optional --proto_path=proto --dart_out="$backups" "$filename"
done
protoc --proto_path=proto/mihon --dart_out=lib/models/proto proto/mihon/mihon_extension_store.proto

# Only the messages are used.
for out in "$backups" lib/models/proto; do
    rm -f "$out"/*.pbenum.dart "$out"/*.pbjson.dart "$out"/*.pbserver.dart
done
