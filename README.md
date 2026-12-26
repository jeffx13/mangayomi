<p align="center">
 <img width=200px height=200px src="assets/app_icons/tabiyomi-blue.png"/>
</p>

<h1 align="center"> Tabiyomi </h1>

<div align="center">

 [![GitHub downloads](https://img.shields.io/github/downloads/jeffx13/tabiyomi/total?label=downloads&labelColor=27303D&color=0D1117&logo=github&logoColor=FFFFFF&style=flat)](https://github.com/jeffx13/tabiyomi/releases)
![star](https://img.shields.io/github/stars/jeffx13/tabiyomi)

Tabiyomi is an open-source Flutter app for reading manga, novels, and watching anime across multiple platforms.
</div>

It is a fork of [Mangayomi](https://github.com/mangayomi-forked/mangayomi-lastwords) by Moustapha Kodjo Amadou, and installs beside it.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="repo/images/screens-dark.webp">
  <img alt="The library, a title's page, the manga reader, the book reader, the settings for the look, and the video player" src="repo/images/screens-light.webp">
</picture>

## Features

<div align="left">

Features include:
* Reading manga, webtoons, comics and novels, watching anime and movies, and listening to audiobooks.
* Local reading of content: comics, EPUB, Kindle, FB2 and plain text books, videos and audiobooks from your own folders.
* A configurable reader with multiple viewers, reading directions and other settings, that can go panel by panel, sharpen soft pages, and look up or translate the text in the pictures.
* A book reader with themes, highlights, notes, search, read aloud and vertical writing, and with dictionaries, translation and questions to an AI for the words you select. Linux has a simpler one.
* A video player with skipped openings and endings, viewers' comments over the video from its source or from other sites, subtitles it finds online and whose words you can tap, and picture-in-picture and lock-screen controls on phones and tablets.
* Audiobooks by chapter, with the book's text following the voice.
* Tracker support for anime and manga: [MyAnimeList](https://myanimelist.net/), [AniList](https://anilist.co/), [SIMKL](https://simkl.com/), [Bangumi](https://bgm.tv/), [trakt](https://app.trakt.tv/) and [Kitsu](https://kitsu.io/) support.
* Categories to organize your library.
* Light and dark themes, in the colors you like.
* Backups, and sync between your devices without an account: from one to the other, through a server of yours, or through WebDAV.

</div>

## Download
Get the app from our [releases page](https://github.com/jeffx13/tabiyomi/releases).

| Device | File |
|---|---|
| Android, Android TV | `android-arm64-v8a.apk` for most devices, `android-armeabi-v7a.apk` for old ones, `android-x86_64.apk` for Intel |
| iPhone, iPad (iOS 16 or newer) | `ios.ipa`, through one of the sources below or a signing tool of your choice |
| Windows | `windows.exe` installs it, `windows.zip` runs from any folder |
| macOS | `macos.dmg`; allow it once under System Settings, Privacy & Security |
| Linux | `linux.AppImage`, `linux.deb`, `linux.rpm` or `linux.zip` |

## iOS Sideloading Sources
<a href="https://intradeus.github.io/http-protocol-redirector?r=altstore://source?url=https://github.com/jeffx13/tabiyomi/releases/latest/download/source.json"><img alt="AltStore Source" src="repo/images/buttons/altstore_button.png" width="150"></a>
&nbsp;
<a href="https://intradeus.github.io/http-protocol-redirector?r=feather://source/https://github.com/jeffx13/tabiyomi/releases/latest/download/source.json"><img alt="Feather Source" src="repo/images/buttons/feather_button.png" width="150"></a>
&nbsp;
<a href="https://intradeus.github.io/http-protocol-redirector?r=sidestore://source?url=https://github.com/jeffx13/tabiyomi/releases/latest/download/source.json"><img alt="Sidestore Source" src="repo/images/buttons/sidestore_button.png" width="150"></a>
&nbsp;
<a href="https://github.com/jeffx13/tabiyomi/releases/latest/download/source.json"><img alt="Direct URL Source" src="repo/images/buttons/url_button.png" width="150"></a>

## Building it yourself

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.50 and the [Rust toolchain](https://www.rust-lang.org/tools/install), and what Flutter asks for on your platform: `flutter doctor` tells you.

```bash
flutter pub get
flutter run
```

| To build for | You need | Command |
|---|---|---|
| Android | Android Studio or its command-line tools | `flutter build apk --split-per-abi` |
| iOS | a Mac with Xcode; with Xcode 26, Rust 1.99.1 (`export CARGOKIT_TOOLCHAIN=1.99.1`) | `flutter build ios --no-codesign` |
| macOS | the same | `flutter build macos` |
| Windows | Visual Studio with "Desktop development with C++", and Developer Mode | `flutter build windows` |
| Linux | the packages listed in [ci.yml](.github/workflows/ci.yml) | `flutter build linux` |

`flutter test` runs the app's tests and `node test/reader/run.mjs` those of the book reader's page, in Chrome.

Generated code is part of the repository. After changing what it is made from, make it again:

```bash
flutter gen-l10n                                               # texts in lib/l10n
dart run build_runner build                                    # database models, providers
flutter_rust_bridge_codegen generate                           # the Rust functions
```

## Something wrong?

[Tell us](https://github.com/jeffx13/tabiyomi/issues/new/choose) what happened, on which device and version. Fixes and translations are welcome as pull requests; they are read when there is time.

## License

    Copyright 2023 Moustapha Kodjo Amadou
    Copyright 2026 jeffx13

    This program is free software: you can redistribute it and/or modify
    it under the terms of the GNU Affero General Public License as published by
    the Free Software Foundation, version 3 of the License.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
    GNU Affero General Public License for more details.

The full text is in [LICENSE](LICENSE). Mangayomi, which Tabiyomi began as, is under the Apache License 2.0. [NOTICES](NOTICES) names it and the other projects whose work is in this repository, with their licenses.

## Disclaimer

Tabiyomi is not hosting any kind of content and the developer(s) of this application does not have any affiliation with the content providers that are freely available in the internet.
