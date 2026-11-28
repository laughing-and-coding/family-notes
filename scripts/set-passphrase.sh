#!/bin/zsh
# Saves the family passphrase to .env (git-ignored, owner-read-only).
# Must be run in an interactive terminal; input is hidden and never echoed.
set -e
cd "${0:A:h}/.."
if [[ ! -t 0 ]]; then
  echo "Run this in a real terminal (Terminal app or the app's terminal tab)." >&2
  exit 1
fi
read -s "P1?Family passphrase: "; echo
read -s "P2?Type it again:     "; echo
if [[ "$P1" != "$P2" ]]; then unset P1 P2; echo "Didn't match. Nothing saved." >&2; exit 1; fi
if [[ ${#P1} -lt 20 ]]; then unset P1 P2; echo "Too short (under 20 characters). Nothing saved." >&2; exit 1; fi
umask 077
printf 'STATICRYPT_PASSWORD=%s\n' "$P1" > .env
unset P1 P2
echo "saved"
