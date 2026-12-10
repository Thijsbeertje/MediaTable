#!/usr/bin/env bash
set -Eeuo pipefail

REPO="Thijsbeertje/MediaTable"
ARCHIVE_REVISION="d644c4d3b333b3f94fdf15e51463640ac787d1db"
ARCHIVE_URL="https://raw.githubusercontent.com/${REPO}/${ARCHIVE_REVISION}/NoWeather-0.1.2.tar.gz"

# Pinned QML source containing the tall layout and expanded forecast.
PATCH_REVISION="9d43328ca28181ac9e7cdde1e36986dbd49e79b6"
PATCH_URL="https://raw.githubusercontent.com/${REPO}/${PATCH_REVISION}/NoWeather-main-tall-enhanced.qml"
PACKAGE_DIR="${HOME}/.local/share/plasma/plasmoids/com.noweather.plasmoid"
PATCH_TARGET="${PACKAGE_DIR}/contents/ui/main.qml"

for command_name in curl tar kpackagetool6; do
    if ! command -v "$command_name" >/dev/null 2>&1; then
        echo "ERROR: Required command not found: $command_name" >&2
        exit 1
    fi
done

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

# Only install the base package when No Weather is not installed yet.
# Existing installations are updated in place, avoiding an unnecessary
# reinstall of the older base archive.
if [[ ! -f "$PATCH_TARGET" ]]; then
    echo "No existing No Weather installation found; installing base package..."
    curl --fail --location --silent --show-error --retry 3 \
        "$ARCHIVE_URL" -o "$TMP_DIR/NoWeather.tar.gz"
    tar --extract --gzip --file "$TMP_DIR/NoWeather.tar.gz" --directory "$TMP_DIR"

    PACKAGE_ROOT="$TMP_DIR/NoWeather"
    if [[ ! -f "$PACKAGE_ROOT/install.sh" ]]; then
        echo "ERROR: No Weather archive has an unexpected layout." >&2
        exit 1
    fi

    bash "$PACKAGE_ROOT/install.sh"
else
    echo "Existing No Weather installation found; updating it in place..."
fi

echo "Downloading the updated forecast layout..."
curl --fail --location --silent --show-error --retry 3 \
    "$PATCH_URL" -o "$TMP_DIR/main.qml"

if [[ ! -f "$PATCH_TARGET" ]]; then
    echo "ERROR: Installed No Weather QML file was not found at:" >&2
    echo "  $PATCH_TARGET" >&2
    exit 1
fi

install -m 0644 "$TMP_DIR/main.qml" "$PATCH_TARGET"
echo "Updated No Weather layout installed."
echo "Close and reopen the widget (or restart plasmashell) to reload it."
