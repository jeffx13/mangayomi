import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/repositories/settings_repository.dart';

import '../../../support/test_db.dart';

void main() {
  setUp(openTestDb);

  test('the fit chosen in one episode is the next one\'s', () async {
    final first = ProviderContainer();
    expect(first.read(playerVideoFitStateProvider), BoxFit.contain);
    first.read(playerVideoFitStateProvider.notifier).set(BoxFit.cover);
    // set() queues its write; this waits for it.
    await settingsRepository.transaction(() {});
    first.dispose();

    final next = ProviderContainer();
    addTearDown(next.dispose);
    expect(next.read(playerVideoFitStateProvider), BoxFit.cover);
  });

  test('an unknown fit falls back to contain', () {
    isar.writeTxnSync(
      () => isar.settings.putSync(
        isar.settings.getSync(227)!..playerVideoFit = 'stretched',
      ),
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(playerVideoFitStateProvider), BoxFit.contain);
  });

  test('subtitles are on by default and can be turned off', () async {
    final first = ProviderContainer();
    expect(first.read(subtitlesOnByDefaultStateProvider), isTrue);
    first.read(subtitlesOnByDefaultStateProvider.notifier).set(false);
    // set() queues its write; this waits for it.
    await settingsRepository.transaction(() {});
    first.dispose();

    final next = ProviderContainer();
    addTearDown(next.dispose);
    expect(next.read(subtitlesOnByDefaultStateProvider), isFalse);
  });
}
