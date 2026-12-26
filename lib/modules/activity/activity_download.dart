import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/downloads/providers/download_queue.dart';
import 'package:mangayomi/providers/installed_sources_provider.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Queues those of [chapters] whose source is installed to be asked.
void downloadFromSources(
  BuildContext context,
  WidgetRef ref,
  List<Chapter> chapters,
) {
  final sources =
      ref.read(installedSourcesProvider).asData?.value ?? const <Source>[];
  final titles = {
    for (final manga
        in mangaRepository
            .getAllByIds({for (final c in chapters) c.mangaId!}.toList())
            .nonNulls)
      if (hasInstalledSource(sources, manga)) manga.id,
  };
  queueDownloads(ProviderScope.containerOf(context, listen: false), [
    for (final c in chapters)
      if (titles.contains(c.mangaId)) c,
  ]);
}
