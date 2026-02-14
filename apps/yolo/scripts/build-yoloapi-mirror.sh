#!/bin/bash
set -euo pipefail

# =============================================================================
# Build YoloAPI mirror artifact + latest.json manifest for yolo.zed.md
# =============================================================================

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "${SCRIPT_DIR}/config.sh"

check_command go
check_command tar
check_command shasum

YOLOAPI_PROJECT_DIR="${PROJECT_DIR}/../yoloapi"
MIRROR_DIR="${RELEASE_DIR}/yoloapi"
BASE_URL="${RELEASE_BASE_URL%/}"
if [ -n "${GITHUB_REF_NAME:-}" ] && [[ "${GITHUB_REF_NAME}" == v* ]]; then
    VERSION="${GITHUB_REF_NAME#v}"
else
    VERSION="${YOLOAPI_VERSION:-$(get_version)}"
fi

if [ ! -d "${YOLOAPI_PROJECT_DIR}" ]; then
    log_error "YoloAPI project directory not found: ${YOLOAPI_PROJECT_DIR}"
    exit 1
fi

mkdir -p "${MIRROR_DIR}"
ARTIFACT_NAME="yoloapi_${VERSION}_darwin_arm64.tar.gz"
BINARY_PATH="${MIRROR_DIR}/yoloapi"
ARTIFACT_PATH="${MIRROR_DIR}/${ARTIFACT_NAME}"
MANIFEST_PATH="${MIRROR_DIR}/latest.json"

log_info "Building yoloapi mirror artifact for version ${VERSION}"
(
    cd "${YOLOAPI_PROJECT_DIR}"
    GOOS=darwin GOARCH=arm64 CGO_ENABLED=0 go build -o "${BINARY_PATH}" ./cmd/server/
)

tar -C "${MIRROR_DIR}" -czf "${ARTIFACT_PATH}" yoloapi
rm -f "${BINARY_PATH}"

SHA256="$(shasum -a 256 "${ARTIFACT_PATH}" | awk '{print $1}')"
SIZE="$(wc -c < "${ARTIFACT_PATH}" | tr -d '[:space:]')"
DOWNLOAD_URL="${BASE_URL}/yoloapi/${ARTIFACT_NAME}"

cat > "${MANIFEST_PATH}" <<EOF
{
  "tag_name": "v${VERSION}",
  "assets": [
    {
      "name": "${ARTIFACT_NAME}",
      "browser_download_url": "${DOWNLOAD_URL}",
      "digest": "sha256:${SHA256}",
      "size": ${SIZE}
    }
  ]
}
EOF

log_success "Built yoloapi mirror artifact"
log_item "Artifact: ${ARTIFACT_PATH}"
log_item "Manifest: ${MANIFEST_PATH}"
