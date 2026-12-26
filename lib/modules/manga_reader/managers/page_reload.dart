import 'dart:io';
import 'dart:ui' as ui;

import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/services/archive_reader/providers/archive_reader_providers.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/services/source_workers.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/utils/utils.dart';

/// Drops what is kept of [page], so that its views fetch it anew. A downloaded
/// page's file is replaced by what the source gives now; throws where it
/// can't give it, and leaves the file.
Future<void> loadPageAgain(WidgetRef ref, UChapDataPreload page) async {
  final chapter = page.chapter!;
  final local = page.localImagePath;
  if (local == null) {
    final provider = page.getImageProvider(ref, true);
    if (provider is CustomExtendedNetworkImageProvider) {
      await provider.forget();
    }
    return;
  }
  final own =
      (chapter.archivePath ?? '').isNotEmpty ||
      (chapter.manga.value!.isLocalArchive ?? false);
  // A file of the person's own is only read anew.
  if (!own) await _fetchInto(ref, page, File(local));
  await FileImage(File(local)).evict();
}

Future<void> _fetchInto(WidgetRef ref, UChapDataPreload page, File file) async {
  final chapter = page.chapter!;
  final manga = chapter.manga.value!;
  final source = getSource(
    manga.lang!,
    manga.source!,
    manga.sourceId,
    installedOnly: true,
  );
  if (source == null) throw StateError('The source is not installed');
  final links = await sourceWorkers.getPageList(
    source: source,
    url: chapter.url!,
    proxyServer: ref.read(androidProxyServerStateProvider),
  );
  final count = page.chapterUrlModel?.pageUrls.length;
  if (links.length != count) {
    throw StateError('The source has ${links.length} pages, not $count');
  }
  final link = links[page.index!];
  final bytes = await CustomExtendedNetworkImageProvider(
    link.url.trim(),
    cache: false,
    isPage: true,
    stallLimit: const Duration(seconds: 30), // shiori: as the reader's pages
    headers: {
      ...?link.headers,
      ...ref.read(
        headersProvider(
          source: manga.source!,
          lang: manga.lang!,
          sourceId: manga.sourceId,
        ),
      ),
    },
  ).getNetworkImageData();
  // Only a whole picture takes the file's place.
  final codec = await ui.instantiateImageCodec(bytes!);
  (await codec.getNextFrame()).image.dispose();
  codec.dispose();
  final part = File('${file.path}.part');
  await part.writeAsBytes(bytes, flush: true);
  await part.rename(file.path);
  final archive = (await findDownloadedChapter(chapter))?.archive;
  if (archive != null) {
    await compute(replaceInArchive, (archive.path, page.index!, bytes));
  }
}

/// Puts [bytes] in the place of the picture at [index] of a download's
/// archive.
void replaceInArchive((String, int, Uint8List) job) {
  final (path, index, bytes) = job;
  final input = InputFileStream(path);
  final part = File('$path.part');
  final zip = ZipFileEncoder();
  try {
    final archive = ZipDecoder().decodeStream(input);
    final files = archive.files;
    // Counted as the reader counts them.
    final pictures = [for (final file in picturesIn(archive, path)) file.name];
    zip.create(part.path);
    for (final file in files) {
      final content = file.name == pictures[index] ? bytes : file.content;
      zip.addArchiveFile(
        ArchiveFile.noCompress(file.name, content.length, content),
      );
    }
    zip.closeSync();
  } finally {
    input.closeSync();
  }
  part.renameSync(path);
}
