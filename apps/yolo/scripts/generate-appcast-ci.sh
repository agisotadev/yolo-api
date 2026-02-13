#!/bin/bash
set -euo pipefail

# =============================================================================
# Generate Sparkle Appcast for CI
# - Signs release ZIP with SPARKLE_PRIVATE_KEY
# - Emits appcast.xml with yolo.zed.md URLs (no GitHub dependency)
# =============================================================================

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "${SCRIPT_DIR}/config.sh"

log_info "Generating appcast for CI..."

SPARKLE_DIR="${PROJECT_DIR}/.sparkle"
SPARKLE_BIN="${SPARKLE_DIR}/bin"
SIGN_UPDATE="${SPARKLE_BIN}/sign_update"

if [ ! -f "$SIGN_UPDATE" ]; then
    log_step "Downloading Sparkle tools..."
    mkdir -p "${SPARKLE_DIR}"

    SPARKLE_VERSION="2.6.4"
    SPARKLE_URL="https://github.com/sparkle-project/Sparkle/releases/download/${SPARKLE_VERSION}/Sparkle-${SPARKLE_VERSION}.tar.xz"

    curl -fsSL "$SPARKLE_URL" | tar xJ -C "${SPARKLE_DIR}"

    if [ ! -f "$SIGN_UPDATE" ]; then
        log_error "Failed to download Sparkle tools"
        exit 1
    fi
    log_info "Sparkle tools downloaded to ${SPARKLE_DIR}"
fi

if [ ! -d "$RELEASE_DIR" ] || [ -z "$(ls -A "$RELEASE_DIR" 2>/dev/null)" ]; then
    log_error "No release files found in ${RELEASE_DIR}"
    exit 1
fi

if [ -z "${SPARKLE_PRIVATE_KEY:-}" ]; then
    log_error "SPARKLE_PRIVATE_KEY environment variable not set"
    exit 1
fi

CURRENT_VERSION=$(get_version)
BUILD_NUMBER=$(get_build_number)
BASE_URL="${RELEASE_BASE_URL%/}"
APPCAST_SOURCE_URL="${RELEASE_APPCAST_URL:-${BASE_URL}/appcast.xml}"

log_info "Generating appcast for version ${CURRENT_VERSION} (build ${BUILD_NUMBER})"
log_info "Using release base URL: ${BASE_URL}"

ZIP_FILE=$(find "$RELEASE_DIR" -name "*.zip" -type f | head -1)
if [ -z "$ZIP_FILE" ]; then
    log_error "No ZIP file found in ${RELEASE_DIR}"
    exit 1
fi

ZIP_SIZE=$(stat -f%z "$ZIP_FILE")
ZIP_NAME=$(basename "$ZIP_FILE")
DOWNLOAD_URL="${BASE_URL}/${ZIP_NAME}"

log_step "Signing ZIP file with Sparkle..."
SIGNATURE=$(echo "$SPARKLE_PRIVATE_KEY" | "$SIGN_UPDATE" --ed-key-file - "$ZIP_FILE" 2>/dev/null | grep "sparkle:edSignature" | sed 's/.*sparkle:edSignature="\([^"]*\)".*/\1/')
if [ -z "$SIGNATURE" ]; then
    log_error "Failed to generate Sparkle signature"
    exit 1
fi
log_info "Generated signature: ${SIGNATURE:0:20}..."

IS_BETA=false
if [[ "$CURRENT_VERSION" == *"-beta"* ]] || [[ "$CURRENT_VERSION" == *"-alpha"* ]] || [[ "$CURRENT_VERSION" == *"-rc"* ]]; then
    IS_BETA=true
fi

NEW_ITEM="        <item>
            <title>Version ${CURRENT_VERSION}</title>
            <sparkle:version>${BUILD_NUMBER}</sparkle:version>
            <sparkle:shortVersionString>${CURRENT_VERSION}</sparkle:shortVersionString>"

if [[ "$IS_BETA" == true ]]; then
    NEW_ITEM="${NEW_ITEM}
            <sparkle:channel>beta</sparkle:channel>"
fi

NEW_ITEM="${NEW_ITEM}
            <pubDate>$(date -R)</pubDate>
            <enclosure url=\"${DOWNLOAD_URL}\"
                       sparkle:edSignature=\"${SIGNATURE}\"
                       length=\"${ZIP_SIZE}\"
                       type=\"application/octet-stream\"/>
        </item>"

EXISTING_ITEMS=""
log_step "Attempting to merge existing appcast from ${APPCAST_SOURCE_URL}..."
EXISTING_APPCAST=$(curl -fsSL "$APPCAST_SOURCE_URL" 2>/dev/null || true)
if [[ -n "$EXISTING_APPCAST" ]] && [[ "$EXISTING_APPCAST" == *"<item>"* ]]; then
    log_info "Found existing appcast, merging entries"

    EXISTING_ITEMS=$(echo "$EXISTING_APPCAST" | sed -n '/<item>/,/<\/item>/p')
    EXISTING_ITEMS=$(echo "$EXISTING_ITEMS" | awk -v ver="$CURRENT_VERSION" '
        BEGIN { in_item=0; item="" }
        /<item>/ { in_item=1; item=$0 "\n"; next }
        in_item { item = item $0 "\n" }
        /<\/item>/ {
            in_item=0
            if (item !~ ">" ver "<") {
                printf "%s", item
            }
            item=""
        }
    ')
else
    log_info "No existing appcast available, creating fresh file"
fi

cat > "${APPCAST_PATH}" <<EOF
<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle" xmlns:dc="http://purl.org/dc/elements/1.1/">
    <channel>
        <title>${PROJECT_NAME}</title>
        <link>${BASE_URL}</link>
        <description>Most recent changes with links to updates.</description>
        <language>en</language>
${NEW_ITEM}
${EXISTING_ITEMS}
    </channel>
</rss>
EOF

if [ ! -f "${APPCAST_PATH}" ]; then
    log_error "Appcast generation failed"
    exit 1
fi

log_info "Appcast generated: ${APPCAST_PATH}"
cat "${APPCAST_PATH}"
