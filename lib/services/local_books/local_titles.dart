import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:mangayomi/services/local_books/local_page_rules.dart';

/// Whether [source] is the on-device Local source.
bool isLocalSource(Source source) =>
    source.name == 'local' && source.lang == '';

/// Every saved local title of an item type, whatever folder it is in.
final localTitlesProvider = StreamProvider.autoDispose
    .family<List<Manga>, ItemType>(
      (ref, type) => mangaRepository.watchLocalByItemType(type),
    );

/// How a folder is named on screen: the app's own as On this device.
String folderLabel(AppLocalizations l10n, String name) =>
    name == 'local' ? l10n.on_this_device : name;

/// The names of the folders set up here, the app's own first.
final localFolderNamesProvider = Provider.autoDispose<List<String>>(
  (ref) => [
    'local',
    for (final f in ref.watch(localFoldersStateProvider)) f.name ?? '',
  ],
);

/// The titles the Local page lists for [type]: those in the folders set up
/// here that the last scans did not find missing.
final localListedProvider = Provider.autoDispose
    .family<AsyncValue<List<Manga>>, ItemType>((ref, type) {
      final folders = ref.watch(localFolderNamesProvider).toSet();
      final report = ref.watch(localScanReportStateProvider);
      final leaving = {...report.missingIds, ...report.unlistedIds};
      return ref
          .watch(localTitlesProvider(type))
          .whenData(
            (rows) => [
              for (final m in rows)
                if (listedOnLocalPage(
                  id: m.id!,
                  link: m.link ?? '',
                  folders: folders,
                  leaving: leaving,
                ))
                  m,
            ],
          );
    });
