#!/bin/zsh
# Publishes dist/ to the gh-pages branch as ONE fresh commit (force-push),
# so no history of older encrypted versions builds up on GitHub.
set -euo pipefail
cd "${0:A:h}/.."

zsh scripts/check.sh

remote="$(git remote get-url origin 2>/dev/null)" || { echo "No 'origin' remote set" >&2; exit 1; }

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cp -R dist/. "$tmp/"

(
  cd "$tmp"
  git init -q -b gh-pages
  # Anonymous author so the public commit shows no real name or email.
  git -c user.name="family-notes" -c user.email="45216434+laughing-and-coding@users.noreply.github.com" \
      add -A
  git -c user.name="family-notes" -c user.email="45216434+laughing-and-coding@users.noreply.github.com" \
      commit -q -m "update"
  # Last line of defence: only these files may be published.
  unexpected="$(git ls-files | grep -vxE 'index\.html|robots\.txt|\.nojekyll' || true)"
  [[ -z "$unexpected" ]] || { echo "Refusing to publish unexpected files: $unexpected" >&2; exit 1; }
  git push -q --force "$remote" gh-pages:gh-pages
)

echo "Deployed. Live in ~1 minute at: https://laughing-and-coding.github.io/family-notes/"
