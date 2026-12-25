import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/eval/aidoku/aidoku_ext_dart.dart' as aidoku;
import 'package:mangayomi/eval/aidoku/defaults.dart';
import 'package:mangayomi/eval/aidoku/filters.dart';
import 'package:mangayomi/eval/aidoku/mapping.dart';
import 'package:mangayomi/eval/aidoku/net.dart';
import 'package:mangayomi/eval/aidoku/package.dart';
import 'package:mangayomi/eval/aidoku/preferences.dart';
import 'package:mangayomi/eval/interface.dart';
import 'package:mangayomi/eval/model/filter.dart' as m_filter;
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/services/source_code_errors.dart';

const _htmlEscape = HtmlEscape(HtmlEscapeMode.element);

class AidokuExtensionService implements ExtensionService {
  @override
  late Source source;

  aidoku.Source? _aidokuSource;
  List<aidoku.Filter>? _cachedFilters;
  Future<aidoku.Source>? _init;

  /// Null until they loaded, as [_cachedFilters]: a failure is tried again.
  List<aidoku.Listing>? _listings;

  /// The try at both that is under way, which calls made meanwhile wait for.
  Future<void>? _lists;

  AidokuExtensionService(this.source);

  late final _defaults = AidokuDefaults(source);
  late AidokuPackage _package = AidokuPackage(source);

  Future<aidoku.AidokuRunner> _runnerFactory(
    Uint8List wasmBytes,
    String sourceKey,
  ) async {
    _defaults.restore(sourceKey);
    return await aidoku.AidokuRustRunner.create(
      bytes: wasmBytes,
      sourceKey: sourceKey,
      requestHandler: (request) => answerAidokuRequest(source, request),
      cookieHosts: _ownHosts,
      onDefaultSet: (key, value) => _defaults.keep(sourceKey, key, value),
    );
  }

  Iterable<String> _ownHosts() sync* {
    for (final url in [
      source.baseUrl,
      ...?_aidokuSource?.urls,
      if (_aidokuSource case final s?)
        aidoku.SettingsStore.shared.object('${s.settingsKey}.url')?.toString(),
    ]) {
      final host = Uri.tryParse(url ?? '')?.host.toLowerCase();
      if (host != null && host.isNotEmpty) yield host;
    }
  }

  Future<aidoku.Source> _ensureInitialized() async {
    final init = _init ??= _initialize();
    final aidoku.Source loaded;
    try {
      loaded = await init;
    } catch (_) {
      if (identical(_init, init)) _init = null;
      rethrow;
    }
    await (_lists ??= _loadLists(loaded));
    return loaded;
  }

  Future<void> _loadLists(aidoku.Source loaded) async {
    try {
      _cachedFilters ??= await loaded.getSearchFilters();
    } catch (e, st) {
      SourceCodeErrors.report(source, 'Filters', e, st);
    }
    try {
      _listings ??= await loaded.getListings();
    } catch (e, st) {
      SourceCodeErrors.report(source, 'Listings', e, st);
    }
    if (_cachedFilters == null || _listings == null) _lists = null;
  }

  /// The listings, the package's own where the source's could not be asked.
  List<aidoku.Listing> _listingsOf(aidoku.Source loaded) =>
      _listings ?? loaded.staticListings;

  Future<aidoku.Source> _initialize() async {
    final code = source.sourceCode ?? '';
    if (code.isNotEmpty) {
      // Check if sourceCode is a file path
      final file = File(code);
      if (file.existsSync()) {
        _aidokuSource = await aidoku.Source.loadFromAix(
          file,
          runnerFactory: _runnerFactory,
          defaultLanguage: source.lang,
        );
      } else {
        final Uint8List bytes;
        try {
          bytes = base64Decode(code);
        } on FormatException {
          throw StateError(
            'Aidoku source "${source.name}": the payload is neither an existing file nor base64.',
          );
        }
        _aidokuSource = await aidoku.Source.loadFromAixBytes(
          bytes,
          runnerFactory: _runnerFactory,
          defaultLanguage: source.lang,
        );
      }
    } else if (source.sourceCodeUrl != null &&
        source.sourceCodeUrl!.isNotEmpty) {
      final file = File(source.sourceCodeUrl!);
      if (file.existsSync()) {
        _aidokuSource = await aidoku.Source.loadFromAix(
          file,
          runnerFactory: _runnerFactory,
          defaultLanguage: source.lang,
        );
      }
    }

    if (_aidokuSource == null) {
      throw StateError(
        'Failed to initialize Aidoku source "${source.name}": No valid .aix binary payload found.',
      );
    }

    return _aidokuSource!;
  }

  Future<m_filter.FilterList> fetchFilterList() async {
    await _ensureInitialized();
    return getFilterList();
  }

  @override
  String get sourceBaseUrl =>
      _aidokuSource?.urls.firstOrNull ?? source.baseUrl ?? '';

  /// Whether the source reworks page images after download (descrambling),
  /// which the app does not run.
  bool get processesPages => _aidokuSource?.features.processesPages ?? false;

  @override
  bool get supportsLatest =>
      _listings == null || _latestListing(_listings!) != null;

  @override
  void dispose() {
    _aidokuSource?.dispose();
    _aidokuSource = null;
    _cachedFilters = null;
    _package = AidokuPackage(source);
    _init = null;
    _lists = null;
    _listings = null;
  }

  @override
  Map<String, String> getHeaders() {
    final headers = <String, String>{};

    final key = _aidokuSource?.settingsKey;
    final activeUrl = key != null
        ? aidoku.SettingsStore.shared.object('$key.url')?.toString()
        : null;
    final baseUrl = (activeUrl != null && activeUrl.isNotEmpty)
        ? activeUrl
        : (sourceBaseUrl.isNotEmpty ? sourceBaseUrl : (source.baseUrl ?? ''));

    if (baseUrl.isNotEmpty) {
      headers['Referer'] = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
      try {
        final uri = Uri.parse(baseUrl);
        if (uri.hasScheme && uri.hasAuthority) {
          headers['Origin'] = '${uri.scheme}://${uri.host}';
        }
      } catch (_) {}
    }

    headers['Accept'] =
        'image/avif,image/webp,image/apng,image/svg+xml,image/*,*/*;q=0.8';

    return headers;
  }

  static final _latestName = RegExp(
    r'\b(latest|updates?|recent|newest|new)\b',
    caseSensitive: false,
  );

  static aidoku.Listing? _latestListing(List<aidoku.Listing> listings) {
    for (final l in listings) {
      if (l.id == 'latest' || _latestName.hasMatch(l.name)) return l;
    }
    return null;
  }

  @override
  Future<MPages> getPopular(int page) async {
    final s = await _ensureInitialized();
    final listings = _listingsOf(s);
    if (s.features.providesListings && listings.isNotEmpty) {
      final popularListing = listings.firstWhere(
        (l) =>
            l.id == 'popular' ||
            l.name.toLowerCase().contains('popular') ||
            l.name.toLowerCase().contains('trending'),
        orElse: () => listings.first,
      );
      final res = await s.getMangaList(popularListing, page);
      return aidokuPagesOf(res);
    } else {
      final res = await s.getSearchMangaList(null, page, []);
      return aidokuPagesOf(res);
    }
  }

  @override
  Future<MPages> getLatestUpdates(int page) async {
    final s = await _ensureInitialized();
    final latest = s.features.providesListings
        ? _latestListing(_listingsOf(s))
        : null;
    if (latest == null) return MPages(list: [], hasNextPage: false);
    return aidokuPagesOf(await s.getMangaList(latest, page));
  }

  @override
  Future<MPages> search(String query, int page, List<dynamic> filters) async {
    final s = await _ensureInitialized();
    final filterValues = aidokuValuesOf(
      filters,
      _cachedFilters ?? _aidokuSource?.getSearchFiltersSync(),
    );
    final res = await s.getSearchMangaList(query, page, filterValues);
    return aidokuPagesOf(res);
  }

  @override
  Future<MManga> getDetail(String url) async {
    final s = await _ensureInitialized();
    final manga = aidokuTitleOfLink(url);

    final updated = await s.getMangaUpdate(
      manga,
      needsDetails: true,
      needsChapters: true,
    );

    return aidokuMangaOf(updated, url);
  }

  @override
  Future<List<PageUrl>> getPageList(String url) async {
    final s = await _ensureInitialized();
    final manga = aidokuTitleOfLink(url);
    final chapter = aidokuChapterOfLink(url);

    final pages = await s.getPageList(manga, chapter);
    final defaultHeaders = getHeaders();

    final pageUrls = await Future.wait(
      pages.map((p) async {
        final content = p.content;
        if (content is aidoku.PageContentUrl) {
          String finalUrl = content.url;
          final pageHeaders = Map<String, String>.from(defaultHeaders);
          if (s.features.providesImageRequests) {
            try {
              final imgReq = await s.getImageRequest(
                content.url,
                context: content.context,
              );
              if (imgReq != null) {
                if (imgReq.url.isNotEmpty) finalUrl = imgReq.url;
                pageHeaders.addAll(imgReq.headers);
              }
            } catch (_) {}
          }
          return PageUrl(finalUrl, headers: pageHeaders);
        }
        final kind = switch (content) {
          aidoku.PageContentImage() => 'image',
          aidoku.PageContentZipFile() => 'zip',
          _ => 'text',
        };
        throw localizedMessage(
          (l10n) => l10n.source_pages_not_pictures(source.name ?? '', kind),
        );
      }),
    );

    return pageUrls;
  }

  @override
  Future<List<Danmaku>> getDanmaku(String url) async => const [];

  @override
  Future<List<Video>> getVideoList(String url) async {
    return [];
  }

  @override
  Future<String> getHtmlContent(String name, String url) async {
    final s = await _ensureInitialized();
    final manga = aidokuTitleOfLink(url);
    final chapter = aidokuChapterOfLink(url, title: name);

    final pages = await s.getPageList(manga, chapter);
    final buffer = StringBuffer();

    for (final p in pages) {
      final content = p.content;
      if (content is aidoku.PageContentText) {
        final text = content.text;
        if (text.contains('<p>') ||
            text.contains('<div>') ||
            text.contains('<article>')) {
          buffer.writeln(text);
        } else {
          final lines = text.split('\n');
          for (final line in lines) {
            final trimmed = line.trim();
            if (trimmed.isNotEmpty) {
              buffer.writeln('<p>${_htmlEscape.convert(trimmed)}</p>');
            }
          }
        }
      }
    }

    return buffer.toString();
  }

  @override
  Future<String> cleanHtmlContent(String html) async {
    return html;
  }

  @override
  m_filter.FilterList getFilterList() {
    List<aidoku.Filter> filters =
        _cachedFilters ?? _aidokuSource?.getSearchFiltersSync() ?? [];
    if (filters.isEmpty) filters = _package.filters;
    if (filters.isEmpty &&
        source.filterList != null &&
        source.filterList!.isNotEmpty) {
      try {
        return m_filter.FilterList.fromJson(jsonDecode(source.filterList!));
      } catch (_) {}
    }
    return appFiltersOf(filters);
  }

  @override
  List<SourcePreference> getSourcePreferences() {
    var s = _aidokuSource;
    List<aidoku.Setting> settings = s?.getSettingsSync() ?? [];
    String sourceKey = s?.settingsKey ?? '';

    if (settings.isEmpty) {
      final fromPackage = _package.settings;
      settings = fromPackage.settings;
      sourceKey = fromPackage.key ?? sourceKey;
    }

    if (settings.isEmpty) return [];
    return aidokuPreferences(settings, sourceKey, source.id);
  }
}
