# Launcher-BestGSI

An Android home screen with the look of [Omarchy](https://omarchy.org): a
phone-first launcher built around themes, wallpapers, Android apps and OWL
widgets you can shape to fit your phone.

[Download Launcher-BestGSI from GitHub Releases](https://github.com/amintum/Launcher-BestGSI/releases/latest)

Launcher-BestGSI is an **Android-only** fork of
[Omalauncher](https://github.com/SimonSchubert/omalauncher) by Simon Schubert.
The Linux environment, coding agents, terminal, voice input and prompt bar from
Omalauncher are not part of this fork.

Needs an arm64 phone with Android 10 or newer.

## Features

- **Themes and wallpapers**: all 23 Omarchy themes with their wallpapers, the
  community themes from [omarchy.org/themes](https://omarchy.org/themes/), and
  Tokyo Night with its cosmic wallpaper bundled for offline first run. The
  applied wallpaper is set on your phone's home and lock screen too.
- **OWL widgets**: a small declarative widget language. Stock home comes with a
  sky time widget and the now-playing-plus widget below it, and the full widget
  language is documented in
  [app/src/main/assets/widgets/README.md](app/src/main/assets/widgets/README.md).
- **Glow Store**: the widget store, opening on widgets and showing only entries
  that work on Android, with an Android-only catalog.
- **Android apps**: the app drawer is a widget too (`drawer.owl`) with search;
  pin apps and shortcuts to home pages, sort them into folders, and long-press
  any tile to edit or remove it.
- **Files and Editor**: open, copy, move, rename and delete files from the phone
  folders you allow, without asking for storage permission.
- **Gestures and keyboard**: swipe up for the app drawer, swipe down for the
  panel, and use Super+D, Super+Down and Super+1..9 on a keyboard or gamepad.
- No account, no ads, no tracking.

## Using it

Home is a grid of pages of widgets and apps. Long-press a tile to select it, or
long-press an empty spot on home for the home menu. Swipe up for the app drawer
or swipe down for the panel; arrows, Tab, Enter/Esc and D-pad move around and
open things, and Menu or holding Enter long-presses a tile.

The app drawer is the bundled `drawer.owl` widget: tap the magnifying glass to
search apps, and tap an app to open it. Its files live with the other widgets,
and the widget store can add more widgets, faces, apps, panels and animated
wallpapers.

### Phone files

The launcher asks for no storage permission. Add folders at the top of
**Settings › Permissions** with Android's folder picker; Files shows them under
"phone folders", where you can open, copy, move, rename and delete files. The
Editor opens text files from them. Android keeps that access until you remove
the folder there, and other apps only see files Android lets them see.

## Building

GitHub Actions builds and signs the foss release APK on every push to `main`
and on manual runs: the APK and `SHA256SUMS` are uploaded as run artifacts, and
a `v*` tag also publishes a GitHub release. Download the latest from
[Releases](https://github.com/amintum/Launcher-BestGSI/releases/latest).

To build the release APK locally:

```sh
./scripts/build-release.sh
```

The script installs/uses the pinned NDK and cmake, fetches any missing native
dependencies, signs with the release key when `keystore.properties` is present
(otherwise with the debug key), and prints the APK path
(`app/build/outputs/apk/foss/release/app-foss-release.apk`), its size and its
SHA-256.

For a debug build on a connected phone:

```sh
./scripts/fetch-proot.sh
./scripts/fetch-ghostty-vt.sh
JAVA_HOME=<JDK 17> ./scripts/fetch-sherpa.sh
./gradlew :app:installFossDebug
```

Tests: `./gradlew :owl:test :app:testFossDebugUnitTest`. `./gradlew :owl:owlJar`
builds `owl/build/cli/owl.jar`, the checker the widget store's CI runs.

- [app/src/main/assets/widgets/README.md](app/src/main/assets/widgets/README.md):
  the OWL widget language
- [AGENTS.md](AGENTS.md): working on the code, as a person or a coding agent:
  build and test, the rules for changes, commit style
- [THIRD_PARTY.md](THIRD_PARTY.md): third-party material and its licenses

## Layout

- `app/`: the Android app (Kotlin, Jetpack Compose, and the native bridge in `src/main/cpp`)
- `owl/`: the widget language and the `owl` command line, plain Kotlin
- `art/`: SVG masters for the app and store icons
- `scripts/`: fetching native dependencies, theme colors, rendering icons and
  screenshots, and `build-release.sh`
- `fastlane/`: store listing and assets

## License

MIT, see [LICENSE](LICENSE), for Omalauncher's own code and artwork. The coding
agents' logos, the symbol font and Omarchy's theme colors are not covered;
[THIRD_PARTY.md](THIRD_PARTY.md) lists them with their sources and licenses.
The app also ships proot (GPL-2.0, built from Termux's source with
`patches/proot`), talloc and libandroid-shmem (LGPL-3.0 and BSD-3-Clause, built
from source the way Termux builds them) and libghostty-vt (MIT) with what it
builds in, listed in the app under settings › licenses.

## Credits

Launcher-BestGSI is maintained by [Amintum](https://github.com/amintum). It is a
fork of [Omalauncher](https://github.com/SimonSchubert/omalauncher) by
[Simon Schubert](https://github.com/SimonSchubert), which it is built on and
owes its launcher, themes and widget system to. Omalauncher is MIT licensed;
the MIT license in [LICENSE](LICENSE) keeps that credit.

It also uses these projects and works:

- [Omarchy](https://github.com/omacom/omarchy) by David Heinemeier Hansson: the themes and their wallpapers, and the look of the launcher (MIT)
- [omarchy-widgets](https://github.com/SimonSchubert/omarchy-widgets) by Simon Schubert: the [digital eye](https://github.com/SimonSchubert/omarchy-widgets/tree/main/faces/daniil43ru/digital-eye) wallpaper by daniil43ru (MIT)
- [Mesa](https://mesa3d.org) and [wayland-protocols](https://gitlab.freedesktop.org/wayland/wayland-protocols): graphics libraries included in the build (MIT)
- [PRoot](https://proot-me.github.io) (Termux's fork, GPL-2.0), [talloc](https://talloc.samba.org) (LGPL-3.0) and [libandroid-shmem](https://github.com/termux/libandroid-shmem) (BSD-3-Clause): native components included in the build
- [libghostty-vt](https://ghostty.org) by Mitchell Hashimoto and Ghostty contributors, with [simdutf](https://simdutf.github.io/simdutf/), [Highway](https://github.com/google/highway), [Wuffs](https://github.com/google/wuffs), [uucode](https://github.com/jacobsandlund/uucode) and Unicode data: terminal engine included in the build
- [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) and onnxruntime: speech library included in the build
- [Nerd Fonts](https://www.nerdfonts.com), [Weather Icons](https://erikflowers.github.io/weather-icons/), [Material Design Icons](https://pictogrammers.com/library/mdi/), Noto Sans Symbols and [JetBrains Mono](https://www.jetbrains.com/lp/mono/): fonts and symbols
- [Compose Multiplatform](https://github.com/JetBrains/compose-multiplatform), [Android Jetpack / AndroidX](https://developer.android.com/jetpack), [ZXing](https://github.com/zxing/zxing), [Apache Commons Compress](https://commons.apache.org/proper/commons-compress/), [AndroidSVG](https://bigdansingularity.github.io/android-svg/) and [org.json](https://github.com/stleary/JSON-java): the app's libraries
- Coding agent logos drawn from [simple-icons](https://github.com/simple-icons/simple-icons) (CC0-1.0) and [@lobehub/icons](https://github.com/lobehub/icons) (MIT); the marks belong to their owners

The full notices and sources are in [THIRD_PARTY.md](THIRD_PARTY.md) and in the
app under settings › licenses.

Launcher-BestGSI is an independent project and is not affiliated with or
endorsed by Omarchy or Arch Linux.
