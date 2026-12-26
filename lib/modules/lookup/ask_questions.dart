import 'package:mangayomi/modules/lookup/ask_conversation.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';

/// [id] is what the options keep: the kind's name, or `own:` and the question.
class AskOffer {
  const AskOffer(this.id);
  AskOffer.own(String question) : id = 'own:${question.trim()}';

  final String id;

  AskKind? get kind => _kinds[id];
  String get own => id.startsWith('own:') ? id.substring(4) : '';

  static final _kinds = {
    for (final kind in AskKind.values)
      // Asked first, by itself or by a button of its own.
      if (kind != AskKind.meaning) kind.name: kind,
  };

  @override
  bool operator ==(Object other) => other is AskOffer && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// In the reader's order; those the app has gained since come last.
List<AskOffer> askOffers(BookReaderOptions o) => [
  for (final id in {...o.askQuestions, ...AskOffer._kinds.keys})
    if (AskOffer(id) case final offer
        when offer.kind != null || offer.own.isNotEmpty)
      offer,
];

List<AskOffer> askOffersOn(BookReaderOptions o) => [
  for (final offer in askOffers(o))
    if (!o.askQuestionsOff.contains(offer.id)) offer,
];
