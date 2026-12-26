import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/utils/chapter_order.dart';

extension ChapterSortLabels on ChapterSortBy {
  String label(AppLocalizations l10n) => switch (this) {
    ChapterSortBy.order => l10n.sort_in_order,
    ChapterSortBy.date => l10n.sort_by_date,
    ChapterSortBy.name => l10n.by_name,
    ChapterSortBy.group => l10n.sort_by_group,
  };

  String direction(AppLocalizations l10n, {required bool ascending}) =>
      switch (this) {
        ChapterSortBy.order =>
          ascending ? l10n.sort_first_to_last : l10n.sort_last_to_first,
        ChapterSortBy.date =>
          ascending ? l10n.sort_oldest_first : l10n.sort_newest_first,
        ChapterSortBy.name ||
        ChapterSortBy.group => ascending ? l10n.sort_a_to_z : l10n.sort_z_to_a,
      };
}
