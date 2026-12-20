# beta server

private place for beta builds. a tiny cloudflare worker sits in front of an r2 bucket and only hands files to
people with a beta code. the beta app (`CHANNEL=beta ./build-app.sh`) reads its updates and beta wine from here,
nothing goes to github.

## once

1. make a cloudflare account, open R2 in the dashboard and turn it on (free plan, it still wants a card)
2. `brew install node` if you don't have it
3. `beta/setup.sh` - signs in (browser), makes the bucket + kv, deploys the worker, saves the url in `~/.silver-beta/url`

## codes

- `beta/codes.sh add <name>` prints a code once. send it to that tester privately
- `beta/codes.sh off <name>` / `on <name>` / `list`

only the sha256 of each code is kept (kv + `~/.silver-beta/codes.tsv`), so a lost code can't be shown again, just make a new one.

## files

- `CHANNEL=beta VERSION=0.4.4.1 ./build-app.sh && CHANNEL=beta ./make-dmg.sh` then
  `beta/upload.sh app build/BetaSilverPalaceLauncher.zip 0.4.4.1`
- `beta/upload.sh wine standard <silver-wine-....tar.xz>` (also `lite`, `arm64`)
- `beta/upload.sh show`

the beta app picks the newest app version in the manifest and the listed wine for its kind. files over 300 MiB won't go up.

## free plan limits

r2: 10 GB stored, no egress fees. workers: 100k requests a day. plenty for a handful of testers.
