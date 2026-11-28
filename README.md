# family-notes

A small password-protected page, encrypted client-side with [StatiCrypt](https://github.com/robinmoisson/staticrypt).
Only the encrypted output is published (on the `gh-pages` branch). The source is never committed.

## Commands

```
make deploy       # encrypt, run safety checks, publish (the one command)
make preview      # serve the encrypted page locally at http://127.0.0.1:8765
make check        # safety checks only
make passphrase   # set/change the passphrase (stored in git-ignored .env)
make share-link   # one-tap login link (private: share only with family)
make save         # commit tooling changes on main
```

## Layout

- `src/index.html`: plaintext source (git-ignored, local only)
- `dist/`: encrypted build output (git-ignored, force-pushed as a single commit to `gh-pages`)
- `.staticrypt.json`: encryption salt (not secret; kept so "remember me" logins survive rebuilds)
- `.env`: passphrase (git-ignored)
