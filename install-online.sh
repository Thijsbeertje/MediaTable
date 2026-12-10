#!/usr/bin/env bash
set -Eeuo pipefail

REPO="Thijsbeertje/MediaTable"
BRANCH="no-weather"
ARCHIVE_URL="https://raw.githubusercontent.com/${REPO}/${BRANCH}/NoWeather-0.1.0.zip"

for command_name in curl unzip kpackagetool6; do
    if ! command -v "$command_name" >/dev/null 2>&1; then
        echo "ERROR: Required command not found: $command_name" >&2
        exit 1
    fi
done

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Downloading No Weather..."
curl --fail --location --silent --show-error --retry 3 \
    "$ARCHIVE_URL" -o "$TMP_DIR/NoWeather.zip"

echo "Extracting and installing the Plasma 6 widget..."
unzip -q "$TMP_DIR/NoWeather.zip" -d "$TMP_DIR"

PACKAGE_ROOT="$TMP_DIR/NoWeather"
if [[ ! -f "$PACKAGE_ROOT/install.sh" ]]; then
    echo "ERROR: No Weather archive has an unexpected layout." >&2
    exit 1
fi

bash "$PACKAGE_ROOT/install.sh"
