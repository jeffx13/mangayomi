<p align="center">
 <img width=200px height=200px src="assets/app_icons/icon-red.png"/>
</p>

<h1 align="center">Mangayomi</h1>

<div align="center">

[![Latest release](https://img.shields.io/github/v/release/jeffx13/mangayomi?label=release&labelColor=27303D&color=0D1117&logo=github&logoColor=FFFFFF&style=flat)](https://github.com/jeffx13/mangayomi/releases/latest)

An open-source Flutter app for reading manga and novels and watching anime, on iOS, Android, Windows, macOS and Linux.

</div>

This is a fork of Mangayomi 0.9.97 by Moustapha Kodjo Amadou, continued from [mangayomi-lastwords](https://github.com/mangayomi-forked/mangayomi-lastwords) after the original repository went offline. Its releases are built for iOS; the other platforms build from source.

## Features

* Manga, webtoons, comics, novels, anime and movies from extensions, and your own files.
* Readers with several viewers and reading directions, and a video player.
* Trackers: [MyAnimeList](https://myanimelist.net/), [AniList](https://anilist.co/), [Kitsu](https://kitsu.io/), [SIMKL](https://simkl.com/) and [Trakt](https://trakt.tv/).
* Categories, light and dark themes, backups, and sync between your devices.

### What this fork adds

* **Danmaku**: a video site's scrolling comments over its episodes, on the video's own clock, with filters for spam, size, speed, area and density. Downloads keep them.
* **Openings and endings**: skipped by themselves or with a button, at the times [AniSkip](https://aniskip.com/) has, or at ones set for the show where it has none.
* **Book reader**: EPUB, Kindle (MOBI, AZW3) and FB2 books and web novels in a reader built on [foliate-js](https://github.com/readest/foliate-js): themes, fonts, page curl, highlights, notes, bookmarks and whole-book search.
* **Look up and translate**: select a word for a dictionary entry (Youdao, Bing, Cambridge, Longman, Google, Vocabulary.com, the offline ECDICT, and Apple's dictionaries on iOS) or a translation (Google, Apple, DeepL, Microsoft or an AI model). Saved words collect in Vocabulary and go on to Anki.
* **Your own books**: local folders, iCloud Drive included, become titles, and on iOS a book opened in Mangayomi from Files joins the library.
* **Sync**: pair with a host on your network or use a sync server, and your progress, highlights, bookmarks and saved words follow you.
* **On the iPhone**: picture-in-picture, lock-screen controls, background audio and rotation that follows the lock in the player; read-aloud that reads on with the phone locked. Hold the app's icon for Continue, which opens the last title; the link `mangayomi://continue` does the same for the Action button or a shortcut.
* Many fixes across the readers, player, library, downloads, trackers and extensions. Each [release](https://github.com/jeffx13/mangayomi/releases)'s notes list them.

## Installing on iOS

Each release carries an unsigned IPA (`Mangayomi-v<version>-ios.ipa`): sign it with a signing service or Xcode. It keeps the official bundle id, so it installs over the official app, and signed with the same certificate as the copy it replaces it keeps that copy's library.

A service that signs under an App ID of its own (Signulous does) leaves iOS refusing the app any folder or file opened in place: folders can't be picked and Open in fails, so books go in Mangayomi's own folder in Files, which it reads by itself, or come in through Import. Mihon (Java) extensions are not available on iOS.

## For extension authors

A JavaScript source can offer two things beyond Mangayomi's usual API.

* **Danmaku**: `async getDanmaku(url)` gets the episode's url and returns `[{time, text, mode, color, weight, colorful}]`: `time` in seconds; `mode` 1 to 3 scroll, 4 bottom, 5 top; `color` as 0xRRGGBB; `weight` 1 to 11, higher being less likely spam (0 or left out when the site rates none, which Hide spam never hides). Throw on a failure rather than return `[]`, so the app can say so. A source without it shows none.
* **Episode numbers and extras**: an episode may carry `number` and `extra: true` beside its `name` and `url`. `number` replaces the number read from the name for order, Next and the missing-episode label, so a date in a title is not taken for one; a variety list is numbered by place, and the app matches episodes across refreshes by url, never by that number. Rows with one number and different names are different chapters (a novel's "Chapter 1" and "Side Story 1"), read in the order the list gives them. An extra (加更, 纯享, 花絮…) plays in order and counts like an episode, but tracker progress leaves it out. A refresh also takes each episode's new `dateUpload`.

## Building

You need Flutter 3.50.1 and a Rust toolchain: cargokit builds the Rust crate in `rust/` (bound through flutter_rust_bridge) as part of `flutter build` on every platform. iOS builds pin Rust 1.99.1, as 1.100 crashes Xcode 26.6's linker.

```bash
flutter pub get
flutter run
```

Code generation is needed only after changing what it reads: `dart run build_runner build --delete-conflicting-outputs` for Isar models and Riverpod providers, `flutter gen-l10n` for the strings in `lib/l10n`, and `flutter_rust_bridge_codegen generate` for the Rust API. The torrent server in `go/` ships as prebuilt libraries, which the Go libraries workflow rebuilds.

`flutter test` runs the tests, and `node test/reader/run.mjs` the book reader page's (in headless Chrome, with no npm install). CI runs both, with analysis and debug builds, on every push to main.

## License

    Copyright 2023 Moustapha Kodjo Amadou

    Licensed under the Apache License, Version 2.0 (the "License");
    you may not use this file except in compliance with the License.
    You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

    Unless required by applicable law or agreed to in writing, software
    distributed under the License is distributed on an "AS IS" BASIS,
    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
    See the License for the specific language governing permissions and
    limitations under the License.
    

## Disclaimer

Mangayomi is not hosting any kind of content and the developer(s) of this application does not have any affiliation with the content providers that are freely available in the internet.