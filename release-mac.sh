#!/bin/bash
# Publishes a launcher release from this Mac. Releases are built on the maintainer's MacBook, not in GitHub Actions.
#   ./release-mac.sh v1.2.3          normal release (latest; the normal app updates to it)
#   ./release-mac.sh beta-1.2.3.4    beta app release (CHANNEL=beta): a GitHub prerelease, never "latest", so the normal app
#                                    and the Discord post skip it; only the beta app (beta-* tags) updates to it
# Checks that the tree is clean and pushed, builds the app with that version, checks it, packages
# build/SilverPalaceLauncher.dmg (install) and build/SilverPalaceLauncher.zip (in-app updater), then creates the tag at
# HEAD and the GitHub release with both files. Release notes: docs/releases/<tag>.md, then docs/releases/footer.md.
# Needs: Xcode command line tools, mingw-w64 (brew install mingw-w64) for spwin.exe, gh (brew install gh; gh auth login).
set -euo pipefail
cd "$(dirname "$0")"
TAG="${1:-}"
fail() { echo "release-mac: $*" >&2; exit 1; }
if [[ "$TAG" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  export CHANNEL=stable; NAME="Silver Palace Launcher"; VER="${TAG#v}"; PRE=()
elif [[ "$TAG" =~ ^beta-[0-9]+\.[0-9]+\.[0-9]+(\.[0-9]+)?$ ]]; then
  export CHANNEL=beta; NAME="Beta Silver Palace Launcher"; VER="${TAG#beta-}"; PRE=(--prerelease --latest=false)
else fail "usage: ./release-mac.sh vX.Y.Z | beta-X.Y.Z.N"; fi
FILE="${NAME// /}"
command -v gh >/dev/null || fail "gh is missing: brew install gh, then gh auth login"
gh auth status >/dev/null 2>&1 || fail "gh is not signed in: gh auth login"
command -v x86_64-w64-mingw32-gcc >/dev/null || fail "mingw-w64 is missing (needed for spwin.exe): brew install mingw-w64"
[ -f "docs/releases/$TAG.md" ] || fail "docs/releases/$TAG.md (the release notes, in English) is missing"
if grep -q '^RUNTIME_SHA256="TODO' silverctl.sh; then fail "RUNTIME_SHA256 in silverctl.sh is still a placeholder"; fi
[ -z "$(git status --porcelain)" ] || fail "the working tree has uncommitted changes"
branch="$(git rev-parse --abbrev-ref HEAD)"
git fetch -q origin "$branch"
[ "$(git rev-parse HEAD)" = "$(git rev-parse FETCH_HEAD)" ] || fail "HEAD differs from origin/$branch: push or pull first"
[ -z "$(git ls-remote --tags origin "refs/tags/$TAG")" ] || fail "tag $TAG already exists on GitHub"
if gh release view "$TAG" >/dev/null 2>&1; then fail "release $TAG already exists on GitHub"; fi

echo "==> Building $TAG from $(git rev-parse --short HEAD) ($branch)"
bash -n silverctl.sh
python3 app/Localization/check-strings.py
VERSION="$VER" ./build-app.sh
[ -f "build/$NAME.app/Contents/Resources/Assets.car" ] || { echo "Assets.car is missing: the app icon did not compile. Not releasing." >&2; exit 1; }
APP="build/$NAME.app"
codesign --verify --deep --strict "$APP"
[ -f "$APP/Contents/Resources/spwin.exe" ] || fail "spwin.exe is missing from the app"
[ -f "$APP/Contents/Resources/Assets.car" ] || fail "Assets.car (macOS 26+ app icon) is missing: see the actool lines above"
[ "$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$APP/Contents/Info.plist")" = "$VER" ] || fail "wrong app version"
./make-dmg.sh
check="$(mktemp -d)"; trap 'rm -rf "$check"' EXIT
ditto -x -k "build/$FILE.zip" "$check"
codesign --verify --deep --strict "$check/$NAME.app"

notes="$check/notes.md"
{ cat "docs/releases/$TAG.md"; printf '\n---\n\n'; cat docs/releases/footer.md; } > "$notes"
echo "==> Publishing $TAG"
gh release create "$TAG" "build/$FILE.dmg" "build/$FILE.zip" ${PRE[@]+"${PRE[@]}"} \
  --target "$(git rev-parse HEAD)" --title "$NAME $TAG" --notes-file "$notes" --generate-notes
git fetch -q origin "refs/tags/$TAG:refs/tags/$TAG"
shasum -a 256 "build/$FILE.dmg" "build/$FILE.zip"
echo "Published: $(gh release view "$TAG" --json url --jq .url)"
