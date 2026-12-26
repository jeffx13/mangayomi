import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/providers/security_state_provider.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/services/ended_titles.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/services/library_update_rules.dart';
import 'package:mangayomi/services/library_updater.dart';
import 'package:mangayomi/services/new_chapters/notification_channel.dart';
import 'package:mangayomi/services/new_chapters/turns.dart';
import 'package:mangayomi/services/releases/ask_for_days.dart';
import 'package:mangayomi/services/releases/awaited_release.dart';
import 'package:mangayomi/services/releases/title_outlook.dart';
import 'package:mangayomi/services/update_manga_detail_providers.dart';
import 'package:mangayomi/utils/connectivity.dart';
import 'package:mangayomi/utils/constant.dart' show toImgUrl;
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/frame_gaps.dart';
import 'package:mangayomi/utils/item_type_filters.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// How long before the end of its time a round starts no further title.
@visibleForTesting
var roundMargin = const Duration(seconds: 6);

/// How soon a title asked as the app opens is asked again.
const _askedAgainAfter = Duration(minutes: 30);

/// Those being asked now, which nothing else asks meanwhile.
final _asking = <int>{};

/// When each title was last looked at, and what no notification has told yet.
class _RoundState {
  final checked = <int, int>{};
  final pending = <int, Set<int>>{};

  static _RoundState read(File file) {
    final state = _RoundState();
    try {
      final json = jsonDecode(file.readAsStringSync()) as Map;
      for (final MapEntry(:key, :value) in (json['checked'] as Map).entries) {
        state.checked[int.parse(key as String)] = value as int;
      }
      for (final MapEntry(:key, :value) in (json['pending'] as Map).entries) {
        state.pending[int.parse(key as String)] = {
          ...(value as List).cast<int>(),
        };
      }
    } catch (_) {
      // None yet, or not one that can be read.
    }
    return state;
  }

  /// In one go, so a late answer never writes over a later round's.
  static void change(File file, void Function(_RoundState state) change) {
    final state = read(file);
    change(state);
    File('${file.path}.part')
      ..writeAsStringSync(
        jsonEncode({
          'checked': {
            for (final MapEntry(:key, :value) in state.checked.entries)
              '$key': value,
          },
          'pending': {
            for (final MapEntry(:key, :value) in state.pending.entries)
              '$key': value.toList(),
          },
        }),
      )
      ..renameSync(file.path);
  }
}

/// Returns how many chapters it queued. [stop] ends the waiting for answers.
Future<int> runNewChapterRound(
  ProviderContainer container, {
  required Duration budget,
  required bool unmetered,
  Future<void>? stop,
}) async {
  final settings = settingsRepository.current;
  if (!(settings.notifyNewChapters ?? false) ||
      (!unmetered && (settings.autoLibraryUpdateWifiOnly ?? true)) ||
      container.read(libraryUpdateProvider)) {
    return 0;
  }
  final watch = Stopwatch()..start();
  var stopped = false;
  unawaited(stop?.then((_) => stopped = true));
  final support = await getApplicationSupportDirectory();
  final file = File(p.join(support.path, 'new_chapters.json'));
  final checked = _RoundState.read(file).checked;

  final muted = settings.mutedNotificationTitles?.toSet() ?? const <int>{};
  await loadForUpdate();
  final titles = filterForUpdate([
    for (final manga in _libraryTitles())
      if (!muted.contains(manga.id)) manga,
  ], wholeLibrary: true);
  final web = settings.webEpisodeInfo ?? true;
  final now = DateTime.now().millisecondsSinceEpoch;
  final due = <Manga, int>{};
  final gaps = FrameGaps();
  for (final manga in titles) {
    final looked = max(checked[manga.id] ?? 0, manga.lastUpdate ?? 0);
    if (now - looked < shortestWait.inMilliseconds) continue;
    due[manga] = dueAt(
      manga,
      looked: looked,
      opened:
          (manga.lastRead ?? 0) > 0 ||
          !historyRepository.isEmptyForManga(manga.id),
      ended: () => hasEndedInFull(manga),
      expected: () => outlookOfTitle(
        manga,
        web: web,
        from: DateTime.fromMillisecondsSinceEpoch(looked),
      ).due,
    );
    await gaps.leave();
  }
  final queue = dueTitles(due, now).iterator;

  var queued = 0;
  final looking = <int>{}, kinds = <ItemType>{};
  Future<void> look(Manga manga) async {
    final id = manga.id!;
    if (_askedMeanwhile(file, id, checked)) return;
    looking.add(id);
    final (:found, queued: downloads) = await _ask(container, manga);
    queued += downloads;
    looking.remove(id);
    kinds.add(manga.itemType);
    _RoundState.change(file, (state) {
      if (found.isNotEmpty) {
        state.pending.putIfAbsent(id, () => {}).addAll([
          for (final chapter in found) chapter.id!,
        ]);
      }
      state.checked[id] = DateTime.now().millisecondsSinceEpoch;
    });
  }

  Future<void> worker() async {
    while (!stopped &&
        watch.elapsed < budget - roundMargin &&
        queue.moveNext()) {
      await look(queue.current);
    }
  }

  final left = budget - watch.elapsed;
  final timeUp = Completer<void>();
  final timer = Timer(left.isNegative ? Duration.zero : left, timeUp.complete);
  await Future.any([
    Future.wait([for (var i = 0; i < 3; i++) worker()]),
    timeUp.future,
    ?stop,
  ]);
  timer.cancel();
  stopped = true;
  // No longer waited for, so another look may ask.
  _asking.removeAll(looking);
  if (timeUp.isCompleted && looking.isNotEmpty) {
    // Waits for its next turn, or dead sources would take every round.
    _RoundState.change(file, (state) {
      final now = DateTime.now().millisecondsSinceEpoch;
      for (final id in looking) {
        state.checked[id] = now;
      }
    });
  }
  await _noteChecked(kinds);
  await _announce(file);
  return queued;
}

Future<void> _noteChecked(Set<ItemType> kinds) async {
  if (kinds.isEmpty) return;
  await settingsRepository.update((s) => noteLibraryChecked(s, kinds));
}

Future<int> runRequestedRound(
  ProviderContainer container,
  Object? request, {
  Future<void>? stop,
}) {
  final asked = request is Map ? request : const {};
  return runNewChapterRound(
    container,
    budget: Duration(seconds: asked['seconds'] as int? ?? 20),
    unmetered: asked['unmetered'] as bool? ?? false,
    stop: stop,
  );
}

/// What is new in [manga] by its source, and how many of those it queued.
Future<({List<Chapter> found, int queued})> _ask(
  ProviderContainer container,
  Manga manga,
) async {
  final id = manga.id!;
  var found = const <Chapter>[];
  var queued = 0;
  _asking.add(id);
  try {
    final before = chapterRepository.countedIdsOf(id);
    final firstLoad = manga.neverLoaded || before.isEmpty;
    await container.read(
      updateMangaDetailProvider(
        mangaId: id,
        isInit: false,
        showToast: false,
      ).future,
    );
    if (!firstLoad) found = newChaptersSince(manga, before);
    if (found.isNotEmpty && _downloads(manga)) {
      queued = (await downloadRepository.enqueueAll(
        found,
        byItself: true,
      )).length;
    }
  } catch (error) {
    AppLogger.log(
      'New chapter check failed for ${manga.name}: $error',
      logLevel: LogLevel.error,
    );
  }
  _asking.remove(id);
  return (found: found, queued: queued);
}

/// Whether a round or an opening has asked for [id] since [checked] was read.
bool _askedMeanwhile(File file, int id, Map<int, int> checked) =>
    _asking.contains(id) || _RoundState.read(file).checked[id] != checked[id];

/// The library's titles of the kinds shown that have a source.
List<Manga> _libraryTitles() {
  final kinds = visibleItemTypes(settingsRepository.current.hideItems ?? []);
  // Many titles share a source, which is asked for once.
  final here = <Object, bool>{};
  return [
    for (final manga in mangaRepository.getFavoritesNonLocalArchive())
      if (kinds.contains(manga.itemType) &&
          here.putIfAbsent((
            manga.itemType,
            manga.sourceId,
            manga.source,
            manga.lang,
          ), () => sourceRepository.hasSourceOf(manga)))
        manga,
  ];
}

/// As the app is opened: asks for the titles whose expected release has come,
/// and tells nothing. Then has the days to come asked for, which is not waited
/// for. Returns how many chapters it queued.
Future<int> lookForDue(
  ProviderContainer container, {
  required List<ConnectivityResult> links,
}) async {
  final settings = settingsRepository.current;
  if (!container.read(appUnlockedStateProvider) ||
      container.read(libraryUpdateProvider) ||
      links.contains(ConnectivityResult.none) ||
      (settings.autoLibraryUpdateWifiOnly ?? true) && !isUnmetered(links)) {
    return 0;
  }
  final support = await getApplicationSupportDirectory();
  final file = File(p.join(support.path, 'new_chapters.json'));
  await loadForUpdate();
  final checked = _RoundState.read(file).checked;
  final web = settings.webEpisodeInfo ?? true;
  final now = DateTime.now();
  final due = <Manga>[];
  final gaps = FrameGaps();
  for (final manga in _libraryTitles()) {
    final looked = max(checked[manga.id] ?? 0, manga.lastUpdate ?? 0);
    // One never loaded waits for nothing.
    if (looked <= 0 ||
        now.millisecondsSinceEpoch - looked < _askedAgainAfter.inMilliseconds) {
      continue;
    }
    final expected = outlookOfTitle(
      manga,
      web: web,
      from: DateTime.fromMillisecondsSinceEpoch(looked),
    ).due;
    if (expected != null && !expected.isAfter(now) ||
        awaitedRelease(manga, web: web, now: now) != null) {
      due.add(manga);
    }
    await gaps.leave();
  }
  var queued = 0;
  await runGrouped(
    filterForUpdate(due, wholeLibrary: true),
    (manga) => manga.source,
    (manga) async {
      final id = manga.id!;
      if (_askedMeanwhile(file, id, checked)) return;
      // Marked before it is asked, so that the hourly look leaves it alone.
      _RoundState.change(file, (state) {
        state.checked[id] = DateTime.now().millisecondsSinceEpoch;
      });
      queued += (await _ask(container, manga)).queued;
    },
  );
  await _noteChecked({for (final manga in due) manga.itemType});
  if (web) {
    unawaited(
      askForDays([
        for (final manga in _libraryTitles())
          if (manga.itemType == ItemType.anime) manga,
      ]),
    );
  }
  return queued;
}

bool _downloads(Manga manga) {
  final settings = settingsRepository.current;
  return (settings.downloadNewChapters ?? false) &&
      downloadsNewChaptersOf(
        manga,
        included: existingCategoryIds(
          settings.downloadNewChaptersCategories ?? const [],
          [for (final category in categoryRepository.getAll()) category.id!],
        ),
        excluded: settings.downloadNewChaptersExcludedCategories ?? const [],
      );
}

Future<void> _announce(File file) async {
  // Forgotten before it is posted: a round cut short here says nothing twice.
  var pending = <int, Set<int>>{};
  _RoundState.change(file, (state) {
    pending = {...state.pending};
    state.pending.clear();
  });
  final settings = settingsRepository.current;
  final muted = settings.mutedNotificationTitles?.toSet() ?? const <int>{};
  final found = <(Manga, int)>[];
  final news = <int>[];
  for (final MapEntry(key: id, value: chapters) in pending.entries) {
    final manga = mangaRepository.findById(id);
    if (manga == null || !(manga.favorite ?? false) || muted.contains(id)) {
      continue;
    }
    final unread = [
      for (final chapter in chapterRepository.getAllByIds(chapters.toList()))
        if (chapter != null && chapter.isRead != true) chapter.id!,
    ];
    if (unread.isEmpty) continue;
    found.add((manga, unread.length));
    news.addAll(unread);
  }
  if (found.isEmpty) return;

  final hidden = settings.hideNotificationContent ?? false;
  final locale = settings.locale;
  final l10n = lookupAppLocalizations(
    basicLocaleListResolution([
      Locale(locale?.languageCode ?? 'en', locale?.countryCode),
    ], AppLocalizations.supportedLocales),
  );
  final notice = newChapterNotice(l10n, found, hidden: hidden);
  final (:category, :buttons) = newChapterButtons(l10n, found);
  await NewChapterNotifications.post(
    channel: l10n.new_chapters_title,
    title: notice.title,
    body: notice.body,
    link: notice.link,
    badge: updatesBadgeCount(),
    image: found.length == 1 && !hidden ? await _cover(found.first.$1) : null,
    category: category,
    buttons: buttons,
    chapters: news,
    read: found.length == 1 ? 'tabiyomi://read?id=${found.first.$1.id}' : null,
  );
}

/// [hidden] names no title.
({String title, String body, String link}) newChapterNotice(
  AppLocalizations l10n,
  List<(Manga, int)> found, {
  required bool hidden,
}) {
  final videos = found.where((e) => e.$1.itemType == ItemType.anime).length;
  return (
    title: videos == 0
        ? l10n.new_chapters_title
        : videos == found.length
        ? l10n.new_episodes_title
        : l10n.new_chapters_and_episodes_title,
    body: hidden
        ? l10n.new_in_n_titles(found.length)
        : [
            for (final (manga, count) in found)
              count > 1 ? '${manga.name} ($count)' : manga.name ?? '',
          ].join(', '),
    link: found.length == 1 && !hidden
        ? 'tabiyomi://title?id=${found.first.$1.id}'
        : 'tabiyomi://updates',
  );
}

/// Read is for one title's news; the other buttons fit any number.
({String category, List<NotificationButton> buttons}) newChapterButtons(
  AppLocalizations l10n,
  List<(Manga, int)> found,
) {
  final watched = found.every((e) => e.$1.itemType == ItemType.anime);
  final one = found.length == 1;
  return (
    category: 'new-chapters.${watched ? 'video' : 'text'}.${one ? 1 : 2}',
    buttons: [
      if (one) (id: 'read', title: watched ? l10n.watch : l10n.read),
      (id: 'mark', title: watched ? l10n.mark_as_seen : l10n.mark_as_read),
      (id: 'download', title: l10n.download),
    ],
  );
}

/// From what is already kept; null without one.
Future<String?> _cover(Manga manga) async {
  try {
    var bytes = manga.customCoverImage;
    if (bytes == null) {
      final cached = await CustomExtendedNetworkImageProvider.findCachedFile(
        toImgUrl(manga.imageUrl ?? ''),
        null,
      );
      if (cached == null) return null;
      bytes = await cached.readAsBytes();
    }
    final extension = switch (bytes.take(3).toList()) {
      [0xFF, 0xD8, 0xFF] => 'jpg',
      [0x89, 0x50, 0x4E] => 'png',
      [0x47, 0x49, 0x46] => 'gif',
      _ => null,
    };
    if (extension == null) return null;
    final directory = await getTemporaryDirectory();
    final file = File(p.join(directory.path, 'notification_cover.$extension'));
    await file.writeAsBytes(bytes);
    return file.path;
  } on Exception catch (_) {
    return null;
  }
}

int updatesBadgeCount() =>
    settingsRepository.current.showUpdatesBadge ?? true ? _newUpdates() : 0;

int _newUpdates() {
  final settings = settingsRepository.current;
  final hidden = settings.hideItems ?? const <String>[];
  return min(
    countNewUpdates(
      listedUpdates(
        updateRepository.getUnreadExcludingHiddenItemTypes(
          hideManga: hidden.contains('/MangaLibrary'),
          hideAnime: hidden.contains('/AnimeLibrary'),
          hideNovel: hidden.contains('/NovelLibrary'),
          since: settings.updatesLastSeenAt ?? 0,
        ),
      ),
      settings.updatesLastSeenAt ?? 0,
    ),
    9999,
  );
}

Future<void> syncNewChapterBadge() async {
  if (!NewChapterNotifications.isSupported ||
      !(settingsRepository.currentOrNull?.notifyNewChapters ?? false)) {
    return;
  }
  await NewChapterNotifications.setBadge(updatesBadgeCount());
  if (_newUpdates() == 0) await NewChapterNotifications.withdraw();
}

/// False when the permission was refused.
Future<bool> setNewChapterNotifications(bool on) async {
  if (on && !await NewChapterNotifications.authorize()) return false;
  await settingsRepository.update((s) => s.notifyNewChapters = on);
  await NewChapterNotifications.schedule(on);
  await NewChapterNotifications.setBadge(on ? updatesBadgeCount() : 0);
  if (!on) await NewChapterNotifications.withdraw();
  return true;
}

Future<void> toggleMutedTitle(int mangaId) => settingsRepository.update((s) {
  final muted = [...?s.mutedNotificationTitles];
  if (!muted.remove(mangaId)) muted.add(mangaId);
  s.mutedNotificationTitles = muted;
});
