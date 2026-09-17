#!/usr/bin/env nix-shell
#!nix-shell -i bash -p gnugrep gnused nix jq
# shellcheck shell=bash

set -eu -o pipefail

echo "Windmill UI builder: UPDATING"

# ASSUMES; The UI builder package is described in "ui_builder_artifact.json", consumed by post-install script "untar_ui_builder.js"
# REF; https://github.com/windmill-labs/windmill/blob/v1.813.0/frontend/scripts/untar_ui_builder.js#L19

WINDMILL_LATEST_VERSION=$(curl ${GITHUB_TOKEN:+-u ":$GITHUB_TOKEN"} --silent --fail --location "https://api.github.com/repos/windmill-labs/windmill/releases/latest" | jq --raw-output .tag_name)
UI_BUILDER_ARTIFACT=$(curl ${GITHUB_TOKEN:+-u ":$GITHUB_TOKEN"} --silent --fail --location "https://github.com/windmill-labs/windmill/raw/$WINDMILL_LATEST_VERSION/frontend/scripts/ui_builder_artifact.json")

PACKAGE_DIR=$(dirname "$(readlink --canonicalize-existing "${BASH_SOURCE[0]}")")
OUTPUT_FILE="$PACKAGE_DIR/ui_builder.nix"
NEW_URL=$(echo "$UI_BUILDER_ARTIFACT" | jq --raw-output '"\(.baseUrl)/ui_builder-\(.version).tar.gz"')

TEMP_FILE="$OUTPUT_FILE.tmp"
cat > "$TEMP_FILE" <<EOF
# auto-generated file -- DO NOT EDIT!
{ fetchzip }:

fetchzip {
  url = "$NEW_URL";
  sha256 = "$(nix-prefetch-url --type sha256 --unpack "$NEW_URL")";
  stripRoot = false;
}
EOF

mv "$TEMP_FILE" "$OUTPUT_FILE"

echo "Windmill UI builder: UPDATE DONE"
