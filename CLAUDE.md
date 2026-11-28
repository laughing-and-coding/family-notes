# family-notes

Encrypted single-page site on GitHub Pages (public repo `laughing-and-coding/family-notes`).
This file is committed and public, so keep it free of names, places, dates and trip details.

## Hard rules
- NEVER commit, stage, print, or paste `src/` contents or `.env`. Never echo the passphrase; only report its length.
- `dist/` is never committed on `main`; `make deploy` force-pushes it as one fresh commit to `gh-pages`.
- Run `make check` before any `git push`; review `git status` / `git diff --cached --name-only`.
- Public-facing text (repo name, README, commit messages, login screen) stays neutral: no surname, city, or dates.
- Commits use the anonymous author set in local git config (noreply address).
- Don't type the real passphrase into a browser; the owner logs in themselves. Verify decryption with `staticrypt --decrypt` into the scratchpad and delete the copy.

## Workflow
- Edit `src/index.html` -> `make deploy` -> live in ~1 min.
- `make preview` serves the encrypted build locally (file:// can't decrypt; needs http).
- Keep `.staticrypt.json` (salt) unchanged so saved "remember me" logins keep working.
- staticrypt is pinned to 3.5.4 in `scripts/build.sh` and the Makefile.

## Content notes
- Door/entry codes are deliberately NOT in the page; they're shared by text message.
