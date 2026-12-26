import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/own_dictionaries.dart';
import 'package:mangayomi/modules/lookup/word_ranks.dart';
import 'package:mangayomi/utils/log/logger.dart';

const _steps = [500, 1000, 2000, 3000, 5000, 7000, 10000, 15000, 20000];

/// The step [rank] lies within; null for a word rarer than the last.
int? rankStep(int rank) => _steps.where((step) => rank <= step).firstOrNull;

/// The languages whose words can be told how common they are.
const rankedGroups = ['en', 'zh'];

/// The step of [word] among the words of its language: by the app's own list,
/// else by the reader's dictionaries that bring one. Null where neither knows
/// it or it is switched off.
Future<int?> howCommon(String word, String lang, BookReaderOptions o) async {
  final group = dictionaryGroup(lang, word);
  if (!rankedGroups.contains(group) || o.ranksOff.contains(group)) return null;
  try {
    var rank = (await WordRanks.of(group)).rankOf(word);
    if (rank == null) {
      for (final id in dictionaryList(o, group)) {
        if (!dictionaryOn(o, group, id) ||
            ownDictionaries.byId(id)?.ranks != true) {
          continue;
        }
        rank = (await ownDictionaries.reader(id))?.rankOf(word);
        if (rank != null) break;
      }
    }
    return rank == null ? null : rankStep(rank);
  } catch (e) {
    AppLogger.log('[lookup] how common: $e');
    return null;
  }
}
