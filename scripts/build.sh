#!/bin/zsh
# Encrypts src/index.html -> dist/index.html with staticrypt.
# Reads the passphrase from .env (never from the command line, so it stays out of shell history).
set -euo pipefail
cd "${0:A:h}/.."

STATICRYPT_VERSION="3.5.4"

[[ -f src/index.html ]] || { echo "Missing src/index.html" >&2; exit 1; }
[[ -f .env ]] || { echo "Missing .env - run: zsh scripts/set-passphrase.sh" >&2; exit 1; }

# Read the value without sourcing .env (the passphrase has spaces).
STATICRYPT_PASSWORD="$(sed -n 's/^STATICRYPT_PASSWORD=//p' .env)"
[[ -n "$STATICRYPT_PASSWORD" ]] || { echo ".env has no STATICRYPT_PASSWORD" >&2; exit 1; }
export STATICRYPT_PASSWORD

rm -rf dist && mkdir -p dist

# Neutral login screen: no names, places or dates.
npx --yes "staticrypt@${STATICRYPT_VERSION}" src/index.html \
  -d dist \
  --config .staticrypt.json \
  --remember 30 \
  --template-title "Family Notes" \
  --template-instructions "Enter the family passphrase." \
  --template-placeholder "Passphrase" \
  --template-button "Open" \
  --template-remember "Keep me signed in (30 days)" \
  --template-error "That passphrase didn't work. Try again." \
  --template-color-primary "#1e3a5f" \
  --template-color-secondary "#f5f1ea" \
  > /dev/null

unset STATICRYPT_PASSWORD

out=dist/index.html
[[ -s "$out" ]] || { echo "Build failed: $out missing" >&2; exit 1; }

# Post-process the login page:
#  - keep it out of search engines
#  - pre-check "Keep me signed in" so relatives only log in once
#  - 16px input text stops iPhone Safari from zooming in on tap
python3 -I - "$out" <<'PY'
import re, sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
s = s.replace("<head>", '<head>\n<meta name="robots" content="noindex, nofollow, noarchive" />\n<meta name="referrer" content="no-referrer" />', 1)
s, n = re.subn(r'(<input[^>]*id="staticrypt-remember"[^>]*?)(\s*/?>)', r'\1 checked\2', s, count=1)
if n != 1:
    sys.exit("Could not find the remember-me checkbox to pre-check")
s = s.replace("</head>", "<style>input{font-size:16px!important}</style>\n</head>", 1)
open(p, "w", encoding="utf-8").write(s)
PY

# GitHub Pages: serve files as-is, and a site-root robots hint.
touch dist/.nojekyll
printf 'User-agent: *\nDisallow: /\n' > dist/robots.txt

echo "Built $out ($(wc -c < "$out" | tr -d ' ') bytes)"
