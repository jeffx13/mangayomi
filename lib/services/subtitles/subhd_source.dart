import 'package:html/dom.dart';
import 'package:html/parser.dart' as html;
import 'package:mangayomi/services/danmaku/danmaku_names.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/subtitles/subtitle_names.dart';
import 'package:mangayomi/services/subtitles/subtitle_source.dart';

/// SubHD, whose subtitles are mostly Chinese and often in two languages. Its
/// search answers anyone; a file is had on its page, once the person there has
/// passed its check.
class SubhdSource extends SubtitleSource {
  SubhdSource(this.net);
  final ServiceNet net;

  /// The same site: some networks reach only one of them.
  static const _hosts = ['subhd.tv', 'subhd.me', 'subhd.one'];
  static var _host = _hosts.first;

  @override
  SubtitleSourceId get id => SubtitleSourceId.subhd;

  Future<List<SubtitleHit>> _search(String words, SubtitleAsk ask) async {
    Future<List<SubtitleHit>> from(String host) async {
      final page = Uri(
        scheme: 'https',
        host: host,
        pathSegments: ['search', words],
      );
      final text = await net.text(page, within: const Duration(seconds: 6));
      return [
        for (final row in html.parse(text).querySelectorAll('.view-text'))
          ?_hit(row, page, ask),
      ];
    }

    try {
      return await from(_host);
    } on ServiceFailure catch (failure) {
      if (!failure.unreached) rethrow;
      final next = _hosts[(_hosts.indexOf(_host) + 1) % _hosts.length];
      final found = await from(next);
      _host = next;
      return found;
    }
  }

  SubtitleHit? _hit(Element name, Uri page, SubtitleAsk ask) {
    final row = name.parent!;
    final link = name.querySelector('a')?.attributes['href'];
    final show = row.querySelector('a.align-middle')?.text.trim() ?? '';
    if (link == null) return null;
    final title = name.text.trim();
    // Only a later season is named as one.
    final season = seasonIn(show).$1 ?? 1;
    final (said, _) = numbersIn(title);
    final wanted = ask.episode.film ? null : ask.episode.season;
    // A pack of several seasons stands under the first.
    if (wanted != null &&
        season != wanted &&
        !seasonsIn(title).contains(wanted) &&
        said != wanted) {
      return null;
    }
    final tags = [
      for (final tag in row.querySelectorAll('.text-truncate span'))
        tag.text.trim(),
    ];
    final languages = [
      for (final wanted in ask.languages)
        if (tags.any((tag) => languageOfLabel(tag) == wanted)) wanted,
    ];
    if (languages.isEmpty) return null;
    // One in two languages counts as Chinese, as elsewhere.
    final language = tags.contains('双语')
        ? languages.firstWhere(
            (language) => language.startsWith('zh'),
            orElse: () => languages.first,
          )
        : languages.first;
    final about = row.querySelectorAll('.align-text-top.me-3');
    return SubtitleHit(
      source: id,
      language: language,
      name: title,
      url: page.resolve(link),
      onPage: true,
      // How the file came to be stands first.
      note: tags.skip(1).where((tag) => !_votes.hasMatch(tag)).join(' '),
      downloads: about.length > 1 ? int.tryParse(about[1].text.trim()) : null,
    );
  }

  static final _votes = RegExp(r'^\d*$');

  @override
  Future<List<SubtitleHit>> find(SubtitleAsk ask) async {
    final q = ask.episode;
    final ids = await ask.ids;
    String two(int n) => '$n'.padLeft(2, '0');
    final latin = ids.names.where((n) => !isChineseName(n)).firstOrNull;
    final chinese = ids.chinese ?? ids.names.where(isChineseName).firstOrNull;
    final (_, plain) = seasonIn(chinese ?? '');
    final asked = {
      if (latin != null && !q.film && q.episode != null)
        '${seasonIn(latin).$2} S${two(q.season)}E${two(q.episode!)}',
      if (plain.isNotEmpty)
        q.film || q.season == 1 ? plain : '$plain 第${q.season}季',
      ?ids.imdb ?? (plain.isEmpty ? latin : null),
    };
    final all = await Future.wait([
      for (final words in asked)
        _search(words, ask).then<Object>((v) => v, onError: (Object e) => e),
    ]);
    final found = all.whereType<List<SubtitleHit>>().toList();
    if (found.isEmpty) throw all.first;
    return {for (final hit in found.expand((hits) => hits)) hit.url.path: hit}
        .values
        .toList();
  }

  /// On a hit's page: goes on to where the file is had, shows the check there,
  /// and `give`s the address the site answers with once it was passed.
  static const script = r'''
const ask = window.fetch;
window.fetch = async (...args) => {
  const answer = await ask(...args);
  if (String(args[0]?.url ?? args[0]).includes('/api/sub/down')) {
    answer.clone().json().then((said) => {
      if (said.success && said.url) give(new URL(said.url, location.href).href);
    }).catch(() => {});
  }
  return answer;
};
addEventListener('load', async () => {
  const first = document.querySelector('.subtitle-prepare-download');
  if (first) {
    const answer = await ask('/api/sub/prepare-download', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ sid: first.dataset.sid }),
    });
    const said = await answer.json();
    if (said.success && said.url) location.replace(said.url);
    return;
  }
  const button = document.querySelector('.download-submit');
  if (!button) return;
  const show = () => button.scrollIntoView({ block: 'center' });
  if (!button.disabled) return button.click();
  show();
  new MutationObserver((_, seen) => {
    if (button.disabled) return show();
    seen.disconnect();
    button.click();
  }).observe(button, { attributes: true, attributeFilter: ['disabled'] });
});
''';
}
