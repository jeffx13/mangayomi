<p align="center">
 <img width=200px height=200px src="assets/app_icons/icon-red.png"/>
</p>

<h1 align="center"> Mangayomi </h1>

<div align="center">

 [![GitHub downloads](https://img.shields.io/github/downloads/kodjodevf/mangayomi/total?label=downloads&labelColor=27303D&color=0D1117&logo=github&logoColor=FFFFFF&style=flat)](https://github.com/kodjodevf/mangayomi/releases)
![star](https://img.shields.io/github/stars/kodjodevf/mangayomi)
 [![Discord server](https://img.shields.io/discord/1157628512077893666.svg?label=&labelColor=6A7EC2&color=7389D8&logo=discord&logoColor=FFFFFF)](https://discord.com/invite/EjfBuYahsP) 


Mangayomi is an open-source Flutter app for reading manga, novels, and watching animes across multiple platforms.
</div>

> [!WARNING]
> **Official Warning**: Mangayomi does not have an official website. This GitHub repository ([kodjodevf/mangayomi](https://github.com/kodjodevf/mangayomi)) and our official [Discord server](https://discord.com/invite/EjfBuYahsP) are the **only official sources** for Mangayomi. Always download official releases from our GitHub repository.

## Features

<div align="left">

Features include:
* Reading manga, webtoons, comics, novels, animes, movies, and more.
* Local reading of content.
* A configurable reader with multiple viewers, reading directions and other settings.
* Tracker support for anime and manga: [MyAnimeList](https://myanimelist.net/), [AniList](https://anilist.co/), [SIMKL](https://simkl.com/), [trakt](https://app.trakt.tv/) and [Kitsu](https://kitsu.io/) support.
* Categories to organize your library.
* Light and dark themes.
* Create backups locally to read offline or to your desired cloud service.

</div>

## This fork

Mangayomi v0.9.97 (from [mangayomi-lastwords](https://github.com/mangayomi-forked/mangayomi-lastwords)) with danmaku, the comments a video site scrolls over its episodes.

* **Danmaku**: the comments run on the video's own clock, so they pause, seek and speed up with it. The 弹 pill in the player's bar turns them on and off, and a long press opens their settings (opacity, size, speed, area, density, Hide spam, bold, outline, and the comment types to hide). When the comments fail to load, the pill shows a retry arrow and loads them again on a tap. Settings > Downloads > Include danmaku saves them with a download.
* **For extension authors**: a JavaScript source offers comments with `async getDanmaku(url)`, given the episode's url and returning `[{time, text, mode, color, weight, colorful}]`: `time` in seconds, `mode` 1-3 scroll, 4 bottom, 5 top, `color` as 0xRRGGBB, `weight` 1-11 where higher is less likely spam (0 or left out when the site rates none, which Hide spam never hides). A failure is shown as one: throw rather than return `[]`. A source without it shows none.
* **Variety shows**: an episode may carry `number` and `extra: true` beside its `name` and `url`. `number` replaces the number read from the name, for order, Next and the missing-episode label, so an air date in a title (`20261029(第3期下)`) is no longer episode 20261029; a source numbers a variety list by place, and the app matches episodes across refreshes by url, never by that number. An extra (加更, 纯享, 花絮…) plays in order like an episode and counts in the unread badge, Updates and new-episode downloads; only tracker progress leaves it out. A refresh also takes each episode's new `dateUpload`.
* **Extension updates**: a repository that cannot be reached, or answers with an error, keeps its pending updates offered instead of withdrawing them, one failing automatic update no longer stops the rest, and an update leaves a source switched off when its language is. After an update a source's stored settings follow its new code: a choice is kept, a value never changed takes the new default, and an option the source no longer offers is dropped.
* **Playback errors**: when a video cannot be played, the player says why, with buttons for the next video not tried yet and Retry, instead of staying on a black frame.
* **Player gestures**: a double tap seeks with its ripple alone; the timeline comes up only for a swipe. With the controls locked, a double tap still seeks and a held press still speeds playback up, while swipes, volume and brightness stay off.
* **Player picks**: the quality, subtitles or none, audio, speed, and subtitle delay and speed you pick carry to the series' other episodes until the app is closed; another series starts from the settings. A quality the player falls back to after a failure is no pick. AniSkip also skips mixed openings and endings, and offers Skip recap. A touch on any control keeps the controls up, and reloading a video (another quality, Retry) no longer saves its place as 0:00.
* **Player fixes**: the place is saved every 15 seconds while playing and on each pause, so the app ended while away loses little. The default subtitle language picks the stream's own subtitles too; when no subtitle is in that language, subtitles stay off. Subtitles rise above the timeline and pills while they show. The brightness set in the player carries to the next episode and goes back to the system's while the app is away and when the player closes. The unlock pill stays clear of the notch, comments follow the Fit pill, the decoder list shows only this device's decoders, and downloaded subtitles keep their format and no longer overwrite one in the same language.
* **Picture-in-picture on iOS**: going to the home screen keeps the episode playing in a small window, with pause, progress and skip buttons; the button at the top of the player opens the window from inside the app. Settings > Player > Picture-in-picture on leaving the app turns the first off, and then, or once the window is closed, the episode pauses on leaving and its place is saved. In the background the video is drawn on the CPU, as iOS allows no OpenGL ES there ([media-kit fork](https://github.com/jeffx13/media-kit)).
* **Lock screen and sound on iOS**: the episode shows on the lock screen and in Control Center with its cover and progress; their buttons play, pause, skip by the double-tap seek length and scrub, and a double press on headphones opens the next episode while the app is on screen. A call or Siri pauses the video and plays it on afterwards when iOS says so, and headphones or a speaker going away pause it. Settings > Player > Keep playing audio in the background plays the sound on without the picture when you lock the phone or leave the app without picture-in-picture; the picture comes back where the sound is.
* **Player rotation**: on an iPhone the player goes into landscape when iOS turns the screen sideways, which it does only with the rotation lock off, so with the lock on turning the phone never moves the player and the fullscreen pill forces landscape, which the lock cannot undo. Turning the phone upright leaves fullscreen only while the lock is known to be off: iOS turned the screen by itself since the app was last interrupted (Control Center, where the lock is switched, a call, a notification). Locking the screen while watching sideways, or lying down, keeps the video sideways. Next, Previous and autoplay keep the orientation and the hidden status bar, the padlock also holds the screen the way it is, and an episode opened from its page starts as the screen is turned (Use fullscreen, on a phone, starts it in landscape). An iPad turns as it likes, and fullscreen there only hides the bars. With About > Logs on, the log records what the player saw and decided.
* **Readers**: the next or previous chapter keeps volume-key paging, brightness, the screen on and the orientation; a reading mode is kept for a series only when you pick it, and the double-page button holds until the reader closes, leaving Double page auto as it is. Mark duplicate chapter numbers as read marks only copies of the exact same number, never chapters without one. In a novel, a new font or size keeps the paragraph at the top of the page, Fullscreen off is honored, and the next chapter waits past the last page or at the end of the scroll. Read-aloud starts at the paragraph on screen, turns the pages with the voice, and reads on into the next chapter (a switch in its settings). On iOS it reads like an audiobook: on with the phone locked, another app open or the ring switch on silent, into the next chapters (each finished one marked read, pages of pictures passed over), with the chapter and book on the lock screen, whose buttons play, pause and go a paragraph back or on (on past the last paragraph opens the next chapter); calls and headphones going away pause it. Back in the app, the chapter being read opens where the voice is. Volume-key page turns let go of the buttons while Control Center, a notification or a call is up, so a volume change there turns no page, and VoiceOver reads the page slider as pages rather than a percentage.
* **A library of books**: a local folder can be one in iCloud Drive, picked under Settings > Downloads > Add local folder on each device, and Add new books to says which folder new books go into. An install signed under an App ID other than its own, as some signing services sign (Signulous does), is refused every folder by iOS: Add local folder then says so and offers Mangayomi's own folder (Files > On My iPhone > Mangayomi > local), which it reads by itself. An EPUB, CBZ or video at a folder's top level is a title of its own, and a new EPUB book goes straight into the library with its cover, author and description; one removed from the library stays out, and a missing file is never removed: opening it says so. A book iCloud Drive keeps off the device downloads when opened, and a new one is read for its sections on Wi-Fi. Sections are named from the book's contents, else their own heading or title, else as the next part of the last named one ("Chapter 3 · 2"); books already in are named so once. Importing an EPUB or CBZ puts it in the books folder, several at once in a folder of their own as one title; files added to a title, and earlier imports, now live in the app's own storage, as iOS clears the picker's temporary copies. On iOS an EPUB or CBZ can be opened in Mangayomi from Files or another app: iOS hands it over as a copy, which reaches the app however it is signed, and it joins the books folder and opens where it was left, and if it cannot be read or added, a message says why. A book kept unpacked, as Apple Books keeps them in iCloud Drive, is packed back into an EPUB file as it comes in. Progress follows the book to every device through sync: sections that came by sync are matched to the book's file, so none is listed twice. A book's cover shows how far it is read, and the Novel tab's Continue button is on. Pulled past a section's last page, a book read from an EPUB file goes straight on into the next section, and back past its first page into the one before, at its end, with no page between. The folders are read again as the app comes back (at most every 5 minutes) and on the library's pull to refresh; a CBZ volume or video iCloud Drive keeps off the device downloads when opened, as a book does. Removing a local book asks whether to take it out of the library, where it then stays out, or to delete its file from the folder on every device; a local book's menu says how to keep its folder on the device (Files, Keep Downloaded).
* **A title's page**: chapters stay selected while the title is written to and act on what is stored, Back ends a selection before it leaves the page, and selecting rebuilds a row, not the page. Mark previous as read goes by chapter number whichever way the list is sorted. Sorting by date or name keeps ties in chapter order and sorts names by their numbers (Chapter 2 before Chapter 10). Download counts only what is new and says when everything is already downloaded or queued; Next, Unread and All take one copy of each chapter. The group filter stays current, and the chip counts leave out the groups filtered away. An empty list says whether the filters hide everything, with Clear filters, or there are no chapters; a History or Updates search with no match says so. Genres wrap, with +N for the rest; long chapter titles take two lines instead of scrolling; the second line of a row never overflows; rows tell VoiceOver whether they are read, bookmarked or selected; and read rows' details keep their contrast. In the compact grid the source badge sits under the other badges and the title keeps clear of the Continue button, whose tap area is 44 points.
* **Library, Updates and History**: Select all and Invert act on the titles shown. The library menu's Update library updates every title of the kind, and Update category the tab, as pulling the tab down does. Updates holds only the library's titles, in its list and its badges, takes in a title just added, shows a chapter read elsewhere as read, and updates the library when pulled down. On a title's page a selection of downloaded and new chapters offers both Download and Delete, a download says how many chapters it queued, and Save cover works for any title and says when it fails. History opens the chapter its row names; Continue opens the chapter after the last one read and leaves finished series out; a finished series' button reads Read again. Remove everything names the tab it clears.
* **Keeping your data safe**: Clean database and Clear library also delete the removed titles' downloaded files unless unticked, as nothing would find them again. Restoring a Kotatsu backup keeps the library as it was to roll back to, as the other formats do, and a backup's password replaces this device's only once its restore went through. Download location is one picker in both screens, with Default, and says that downloads made so far stay where they are. A scheduled backup checks again on each tick instead of once per run, and its encoding and zipping no longer hold up the app. With app lock on and no passcode left on the device, the lock turns itself off instead of locking you out for good. On iOS, Save image puts the page in Photos, asking only to add to it, and a folder picker cancelled no longer opens a second one. Clean database leaves local books alone: a removed book's record is what keeps it off the shelf.
* **Downloads, updates and backups**: on iOS, downloads, library updates and syncs take the time iOS gives an app to finish after it leaves the screen; downloads still under way then stop cleanly before iOS suspends the app, stay queued and go on as it comes back. A queue left unfinished starts again at launch unless it was paused, and a pause holds across launches. With Downloads only on Wi-Fi, one notice says so, the queue shows Waiting for Wi-Fi, and it starts as Wi-Fi connects. Cancelling a download deletes what it saved so far, and the queue's menu has Cancel all downloads and Clear failed. The library update toast keeps its Cancel however long a title takes, and the failures dialog says why each title failed, with Retry failed. Later on the app update dialog skips that version until a newer one (About's check still offers it); the dialog waits until a reader or the player closes, and a check that cannot reach GitHub says so. Scheduled backups are named `mangayomi_auto_<time>.backup` and keep the newest five of them; a backup made by hand is never deleted. A full restore keeps a chapter's download mark only when its files are on this device. Toasts about backups, restores, sync sign-in and failed downloads are in the app's language.
* **Browse and search**: a source's list loads its next page on scroll or Load more without sticking on a spinner; an empty page ends the list, a failed one offers Retry, and a new tab, search or filter starts from the first page. Clearing a source's search shows Popular again; the filter sheet changes nothing until Filter is pressed, and a saved search runs without the filters set before it. Back from the webview a source's error page loads again. Global search shows a source again once it has results for a new query, and clearing the field searches nothing rather than the term it opened with. A long press on a cover adds the title as its page's button does (categories, and the same title from another source offered to migrate) and asks before taking one out. The Extensions tab offers Add repository when there is none. Mass migration matches titles in any script and ticks only close matches, and it asks before stopping while it matches or migrates.
* **Around the app**: Pure black is offered whenever the app is dark, a dark system theme included. The incognito and downloaded-only bands are the status bar's height plus a line, with the page right under them. The merged library button opens the first library in the navigation order as it is now. Discord presence settings show only on desktop, where it runs. Settings search names the group a setting sits in, and finds the internal player's settings under that name.
* **Sync between your devices**: besides its auto-sync interval, the app syncs as it leaves the screen, with the time iOS gives an app to finish, and as it starts or comes back, so what you watched here reaches your other devices before you put the phone down, and what you watched there is in before you pick an episode. A locked app syncs once you unlock it; the interval still paces the syncs while the app stays open.
* **Sync and trackers**: signing out, leaving a host, or signing in to another server or account starts the next sync over, so nothing the new one has from before is skipped. A sync that fails says whether to sign in again, pair with the host again, or update the server, or that the server could not be reached, and the connection is checked again only when what it connects to changes, not after every sync. Opening pairing that fails says so instead of blaming the network, and a host that could not start says why in a line. A tracker's token is renewed once for everyone waiting, never sticks half-way, and signs the account out only when the tracker refuses it; Kitsu now renews its token instead of signing out as it expires, and checks that its updates went through. Progress that did not reach a tracker is kept and sent again as the app opens or the network returns (an update the tracker refuses for good is said once instead), the title's Tracking card says it is not sent yet, and a failed tracker sign in says so.
* **Extensions and settings**: pulling down on the Extensions tab, even an empty one, reads the repositories and names any it could not read; hiding a repository no longer reads them all again, and what is installed from a hidden one stays listed. Uninstalling an extension says its settings and sign-ins go while the library stays, and deleting its cookies asks first. On iOS the extension runtime is described for what it is, and the link to the vanished M-Extension-Server repository is gone. Settings search finds about thirty more rows, the novel reader's and read-aloud's among them, and no longer lists rows the device does not have; a test fails when a new row is left out. Automatic library updates say they run as the app opens or comes back, the user agent goes back to the default when left empty, the tap layout rows say they need tap zones, Custom DNS is gone (it sent every site to that one address), a hidden Updates or Tracking tab is reachable from More, and replaying the welcome screen starts from the libraries you kept.
* **Downloads and local folders**: Data and storage shows what downloads take and can delete them all, after asking, leaving the titles in the library. A failed download in the queue says why and offers Retry, and the queue says Paused while it is. Adding a local folder that is already there says so, on iOS the row says to go into the folder before tapping Open, a folder the picker cannot give says why, a new one is read at once, Rescan says when it is done, removing a folder says its titles stay and nothing in it is deleted, and an import that fails says why and lets the dialog close.
* **Speed**: while a library update writes title after title, the library is filtered again at most twice a second instead of after every write, and a category's titles are worked out once per change rather than on every build. The Updates tab holds its newest 500 rows, the calendar works out its dates once per change, chapter rows read two shared download watches instead of a query and a watch each, and the six download workers start with the first download instead of at launch. Covers decode at 512 pixels wide at most: the old bound was the file's size, which most covers are under, so nearly all decoded at full size, while history and banner covers came out blurred; a custom cover decodes once.
* **Library updates**: the update toast has Cancel, which stops the update after the title under way; what was found so far is kept.
* **iOS**: each [release](https://github.com/jeffx13/mangayomi/releases) carries an unsigned IPA; sign it with a signing service or Xcode. It keeps the official bundle id, so it installs over the official app; signed with the same certificate as the copy it replaces, it keeps that copy's library. A service that signs under an App ID of its own and keeps the bundle id (Signulous does) leaves iOS refusing the app any folder or file opened in place: books then go in Mangayomi's own folder in Files, and Import and Open in still work, as both copy the file in. Mihon (Java) extensions do not run on iOS: the server their runtime needs was published by kodjodevf/M-Extension-Server, which no longer exists.

## Download
Get the app from our [releases page](https://github.com/kodjodevf/mangayomi/releases).

## iOS Sideloading Sources
These install the official app, not this fork.

<a href="https://intradeus.github.io/http-protocol-redirector?r=altstore://source?url=https://raw.githubusercontent.com/kodjodevf/mangayomi/refs/heads/main/repo/source.json"><img alt="AltStore Source" src="repo/images/buttons/altstore_button.png" width="150"></a>
&nbsp;
<a href="https://intradeus.github.io/http-protocol-redirector?r=feather://source/https://raw.githubusercontent.com/kodjodevf/mangayomi/refs/heads/main/repo/source.json"><img alt="Feather Source" src="repo/images/buttons/feather_button.png" width="150"></a>
&nbsp;
<a href="https://intradeus.github.io/http-protocol-redirector?r=sidestore://source?url=https://raw.githubusercontent.com/kodjodevf/mangayomi/refs/heads/main/repo/source.json"><img alt="Sidestore Source" src="repo/images/buttons/sidestore_button.png" width="150"></a>
&nbsp;
<a href="https://raw.githubusercontent.com/kodjodevf/mangayomi/refs/heads/main/repo/source.json"><img alt="Direct URL Source" src="repo/images/buttons/url_button.png" width="150"></a>

Note: Only future releases (> 0.5.2) will be signed (and therefore have AltStore/SideStore compatibility).

## Using flutter_rust_bridge

To run and build this app, you need to have
[Flutter SDK](https://docs.flutter.dev/get-started/install)
and [Rust toolchain](https://www.rust-lang.org/tools/install)
installed on your system.
You can check that your system is ready with the commands below.
Note that all the Flutter subcomponents should be installed.

```bash
rustc --version
flutter doctor
```

You also need to have the CLI tool for flutter_rust_bridge ready.

```bash
cargo install 'flutter_rust_bridge_codegen'
```

run the following command:

```bash
flutter_rust_bridge_codegen generate
```

Now you can run and build this app just like any other Flutter projects.

```bash
flutter run
```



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