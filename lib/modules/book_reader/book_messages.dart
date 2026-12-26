import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/modules/book_reader/book_contents_panel.dart';

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/book_reader/book_curl.dart';
import 'package:mangayomi/modules/book_reader/book_links.dart';
import 'package:mangayomi/modules/book_reader/book_place.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/book_reading.dart';
import 'package:mangayomi/modules/lookup/book_extras.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_lock.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:url_launcher/url_launcher.dart';

class BookMessages {
  BookMessages(this.reading);

  final BookReading reading;

  BuildContext get _context => reading.context;

  /// The return value is the page's reply.
  Future<Object?> handle(List<dynamic> args) async {
    if (args.isEmpty || args.first is! Map || !_context.mounted) return null;
    final m = Map<String, dynamic>.from(args.first as Map);
    final BookReading(
      :book,
      :page,
      :load,
      :keeper,
      :chrome,
      :moves,
      :voice,
      :auto,
      :lookups,
      :notes,
      :curl,
      :ref,
    ) = reading;
    // The curl pictures the page again; the app's bars are not in it.
    final changed = switch (m['type']) {
      'annotation' || 'searchResults' => CurlChange.page,
      'menu' || 'footnote' || 'lookup' || 'lookupClose' => CurlChange.shown,
      'pinch' when m['on'] != true => CurlChange.shown,
      'changed' => CurlChange.values.asNameMap()[m['what']] ?? CurlChange.page,
      _ => null,
    };
    if (changed != null) curl.currentState?.changed(changed);
    switch (m['type']) {
      case 'curl':
        curl.currentState?.onMessage(m);
      case 'grab':
        return page.grab(_context);
      case 'ready':
        load.stopWaiting();
        reading.pageReset();
        unawaited(reading.feed.open());
      case 'opened':
        reading.opened(m);
      case 'ticks':
        book.info?.ticks = ticksIn(m);
        reading.changed();
      case 'failed':
        load.pageFailed('${m['message']}');
      case 'relocate':
        page.held != null ? page.held!.add(m) : reading.relocated(m);
      case 'update':
        unawaited(reading.updateSource());
      case 'chrome':
        // A tap brings the control back before it brings the bars.
        if (auto.on && !auto.control && !chrome.bars) {
          auto.showControl();
        } else {
          chrome.toggle();
        }
      case 'autoScroll':
        auto.stop();
      case 'locked':
        readerLock.showPadlock();
      case 'menu' || 'edgeTap':
        chrome.hide();
      case 'pinch':
        chrome.pinch(on: m['on'] == true);
      case 'footnote':
        chrome.footnoteOpen(open: m['open'] == true);
      case 'back':
        unawaited(Navigator.maybePop(_context));
      case 'escape':
        _escape();
      case 'end':
        reading.ending.show();
      case 'search':
        chrome.locked
            ? readerLock.showPadlock()
            : reading.openContents(BookPanelTab.search);
      case 'external':
        final uri = Uri.tryParse('${m['href']}');
        if (uri != null && opensOutsideApp(uri)) {
          unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
        }
      case 'jumped':
        // While looking, the way back stays the one to where one reads.
        if (keeper.visit case final visit?) {
          visit.read = 0;
        } else {
          moves.offer({
            'cfi': m['cfi'],
            if (m['page'] != null) 'printPage': '${m['page']}',
          });
        }
        keeper.stoppedAt = null;
      case 'image':
        await _showPicture(m);
      case 'copy':
        await Clipboard.setData(ClipboardData(text: '${m['text']}'));
        if (_context.mounted) {
          botToast(_context.l10n.book_copied, second: 2);
        }
      case 'lookup':
        await lookups.asked(m);
      case 'lookupClose':
        lookups.closed();
      case 'readFrom':
        unawaited(
          voice.readFrom(
            (m['index'] as num?)?.toInt(),
            '${m['before'] ?? ''}',
            '${m['after'] ?? ''}',
          ),
        );
      case 'ttsAway':
        keeper.voiceAway = m['away'] == true;
        reading.changed();
      case 'prefetch':
        lookups.prefetch(m);
      case 'note':
        await notes.edit(Map<String, dynamic>.from(m['annotation'] as Map));
      case 'highlightStyle':
        ref
            .read(bookReaderOptionsProvider.notifier)
            .set(
              (o) => o
                ..highlightColor = '${m['color'] ?? o.highlightColor}'
                ..highlightUnderline = m['underline'] == true,
            );
      case 'annotation':
        final a = Map<String, dynamic>.from(m['annotation'] as Map);
        notes.store(a);
        if (m['op'] == 'delete' && a['kind'] == 'highlight') notes.offerUndo(a);
      case 'searchProgress' ||
          'searchResults' ||
          'searchDone' ||
          'picture' ||
          'pictureProgress' ||
          'picturesDone':
        reading.finds.heard(m);
      case 'translate':
        return reading.translator.answer(m);
      case 'gloss':
        return reading.glosses.answer(m['words'] as List);
      case 'section':
        return book.sectionHtml((m['index'] as num).toInt());
      case 'error':
        AppLogger.log(
          'book reader page: ${m['message']}\n${m['stack'] ?? ''}',
          logLevel: LogLevel.error,
        );
      case 'stall':
        // Also in the device log on iOS, which can be read over USB.
        final line = '[book reader] page busy ${m['ms']} ms after ${m['last']}';
        AppLogger.log(line, logLevel: LogLevel.warning);
        unawaited(lookupChannel<void>('log', line));
    }
    return null;
  }

  /// Escape undoes one thing: the lock, the card, the bars, then the reader.
  void _escape() {
    if (reading.chrome.locked) {
      readerLock.unlock();
      reading.unlocked();
    } else if (reading.lookups.current != null) {
      reading.lookups.close();
    } else if (reading.chrome.bars) {
      reading.chrome.show(bars: false);
    } else {
      _context.pop();
    }
  }

  /// A picture tapped in the page, whole in the viewer.
  Future<void> _showPicture(Map<String, dynamic> m) async {
    final url = m['url'] as String?;
    // A book file's pictures stay inside it.
    final data = url == null
        ? base64Decode('${m['data']}')
        : reading.book.web
        ? await reading.load.picture(url)
        : null;
    if (data == null || !_context.mounted) return;
    showBookImage(
      _context,
      data,
      reading.ref
          .read(bookReaderOptionsProvider)
          .forBook(reading.book.lookKey)
          .colors,
      from: switch (m['at']) {
        {'scale': final num scale, 'x': final num x, 'y': final num y} => (
          center: Offset(x.toDouble(), y.toDouble()),
          scale: scale.toDouble(),
        ),
        _ => null,
      },
    );
  }
}
