#!/bin/bash
# Takes a .jsx path, generates a runnable HTML (embedded React/Babel engine)
# and opens it in the default browser.
set -e
JSX="$1"
[ -z "$JSX" ] && exit 0
[ -f "$JSX" ] || exit 0

DIR="$(cd "$(dirname "$0")" && pwd)"
TEMPLATE="$DIR/runner-template.html"
CACHE="$HOME/Library/Caches/JSXOpener"
mkdir -p "$CACHE"

BASE="$(basename "$JSX")"
STAMP="$(/bin/date +%s)"
OUT="$CACHE/${BASE%.*}-$STAMP.html"

/usr/bin/python3 - "$JSX" "$TEMPLATE" "$OUT" <<'PY'
import sys, base64, os
jsx, tmpl, out = sys.argv[1], sys.argv[2], sys.argv[3]
data = open(jsx, 'rb').read()
name = os.path.basename(jsx)
html = open(tmpl, encoding='utf-8').read()
html = html.replace('__JSX_CODE_B64__', base64.b64encode(data).decode())
html = html.replace('__JSX_NAME_B64__', base64.b64encode(name.encode()).decode())
open(out, 'w', encoding='utf-8').write(html)
PY

/usr/bin/open "$OUT"
