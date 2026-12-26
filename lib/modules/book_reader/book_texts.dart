import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/services/get_html_content.dart';
import 'package:mangayomi/services/local_books/epub_structure.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// The last few are kept: the page and the voice ask for the same ones.
class WebTexts {
  WebTexts(this._providers);

  /// The app's own, not the reader's ref: the voice outlives the reader.
  final ProviderContainer _providers;
  final _last = <int, Future<String>>{};

  Future<String> of(Chapter row) {
    final id = row.id!;
    if (_last[id] case final loading?) return loading;
    if (_last.length > 3) _last.remove(_last.keys.first);
    final text = _last[id] = _providers
        .read(getHtmlContentProvider(chapter: row).future)
        .then((content) => content.$1);
    // One that failed is asked for again.
    text.then(
      (_) {},
      onError: (_) {
        _last.remove(id);
      },
    );
    return text;
  }
}

/// Kindle and FB2 text only the page reads, for the voice once it is gone.
class PageTexts {
  PageTexts(this._ask);

  Future<dynamic> Function(int section)? _ask;
  final _kept = <int, String>{};

  Future<String> of(int section) async {
    if (_kept[section] case final text?) return text;
    // Empty: nothing to read. No answer: the page is gone.
    final text = await _ask?.call(section) as String?;
    if (text == null) {
      throw localizedMessage((l10n) => l10n.book_cannot_open_now);
    }
    return _kept[section] = text;
  }

  void close() => _ask = null;
}

/// Throwing, or an unread file's chapters would all be marked read.
Future<String?> epubText(String path, String href) async {
  try {
    return await readEpubEntryTextInIsolate(path, href);
  } catch (e) {
    AppLogger.log('book reader: read aloud: $e', logLevel: LogLevel.warning);
    throw localizedMessage((l10n) => l10n.book_cannot_open_now);
  }
}
