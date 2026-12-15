# Contributing to Silver Palace Launcher

Thanks for helping. This is an unofficial, experimental launcher that runs the PC version of Silver Palace on Apple
Silicon Macs with Wine. It is not affiliated with Happy Elements, Elementa Games, Epic Games, Apple or CodeWeavers.

Questions are welcome on the [Discord community](https://discord.gg/y9mxJv2ctT). You may write issues in any language;
pull requests, commit messages and code comments in English are easiest for everyone to review.

## Ways to help

### Report a problem

The easiest way is the launcher's own **Report a Problem** (menu bar icon or the freeze notice). It builds a report with
your Mac's details and recent logs, hides email addresses, your user name, your home folder path and launch tokens, and
opens a prefilled [problem report](https://github.com/SELCORE/silver-palace-launcher/issues/new?template=bug_report.yml).
If the report is too long for the link, the launcher opens Finder on the report file: please drag that file into the
last box of the form, because most of the useful details are in it.

Before you report:

- Read the FAQ in your language: [English](docs/FAQ.en.md) · [한국어](docs/FAQ.ko.md) · [日本語](docs/FAQ.ja.md) ·
  [简体中文](docs/FAQ.zh-Hans.md) · [繁體中文](docs/FAQ.zh-Hant.md) · [ไทย](docs/FAQ.th.md) · [Français](docs/FAQ.fr.md) ·
  [Deutsch](docs/FAQ.de.md) · [Español](docs/FAQ.es.md) · [Русский](docs/FAQ.ru.md) ·
  [Português (Brasil)](docs/FAQ.pt-BR.md) · [Bahasa Indonesia](docs/FAQ.id.md).
- Search the [open and closed issues](https://github.com/SELCORE/silver-palace-launcher/issues?q=is%3Aissue) and the
  pinned [list of known graphics problems](https://github.com/SELCORE/silver-palace-launcher/issues/10).
- Check your macOS version against the [requirements](README.md#requirements). Several "no game window" reports turned
  out to be fixed by updating macOS.

Never post your account password, login codes, or a full unedited log that shows them.

### Tell us how it runs on your Mac

Only a few Macs have been tested, so the [expected specs](README.md#expected-mac-specs-estimates) are estimates. A
short issue with your chip, memory, macOS version, launcher version, Silver Wine type (Standard or Low-spec), graphics
engine (D3DMetal or DXMT), in-game settings and the frame rate you see helps other players more than you might think,
including "it did not work".

### Translate

The launcher speaks the game's 12 languages: Korean, English, Japanese, Simplified and Traditional Chinese, Thai,
French, German, Spanish, Brazilian Portuguese, Russian and Indonesian. Fixes to awkward or wrong wording are very
welcome.

- **App text**: `app/Localization/<language>.lproj/Localizable.strings`. The keys are the Korean source strings; change
  only the text on the right. Keep every placeholder (`%@`, `%1$@`, `%lld`, ...) and its order meaning the same.
- **User guide and FAQ**: `docs/README.<language>.md` and `docs/FAQ.<language>.md`. The English pages
  ([README.md](README.md), [docs/FAQ.en.md](docs/FAQ.en.md)) are the reference; keep links and commands unchanged.
- Run the check before you open a pull request (it also runs in CI):

  ```
  python3 app/Localization/check-strings.py
  plutil -lint app/Localization/*.lproj/*.strings
  ```

### Change the code

Small, focused pull requests are the easiest to review and test. For anything bigger than a bug fix (a new setting, a
new screen, a change to how the game is started), please open an issue or ask on Discord first, so we can agree on the
approach before you spend time on it.

## Building

You need an Apple Silicon Mac with:

- macOS 14 Sonoma or later and the Xcode Command Line Tools (`xcode-select --install`) for `swiftc`.
- Xcode 26 or later if you want the macOS 26 app icon (`actool`); without it the build still works and warns.
- [mingw-w64](https://www.mingw-w64.org) for the two small Windows helpers that run inside Wine: `brew install mingw-w64`.
- Rosetta 2, to run Wine and the game: `softwareupdate --install-rosetta --agree-to-license`.

```
./build-app.sh                 # build/Silver Palace Launcher.app
./make-dmg.sh                  # build/SilverPalaceLauncher.dmg and .zip (optional)
```

The app keeps its data (Wine, the Windows environment, the game) in `~/Library/Application Support/Silver Palace Launcher`
(or wherever you moved it), so a development build shares it with an installed copy. Quit the installed launcher before you run your build.

## Where things are

| Path | What it is |
|---|---|
| `app/Launcher.swift`, `app/Features.swift`, `app/Setup.swift`, `app/Language.swift` | The SwiftUI app: main window, settings, report window, first-run setup, language picker |
| `silverctl.sh` | Does the actual work (Wine, setup, download, play, diagnostics). The app runs it and reads its `key=value` lines. Most features can be tried from Terminal: see [Command line](README.md#command-line) |
| `app/spwin.c`, `app/spgfx.c` | Windows helpers built with mingw-w64 and run inside Wine (hide the official launcher window; graphics check-up) |
| `app/Localization/` | Translations and `check-strings.py` |
| `runtime/` | How the Silver Wine runtime is built (`build-wine.sh`) and released, plus small test programs in `runtime/test/` |
| `docs/` | Translated user guides, FAQ pages and release notes (`docs/releases/<tag>.md`) |
| `.github/workflows/` | CI (`build.yml`), the Wine build and the release workflows |

## Rules for code changes

- **Every visible string in all 12 languages.** UI text is written in Korean in the Swift code and in `silverctl.sh`
  messages, and that Korean text is the key in every `Localizable.strings`. A new or changed string needs an entry in
  all 12 files, and `check-strings.py` fails on missing, mismatched or unused entries. If you don't write Korean or
  can't do every language, say so in the pull request and we'll help finish it.
- **Keep the scripts valid**: `bash -n silverctl.sh && bash -n make-dmg.sh && bash -n release-mac.sh`.
- **CI must pass.** The `build` workflow lints the scripts and translations, builds the app on macOS and packages the
  DMG and zip for every pull request.
- **Say how you tested it**: which Mac and macOS version, and whether you got as far as the game's title screen or into
  the game. If you could not test something, say that too.
- **One topic per pull request.** Don't mix a fix with unrelated formatting or refactoring.
- **Update the docs** when you change what the user sees or a `silverctl.sh` command or setting: at least
  [README.md](README.md); the translated guides can follow.

### Things this project will not do

These keep players' accounts and the project itself safe. Pull requests that cross them will be closed:

- No reading, forging, replaying or passing on the official launcher's one-time launch value (`-Key`, its shared memory
  or pipe). The game is always started by the official launcher's own Start button.
- No changes to the game's files, and no bypassing, disabling or hiding from the anti-cheat (ACE). Editing the user
  config files the game itself reads (such as `Engine.ini` and `GameUserSettings.ini` in the game's `Saved` folder) is
  fine.
- No extracting keys from or decrypting the official download manifest, and no downloading the game other than through
  the official launcher.
- No bundling of things we may not redistribute: Apple's GPTK / D3DMetal, the official launcher, game art, logos,
  music or video. The launcher may download official art for display on the user's Mac only.
- No telemetry and no sending of user data anywhere without the user pressing a button that says so.

## The Silver Wine runtime

Silver Wine is built from CrossOver's Wine sources, DXMT and patches downloaded at pinned commits by
`runtime/build-wine.sh` (its header lists each one). No patch files are stored in this repository. To try a Wine you
built yourself: `./silverctl.sh install-runtime --from <archive.tar.xz>`; `./silverctl.sh install-runtime` goes back to
the released Silver Wine. Runtime changes are tested on a real Mac with the game and published as `wine-spN` releases,
so open an issue first if you want to change it.

## Security

If you find a problem that could expose players' data or accounts, please don't open a public issue. Use
[Report a vulnerability](https://github.com/SELCORE/silver-palace-launcher/security/advisories/new) on GitHub instead.

## License

By contributing, you agree that your contribution to the launcher is released under the [MIT License](LICENSE).
Changes to the Silver Wine build fall under the licenses of the parts it is built from (Wine: LGPL 2.1+, DXMT: MIT,
Endfield_FineWine patches: GPL 3.0); see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
