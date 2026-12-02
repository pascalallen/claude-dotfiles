#!/usr/bin/env bash
set -euo pipefail

in="$1"
out="$2"
title="${3:-$(basename "$in")}"
width="${SHOT_WIDTH:-500}"

chrome="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
if [ ! -x "$chrome" ]; then
    chrome="$(command -v google-chrome || command -v chromium || true)"
fi
[ -n "$chrome" ] || { echo "shot: Chrome not found; set CHROME" >&2; exit 1; }

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

esc() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }

lines="$(awk -v c="${SHOT_COLS:-74}" '{n+=int((length($0)+c-1)/c); if(length($0)==0)n++} END{print n}' "$in")"
height=$(( lines * 14 + 60 ))

{
    printf '<!doctype html><meta charset="utf-8"><style>'
    printf 'html,body{margin:0;background:#0d1117;color:#c9d1d9;}'
    printf 'h1{font:600 12px -apple-system,Helvetica,sans-serif;margin:0;padding:8px 10px;background:#161b22;color:#8b949e;border-bottom:1px solid #30363d;}'
    printf 'pre{font:10.5px/14px Menlo,Consolas,monospace;margin:0;padding:8px 10px;white-space:pre-wrap;word-break:break-word;}'
    printf '.ok{color:#3fb950}.bad{color:#f85149}'
    printf '</style><h1>%s</h1><pre>' "$(printf '%s' "$title" | esc)"
    esc < "$in" | sed -E \
        -e 's/(Success!.*|\.\.\. pass|clean \(exit 0\)|valid\.)/<span class="ok">\1<\/span>/' \
        -e 's/(Failure!.*|\.\.\. fail|Error:.*)/<span class="bad">\1<\/span>/'
    printf '</pre>'
} > "$tmp/page.html"

"$chrome" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
    --window-size="${width},${height}" --screenshot="$out" "file://$tmp/page.html" >/dev/null 2>&1
[ -s "$out" ] || { echo "shot: no image written" >&2; exit 1; }
echo "$out"
