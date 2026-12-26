/// animefillerlist.com, which has no API: its pages as a reader is shown them.
library;

import 'dart:convert';
import 'dart:isolate';

import 'package:html/parser.dart' show parse;
import 'package:http/http.dart' as http;
import 'package:mangayomi/utils/constant.dart';

const _shows = 'https://www.animefillerlist.com/shows';
const _limit = Duration(seconds: 20);

/// A show of the site's list.
typedef FillerListing = ({String slug, String name});

/// A show's episodes by number: the [filler] ones, and the [mixed] ones where
/// filler and story share an episode; [count] is the last number listed.
typedef FillerEpisodes = ({
  Set<int> filler,
  Set<int> mixed,
  int count,
  DateTime? lastAired,
});

/// The list of shows, or the page of the show [slug]; null where the site has
/// no such page.
Future<String?> fetchFillerPage([String? slug]) async {
  final response = await http
      .get(
        Uri.parse(slug == null ? _shows : '$_shows/$slug'),
        headers: const {'User-Agent': metadataApiUserAgent},
      )
      .timeout(_limit);
  if (response.statusCode == 404) return null;
  if (response.statusCode != 200) {
    throw http.ClientException(
      'animefillerlist answered ${response.statusCode}',
    );
  }
  return utf8.decode(response.bodyBytes);
}

final _slug = RegExp(r'^/shows/([A-Za-z0-9%_~-]+)$');

List<FillerListing> parseShowList(String html) => [
  for (final link in parse(html).querySelectorAll('#ShowList a'))
    if (_slug.firstMatch(link.attributes['href'] ?? '') case final match?)
      (slug: match[1]!, name: link.text.trim()),
];

/// Null where the page has no episodes.
FillerEpisodes? parseShow(String html) {
  final filler = <int>{};
  final mixed = <int>{};
  var count = 0;
  DateTime? lastAired;
  for (final row in parse(
    html,
  ).querySelectorAll('table.EpisodeList tbody tr')) {
    final number = int.tryParse(
      row.querySelector('.Number')?.text.trim() ?? '',
    );
    if (number == null) continue;
    if (number > count) count = number;
    switch (row.querySelector('.Type')?.text.trim()) {
      case 'Filler':
        filler.add(number);
      case 'Mixed Canon/Filler':
        mixed.add(number);
    }
    final aired = DateTime.tryParse(
      row.querySelector('.Date')?.text.trim() ?? '',
    );
    if (aired != null && (lastAired == null || aired.isAfter(lastAired))) {
      lastAired = aired;
    }
  }
  return count == 0
      ? null
      : (filler: filler, mixed: mixed, count: count, lastAired: lastAired);
}

// Some pages are half a megabyte.
Future<List<FillerListing>> readShowList(String html) =>
    Isolate.run(() => parseShowList(html));

Future<FillerEpisodes?> readShow(String html) =>
    Isolate.run(() => parseShow(html));
