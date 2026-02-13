#!/bin/bash
set -euo pipefail

# =============================================================================
# Upload release artifacts to Cloudflare R2
# - Uploads appcast.xml, ZIP, and optional DMG from build/release
# - Intended for CI and local release automation
# =============================================================================

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "${SCRIPT_DIR}/config.sh"

check_command aws

if [ -z "${R2_ENDPOINT}" ] || [ -z "${R2_BUCKET}" ]; then
    log_error "R2_ENDPOINT and R2_BUCKET must be set"
    exit 1
fi

if [ -z "${AWS_ACCESS_KEY_ID:-}" ] || [ -z "${AWS_SECRET_ACCESS_KEY:-}" ]; then
    log_error "AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY must be set for R2 upload"
    exit 1
fi

if [ ! -f "${APPCAST_PATH}" ]; then
    log_error "Appcast not found: ${APPCAST_PATH}"
    log_item "Run ./scripts/generate-appcast-ci.sh first"
    exit 1
fi

ZIP_FILE=$(find "${RELEASE_DIR}" -name "*.zip" -type f | head -1)
if [ -z "${ZIP_FILE}" ]; then
    log_error "No ZIP file found in ${RELEASE_DIR}"
    exit 1
fi

DMG_FILE=$(find "${RELEASE_DIR}" -name "*.dmg" -type f | head -1 || true)
R2_PREFIX_CLEAN="${R2_PREFIX#/}"
if [ -n "${R2_PREFIX_CLEAN}" ] && [[ "${R2_PREFIX_CLEAN}" != */ ]]; then
    R2_PREFIX_CLEAN="${R2_PREFIX_CLEAN}/"
fi

log_info "Uploading release artifacts to R2 bucket ${R2_BUCKET}"
log_item "Endpoint: ${R2_ENDPOINT}"
log_item "Prefix: ${R2_PREFIX_CLEAN}"

aws --endpoint-url "${R2_ENDPOINT}" s3 cp "${APPCAST_PATH}" "s3://${R2_BUCKET}/${R2_PREFIX_CLEAN}appcast.xml" \
    --content-type "application/xml" \
    --cache-control "no-store, no-cache, must-revalidate"

ZIP_NAME=$(basename "${ZIP_FILE}")
aws --endpoint-url "${R2_ENDPOINT}" s3 cp "${ZIP_FILE}" "s3://${R2_BUCKET}/${R2_PREFIX_CLEAN}${ZIP_NAME}" \
    --content-type "application/octet-stream" \
    --cache-control "public, max-age=3600"

if [ -n "${DMG_FILE}" ]; then
    DMG_NAME=$(basename "${DMG_FILE}")
    aws --endpoint-url "${R2_ENDPOINT}" s3 cp "${DMG_FILE}" "s3://${R2_BUCKET}/${R2_PREFIX_CLEAN}${DMG_NAME}" \
        --content-type "application/x-apple-diskimage" \
        --cache-control "public, max-age=3600"
fi

MIRROR_MANIFEST="${RELEASE_DIR}/yoloapi/latest.json"
MIRROR_TAR="${RELEASE_DIR}/yoloapi/yoloapi_darwin_arm64.tar.gz"
if [ -f "${MIRROR_MANIFEST}" ] && [ -f "${MIRROR_TAR}" ]; then
    aws --endpoint-url "${R2_ENDPOINT}" s3 cp "${MIRROR_MANIFEST}" "s3://${R2_BUCKET}/${R2_PREFIX_CLEAN}yoloapi/latest.json" \
        --content-type "application/json" \
        --cache-control "no-store, no-cache, must-revalidate"
    aws --endpoint-url "${R2_ENDPOINT}" s3 cp "${MIRROR_TAR}" "s3://${R2_BUCKET}/${R2_PREFIX_CLEAN}yoloapi/yoloapi_darwin_arm64.tar.gz" \
        --content-type "application/gzip" \
        --cache-control "public, max-age=3600"
    log_item "Uploaded yoloapi mirror manifest and artifact"
fi

log_success "R2 upload complete"
log_item "Feed URL: ${RELEASE_BASE_URL%/}/appcast.xml"
log_item "ZIP URL: ${RELEASE_BASE_URL%/}/${ZIP_NAME}"
if [ -n "${DMG_FILE}" ]; then
    log_item "DMG URL: ${RELEASE_BASE_URL%/}/${DMG_NAME}"
fi
if [ -f "${MIRROR_MANIFEST}" ]; then
    log_item "YoloAPI mirror URL: ${RELEASE_BASE_URL%/}/yoloapi/latest.json"
fi
