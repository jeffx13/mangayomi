// OpenRouter's public list of models and Arena's of the votes on them, kept on
// this device.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/modules/lookup/lookup_http.dart';
import 'package:mangayomi/modules/lookup/model_ratings.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path_provider/path_provider.dart';

/// Neither needs a key.
@visibleForTesting
Uri modelListUrl = Uri.parse('https://openrouter.ai/api/v1/models');

@visibleForTesting
Uri modelVotesUrl = Uri.https('datasets-server.huggingface.co', '/filter', {
  'dataset': 'lmarena-ai/leaderboard-dataset',
  'config': 'text_style_control',
  'split': 'latest',
  'where': '"category"=\'overall\'',
});

const _fresh = Duration(days: 7);

/// The most rows a request for votes brings.
const _page = 100;

/// Reads what is kept into [modelRatings]; with [refresh] asks for either list
/// anew when that is over a week old. Without it, or offline, nothing changes.
Future<void> loadModelRatings({bool refresh = false}) async {
  try {
    final folder = (await getApplicationSupportDirectory()).path;
    final models = File('$folder/openrouter_models.json');
    final votes = File('$folder/arena_votes.json');
    void read() => modelRatings = ModelRatings(_kept(models), _kept(votes));
    if (modelRatings.isEmpty) read();
    if (!refresh) return;
    final renewed = await Future.wait([
      _renew(models, () async => modelRatingsExtract(await _get(modelListUrl))),
      _renew(votes, _askVotes),
    ]);
    if (renewed.contains(true)) read();
  } catch (e) {
    AppLogger.log('model ratings: $e', logLevel: LogLevel.warning);
  }
}

// Not awaited: the files are small.
List<Object?> _kept(File file) => file.existsSync()
    ? jsonDecode(file.readAsStringSync()) as List<Object?>
    : const [];

Future<bool> _renew(File file, Future<List<Object?>> Function() ask) async {
  if (file.existsSync() &&
      DateTime.now().difference(file.lastModifiedSync()) < _fresh) {
    return false;
  }
  try {
    final list = await ask();
    if (list.isEmpty) return false;
    file.writeAsStringSync(jsonEncode(list));
    return true;
  } catch (e) {
    AppLogger.log('model ratings: $e', logLevel: LogLevel.warning);
    return false;
  }
}

Future<List<Object?>> _askVotes() async {
  final votes = <Object?>[];
  for (var from = 0, all = 1; from < all; from += _page) {
    final page = await _get(
      modelVotesUrl.replace(
        queryParameters: {
          ...modelVotesUrl.queryParameters,
          'offset': '$from',
          'length': '$_page',
        },
      ),
    );
    votes.addAll(modelVotesExtract(page));
    if (page case {'num_rows_total': final int rows}) all = rows;
  }
  return votes;
}

Future<Object?> _get(Uri url) async {
  final answer = await lookupClient
      .get(url)
      .timeout(const Duration(seconds: 20));
  if (answer.statusCode != 200) {
    throw LookupStatusException(answer.statusCode, url.host);
  }
  return jsonDecode(utf8.decode(answer.bodyBytes));
}
