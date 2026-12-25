// Pure Dart, so it runs in VM tests.
import 'dart:math' as math;

import 'package:collection/collection.dart';

typedef _Model = ({
  String vendor,
  bool variant,
  int created,
  double price,
  List<String>? efforts,
});

/// How good a model is: how many of 100 it beats in the blind votes on Arena,
/// or would by its age and price where nobody has voted on it.
typedef ModelRating = ({int score, bool estimated});

/// What of OpenRouter's public list of models the app keeps.
List<Object?> modelRatingsExtract(Object? answer) {
  final data = answer is Map ? answer['data'] : null;
  return [
    for (final m in data is List ? data : const [])
      if (m is Map && m['id'] is String)
        {
          'id': m['id'],
          'canonical_slug': ?m['canonical_slug'],
          'created': ?m['created'],
          if (m['pricing'] case final Map price)
            'pricing': {'completion': price['completion']},
          if (m['reasoning'] case {'supported_efforts': final List efforts})
            'reasoning': {'supported_efforts': efforts},
        },
  ];
}

/// What of a page of Arena's table the app keeps: each model's name, rating
/// and number of votes.
List<Object?> modelVotesExtract(Object? answer) => [
  if (answer case {'rows': final List rows})
    for (final row in rows)
      if (row case {
        'row': {
          'model_name': final String name,
          'rating': final num rating,
          'vote_count': final num votes,
        },
      })
        [name, rating.round(), votes.round()],
];

/// The date or number at a name's end that tells an edition of a model.
final _edition = RegExp(
  r'-(20\d\d-\d\d-\d\d|20\d{6}|(0[1-9]|1[0-2])-20\d\d|2[3-9](0[1-9]|1[0-2])|'
  r'(0[1-9]|1[0-2])([0-2]\d|3[01])|00\d)$',
);

/// A model's name as every service writes it: without who made it, ":free",
/// "-latest" and what stands in brackets, and with 5-5 as 5.5.
String _name(String name, {bool edition = true}) {
  var n = name
      .replaceAll(RegExp(r'\([^)]*\)'), '')
      .trim()
      .toLowerCase()
      .replaceFirst('~', '')
      .split('/')
      .last
      .replaceAll(RegExp('[ _]+'), '-');
  n = n.replaceFirst(
    RegExp(r':(free|latest|batch|tee|extended|thinking)$'),
    '',
  );
  n = n.replaceFirst(RegExp(r'-latest$'), '');
  if (!edition) n = n.replaceFirst(_edition, '');
  // Not "3-8b", a third version with eight billion weights.
  return n.replaceAll(RegExp(r'(?<=\d)-(?=\d{1,2}(-|$))'), '.');
}

/// [_name] without the words for how a service offers the model.
String _core(String name) => _name(name, edition: false).replaceAll(
  RegExp(
    r'^meta-|-(preview|instruct|it|chat|exp|thinking|reasoning|instant|versatile)(?=-|$)',
  ),
  '',
);

/// The billions of weights a model's name tells.
double? _size(String name) => double.tryParse(
  RegExp(r'(?<![a-z0-9.])(\d+(?:\.\d+)?)b(?![a-z])')
          .firstMatch(name.toLowerCase())?[1] ??
      '',
);

String _vendor(String id) => id.contains('/')
    ? id.substring(0, id.indexOf('/')).replaceFirst('~', '').toLowerCase()
    : '';

class ModelRatings {
  /// [models] are [modelRatingsExtract]'s, [votes] [modelVotesExtract]'s.
  ModelRatings([
    List<Object?> models = const [],
    List<Object?> votes = const [],
  ]) {
    for (final vote in votes) {
      if (vote case [final String name, final num rating, final num count]) {
        if (_size(name) case final size?) {
          _sized.add((size: size, rating: rating.toDouble()));
        }
        // Asked with more thought it is listed again: the best known counts.
        for (final (table, key) in [
          (_voted, _name(name, edition: false)),
          (_alike, _core(name)),
        ]) {
          if (count > (table[key]?.votes ?? -1)) {
            table[key] = (rating: rating.toDouble(), votes: count);
          }
        }
      }
    }
    _ladder = [for (final v in _voted.values) v.rating]..sort();
    final points = <({double days, double price, double rating})>[];
    for (final m in models.whereType<Map>()) {
      final id = '${m['id']}';
      final slug = m['canonical_slug'];
      final created = m['created'];
      final price = switch (m['pricing']) {
        {'completion': final Object p} => double.tryParse('$p') ?? 0.0,
        _ => 0.0,
      };
      final model = (
        vendor: _vendor(id),
        variant: id.startsWith('~') || id.contains(':'),
        created: created is num ? created.toInt() : 0,
        price: price,
        efforts: switch (m['reasoning']) {
          {'supported_efforts': final List e} when e.isNotEmpty => [
            for (final effort in e) '$effort',
          ],
          _ => null,
        },
      );
      for (final name in {_name(id), if (slug is String) _name(slug)}) {
        (_named[name] ??= []).add(model);
      }
      final rating = _ratingOf(id);
      if (rating != null && price > 0 && model.created > 0) {
        points.add((
          days: model.created / 86400,
          price: math.log(price),
          rating: rating,
        ));
      }
    }
    _fit = _leastSquares(points);
  }

  /// By name, and by what is left of it where a service words it otherwise.
  final _voted = <String, ({double rating, num votes})>{};
  final _alike = <String, ({double rating, num votes})>{};

  final _sized = <({double size, double rating})>[];

  /// All ratings, the lowest first.
  late final List<double> _ladder;

  final _named = <String, List<_Model>>{};

  /// Of the rating by age in days and the price's logarithm.
  List<double>? _fit;

  bool get isEmpty => _named.isEmpty && _voted.isEmpty;

  double? _ratingOf(String model) =>
      (_voted[_name(model, edition: false)] ?? _alike[_core(model)])?.rating;

  /// None where the name fits no model, or models of two makers.
  _Model? _find(String model) {
    final vendor = _vendor(model);
    for (final name in [_name(model), _name(model, edition: false)]) {
      var found = _named[name];
      if (found == null) continue;
      final own = [...found.where((m) => m.vendor == vendor)];
      if (own.isNotEmpty) found = own;
      if (found.any((m) => m.vendor != found!.first.vendor)) return null;
      return found.where((m) => !m.variant).firstOrNull ?? found.first;
    }
    return null;
  }

  final _rated = <String, ModelRating?>{};

  ModelRating? rate(String model) =>
      _rated.putIfAbsent(model, () => _rate(model));

  ModelRating? _rate(String model) {
    if (_ladder.isEmpty) return null;
    int beats(double rating) =>
        (100 * lowerBound(_ladder, rating) / _ladder.length).round();
    if (_ratingOf(model) case final rating?) {
      return (score: beats(rating), estimated: false);
    }
    final m = _find(model);
    final fit = _fit;
    if (m == null || fit == null || m.price <= 0 || m.created <= 0) return null;
    var rating =
        fit[0] + fit[1] * m.created / 86400 + fit[2] * math.log(m.price);
    // Age and price don't tell a small model: it is no better than the best of
    // up to twice its size.
    if (_size(model) case final size?) {
      final like = [
        for (final v in _sized)
          if (v.size <= size * 2) v.rating,
      ];
      if (like.isNotEmpty) rating = math.min(rating, like.max);
    }
    return (score: beats(rating), estimated: true);
  }

  /// The reasoning efforts the model takes, where the list says.
  List<String>? efforts(String model) => _find(model)?.efforts;
}

/// [a, days, price] with the least squares of what is left over.
List<double>? _leastSquares(
  List<({double days, double price, double rating})> points,
) {
  if (points.length < 3) return null;
  final mean = points.fold(0.0, (sum, p) => sum + p.days) / points.length;
  final rows = List.generate(3, (_) => List.filled(4, 0.0));
  for (final p in points) {
    final x = [1.0, p.days - mean, p.price];
    for (var i = 0; i < 3; i++) {
      for (var j = 0; j < 3; j++) {
        rows[i][j] += x[i] * x[j];
      }
      rows[i][3] += x[i] * p.rating;
    }
  }
  for (var i = 0; i < 3; i++) {
    if (rows[i][i].abs() < 1e-9) return null;
    for (var k = 0; k < 3; k++) {
      if (k == i) continue;
      final f = rows[k][i] / rows[i][i];
      for (var j = i; j < 4; j++) {
        rows[k][j] -= f * rows[i][j];
      }
    }
  }
  final [a, b, c] = [for (var i = 0; i < 3; i++) rows[i][3] / rows[i][i]];
  return [a - b * mean, b, c];
}

/// As last read; empty until then.
ModelRatings modelRatings = ModelRatings();
