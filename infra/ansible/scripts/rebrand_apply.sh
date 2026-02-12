#!/bin/bash
set -euo pipefail
ROOT="${1:?workspace root required}"

apply_replacements() {
  local file="$1"
  perl -0777 -i -pe '
    s/CodMate/Counter/g;
    s/codmate/counter/g;
    s/Quotio/Yolo/g;
    s/quotio/yolo/g;
    s/CLIProxyAPI Plus/YoloAPI/g;
    s/CLIProxyAPIPlus/YoloAPI/g;
    s/cli-proxy-api-plus/yoloapi/g;
    s/CLI Proxy API Management Center/Control/g;
    s/Cli-Proxy-API-Management-Center/control/g;
    s/github\.com\/loocor\/codmate/counter.zed.md/g;
    s/github\.com\/nguyenphutrong\/quotio/yolo.zed.md/g;
  ' "$file"
}

while IFS= read -r f; do
  apply_replacements "$f"
done < <(
  rg --files "$ROOT/apps" \
    -g '!**/.git/**' \
    -g '!**/*.png' -g '!**/*.jpg' -g '!**/*.jpeg' -g '!**/*.gif' -g '!**/*.icns' -g '!**/*.ico' -g '!**/*.pdf' \
    -g '!**/*.zip' -g '!**/*.dmg' -g '!**/*.jar' -g '!**/*.xcassets/**' -g '!**/Package.resolved' -g '!**/package-lock.json'
)

# Explicit high-value path renames.
if [ -d "$ROOT/apps/yolo/Quotio.xcodeproj" ] && [ ! -d "$ROOT/apps/yolo/Yolo.xcodeproj" ]; then
  mv "$ROOT/apps/yolo/Quotio.xcodeproj" "$ROOT/apps/yolo/Yolo.xcodeproj"
fi
if [ -d "$ROOT/apps/yolo/Quotio" ] && [ ! -d "$ROOT/apps/yolo/Yolo" ]; then
  mv "$ROOT/apps/yolo/Quotio" "$ROOT/apps/yolo/Yolo"
fi
