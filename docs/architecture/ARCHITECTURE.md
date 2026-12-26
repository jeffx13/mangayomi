# Where things are

One Flutter app for iPhone, Android, Android TV, Windows, macOS and Linux. It reads manga, plays anime and reads novels from sources a person adds, and from files. This page says where each thing lives and what may use what. How it looks is in [DESIGN.md](../design/DESIGN.md), how devices sync in [sync.md](../sync.md).

## The features

Each has a folder in `lib/modules`, and its tests in the same folder of `test/modules`. A feature starts at the page named here; its route is in `lib/router/router.dart`.

| Feature | Folder | Starts at |
|---|---|---|
| The tab bar, the rail, what runs while the app is open | `main_view` | `main_screen.dart` |
| Library | `library` | `library_screen.dart` |
| A title: its chapters, tracking, covers, merging | `title` | `manga_details_view.dart` |
| Activity: updates, history, what comes next | `activity`, with `updates`, `history`, `upcoming` | `activity_screen.dart` |
| Browse: sources, extensions, repositories, search in all | `browse` | `browse_screen.dart` |
| One source's titles, and the files of this device | `source` | `manga_home_screen.dart` |
| Moving titles to another source | `migration` | `mass_migration_source_selection_screen.dart` |
| Lists of the trackers, watch order, recommendations | `tracker_library` | `tracker_library_screen.dart` |
| Downloads: the queue, by title, the buttons | `downloads` | `downloads_page.dart` |
| Manga reader | `manga_reader` | `reader_view.dart` |
| Book reader (a web page: `assets/reader`) | `book_reader` | `book_reader_view.dart` |
| Novel reader without a web view (Linux, Windows without WebView2) | `novel_reader` | `novel_reader_view.dart` |
| Read aloud | `read_aloud` | `read_aloud.dart` |
| Video player, audiobooks, danmaku | `player` | `anime_player_view.dart` |
| Casting | `cast` | `casting.dart` |
| An audiobook's text beside the voice, with the books' letters and word card | `audiobook` | `book_text_view.dart` |
| Looking up words, translation, Ask AI | `lookup` | `book_lookup_card.dart` |
| Settings, and their search | `settings` | `settings_screen.dart`, `settings_index.dart` |
| More: statistics, categories, vocabulary, backup | `more` | `more_screen.dart` |
| The first start | `onboarding` | `onboarding_screen.dart` |
| Links and files opened from outside | `app_links` | `deep_links.dart` |
| A site in the app, with its sign-in and its check | `webview` | `webview.dart` |
| What several features show | `widgets` | |
| What the readers and the player share | `reader_common` | |

## The layers

A folder may use those below it, never those above. `test/core/architecture/architecture_test.dart` holds the exact list and fails on a wrong import.

| Folder in `lib` | What is in it |
|---|---|
| `modules`, `router` | what is on the screen |
| `providers` | state several features share, kept in the settings |
| `services` | work without a screen: network, downloads, trackers, sync, local files, notifications |
| `eval` | the sources: one folder for each kind of extension, all behind `interface.dart` |
| `repositories` | the database, one file for each kind of thing in it |
| `models` | what is stored and passed around |
| `utils`, `core` | small helpers every layer uses |

`main.dart` and `startup.dart` start it all, and nothing below imports them. The kinds of media (`manga_reader`, `book_reader`, `novel_reader`, `player`) don't know each other: what they share is in `reader_common`.

What no test can hold:

- A service gets plain values or a provider's `Ref`, not a widget's: the widget may be gone before the work is done.
- A query starts at an index (`where`) and filters only what is left. Loading a title's `chapters` reads every row, so nothing drawn many times may do it.
- What takes longer than a frame (archives, encryption, large JSON) runs in an isolate of its own.
- What differs by platform asks `lib/utils/platform_utils.dart`, which tests can answer for.

## A source, from its file to the screen

`services/fetch_sources_list.dart` reads the repositories and stores each source with its code. `eval/lib.dart` picks the runtime by the code's language: Dart (interpreted), JavaScript (QuickJS), LNReader (QuickJS too), Aidoku (WebAssembly in Rust) or Mihon (a small server of its own, on Android and computers). Every call goes through `services/source_workers.dart`, and out to the network by `services/http/m_client.dart`, which keeps the cookies and solves a site's check in a web view.

## Outside `lib`

| Folder | What it is |
|---|---|
| `packages/shiori` | the design system; `widgetbook` shows its parts |
| `packages/mangayomi_sync` | the format of sync, shared by the app and `server` |
| `rust` | HTTP, WebAssembly, archives and the sync host, called through `lib/src/rust` |
| `go` | the torrent engine; its built libraries are in the repository |
| `assets/reader` | the book reader's page, tested in `test/reader` |
| `ios`, `android`, `windows`, `macos`, `linux` | the platforms' own code; each bridge is a method channel named `com.kodjodevf.mangayomi.…` |
| `tool` | makes the icons, the dictionaries and the video library |

## Generated files

They are committed. After a change to a model or a provider: `dart run build_runner build`. To a text in `lib/l10n/app_en.arb`: `flutter gen-l10n`. To a function in `rust/src/api`: `flutter_rust_bridge_codegen generate`.
