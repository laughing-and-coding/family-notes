#!/bin/zsh
# Safety checks run before every deploy. Exits non-zero (and blocks the deploy) on any problem.
set -euo pipefail
cd "${0:A:h}/.."

fail() { echo "CHECK FAILED: $*" >&2; exit 1; }

# 1. Secrets must never be tracked or staged on main.
if git rev-parse --git-dir >/dev/null 2>&1; then
  tracked="$( { git ls-files; git diff --cached --name-only; } | grep -E '^(src/|dist/|\.env)' || true)"
  [[ -z "$tracked" ]] || fail "sensitive paths are tracked/staged in git:\n$tracked"
  git check-ignore -q src/index.html || fail "src/ is not git-ignored"
  git check-ignore -q .env || fail ".env is not git-ignored"
fi

# 2. The built page must be the encrypted login page, not the plain itinerary.
[[ -s dist/index.html ]] || fail "dist/index.html missing - run make build"
grep -q 'staticrypt' dist/index.html || fail "dist/index.html does not look encrypted"
[[ dist/index.html -nt src/index.html ]] || fail "dist is older than src - run make build"

# 3. No itinerary text may appear in the published files.
python3 -I - <<'PY' || exit 1
import re, html, sys, pathlib
src = open('src/index.html', encoding='utf-8').read()
pub = "".join(p.read_text(encoding='utf-8', errors='ignore') for p in pathlib.Path('dist').rglob('*') if p.is_file())
# Strip the long encrypted blob so short numbers can't match random hex by chance.
pub_text = re.sub(r'[0-9a-fA-F]{64,}', ' ', pub)
vals = re.findall(r'data-copy="([^"]+)"', src)
vals += [html.unescape(q).replace('+', ' ') for q in re.findall(r'maps\.apple\.com/\?q=([^"&]+)', src)]
text = html.unescape(re.sub(r'<[^>]+>', ' ', re.sub(r'<script.*?</script>|<style.*?</style>', ' ', src, flags=re.S)))
vals += [c for c in re.findall(r'\b[A-Z0-9]{5,}\b', text) if re.search(r'\d', c)]
title = re.search(r'<title>(.*?)</title>', src, re.S)
if title: vals.append(html.unescape(title.group(1).strip()))
leaks = sorted({v for v in vals if len(v) >= 4 and v in pub_text})
if leaks:
    print(f"CHECK FAILED: {len(leaks)} itinerary value(s) appear unencrypted in dist/ (lengths: {[len(v) for v in leaks]})", file=sys.stderr)
    sys.exit(1)
print(f"Leak scan OK ({len(vals)} sensitive values checked)")
PY

echo "All checks passed."
