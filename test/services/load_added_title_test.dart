import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/update_manga_detail_providers.dart';

void main() {
  test('added titles load two at a time, a failure holding up none', () async {
    final asked = <int, Completer<void>>{};
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        updateMangaDetailProvider.overrideWith((ref, argument) {
          expect(argument.showToast, isFalse);
          return (asked[argument.mangaId!] = Completer<void>()).future;
        }),
      ],
    );
    addTearDown(container.dispose);

    final loading = [
      for (final id in [1, 2, 3]) loadAddedTitle(container, id),
    ];
    await pumpEventQueue();
    expect(asked.keys, [1, 2]);

    asked[1]!.completeError(Exception('offline'));
    await pumpEventQueue();
    expect(asked.keys, [1, 2, 3]);

    asked[2]!.complete();
    asked[3]!.complete();
    await Future.wait(loading);
  });

  test('the wait for one ends with its own load', () async {
    final asked = <int, Completer<void>>{};
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        updateMangaDetailProvider.overrideWith(
          (ref, argument) =>
              (asked[argument.mangaId!] = Completer<void>()).future,
        ),
      ],
    );
    addTearDown(container.dispose);

    final loaded = <int>[];
    for (final id in [4, 5, 6]) {
      unawaited(loadAddedTitle(container, id).then((_) => loaded.add(id)));
    }
    await pumpEventQueue();
    asked[5]!.complete();
    await pumpEventQueue();
    expect(loaded, [5]);
    asked[4]!.complete();
    asked[6]!.complete();
    await pumpEventQueue();
    expect(loaded, [5, 4, 6]);
  });
}
