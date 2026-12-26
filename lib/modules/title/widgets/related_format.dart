import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/services/discovery/related_titles.dart';
import 'package:mangayomi/utils/item_type_localization.dart';

const _acronyms = {'TV', 'OVA', 'OAV', 'CM', 'PV'};

/// What the databases and trackers shout, in words: "Web series" for ONA,
/// "Doujinshi" for what has no word of its own here.
String formatInWords(AppLocalizations l10n, String format) {
  final words = format.toUpperCase().split(RegExp('[_ -]+'));
  return switch (words.join()) {
    'ONA' => l10n.format_ona,
    'MOVIE' => l10n.format_movie,
    'TV' || 'SHOW' || 'ANIME' => l10n.format_tv,
    'SPECIAL' || 'TVSPECIAL' => l10n.format_special,
    'MUSIC' => l10n.format_music,
    'ONESHOT' => l10n.format_one_shot,
    'LIGHTNOVEL' => l10n.format_light_novel,
    'MANGA' => l10n.manga,
    'NOVEL' => l10n.novel,
    '' => format,
    _ => [
      for (final (i, word) in words.indexed)
        _acronyms.contains(word)
            ? word
            : i == 0
            ? word[0] + word.substring(1).toLowerCase()
            : word.toLowerCase(),
    ].join(' '),
  };
}

/// "Manga", "Novel (Spin-off)".
String relatedForm(AppLocalizations l10n, RelatedTitle related) {
  final medium = related.itemType.localized(l10n);
  final format = related.format?.toUpperCase();
  final form =
      format == null ||
          const {'TV', 'MANGA', 'NOVEL', 'LIGHT_NOVEL'}.contains(format)
      ? medium
      : formatInWords(l10n, format);
  final relation = switch (related.relation) {
    'SEQUEL' => l10n.relation_sequel,
    'PREQUEL' => l10n.relation_prequel,
    'PARENT' => l10n.relation_parent,
    'SIDE_STORY' => l10n.relation_side_story,
    'SPIN_OFF' => l10n.relation_spin_off,
    _ => null,
  };
  return relation == null ? form : '$form ($relation)';
}
