#!/bin/bash
set -euo pipefail
ROOT="${1:?workspace root required}"
OUT="${2:?report dir required}"
mkdir -p "$OUT"

rg -n --hidden --glob '!**/.git/**' \
  -e 'CodMate|codmate|Quotio|quotio|CLIProxyAPI Plus|CLIProxyAPIPlus|CLI Proxy API Management Center|Cli-Proxy-API-Management-Center|router-for-me|nguyenphutrong|loocor|discord.gg' \
  "$ROOT/apps" > "$OUT/legacy-branding-points.txt" || true

rg -n --hidden --glob '!**/.git/**' -e 'https?://' "$ROOT/apps" > "$OUT/external-links-all.txt" || true

awk -F: '{print $1}' "$OUT/legacy-branding-points.txt" | sort | uniq -c | sort -nr > "$OUT/legacy-branding-by-file.txt" || true
awk -F: '{print $1}' "$OUT/external-links-all.txt" | sort | uniq -c | sort -nr > "$OUT/external-links-by-file.txt" || true
