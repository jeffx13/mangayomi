import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/book_reader/book_phone.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/modules/browse/extension/widgets/update_extension.dart';
import 'package:mangayomi/services/chapter_cache.dart';
import 'package:mangayomi/services/extension_update.dart';
import 'package:mangayomi/utils/utils.dart' show getSource;

class BookWebSource {
  BookWebSource(this.book, this.phone, this.context, this.ref);

  final OpenBook book;
  final BookPhone phone;
  final BuildContext context;
  final WidgetRef ref;

  Source? get _source {
    final manga = book.manga;
    return getSource(
      manga.lang!,
      manga.source!,
      manga.sourceId,
      installedOnly: true,
    );
  }

  Source? get outdated {
    if (!book.web) return null;
    final source = _source;
    return source != null && hasUpdate(source) ? source : null;
  }

  Future<bool> update() async {
    final source = outdated;
    if (source == null) return false;
    var updated = false;
    await phone.coveredBy(
      updateSource(context, ref, source).then((done) => updated = done),
    );
    return updated && context.mounted;
  }

  /// To pass a site check or sign in before retrying.
  Future<bool> open(Chapter row) async {
    final source = _source;
    if (source == null || row.url == null) return false;
    final url = row.url!.startsWith('/')
        ? '${source.baseUrl}/${row.url!}'
        : row.url!;
    await phone.coveredBy(
      context.push(
        '/mangawebview',
        extra: {
          'url': url,
          'sourceId': source.id.toString(),
          'title': row.name ?? '',
        },
      ),
    );
    // What was kept may be the page shown to a stranger.
    await ChapterCache().removeText(row);
    return context.mounted;
  }
}
