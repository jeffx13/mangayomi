import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/downloads/providers/download_provider.dart';
import 'package:mangayomi/modules/downloads/providers/download_queue.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/download_manager/download_limits.dart';

import '../../support/test_db.dart';

void main() {
  late Isar database;

  setUp(() async {
    database = await openTestDb();
  });

  test('the hours may run over midnight', () {
    final settings = Settings()
      ..downloadAtHoursOnly = true
      ..downloadHoursFrom = 23 * 60
      ..downloadHoursTo = 6 * 60;
    expect(withinDownloadHours(settings, DateTime(2030, 1, 1, 23, 30)), isTrue);
    expect(withinDownloadHours(settings, DateTime(2030, 1, 1, 5, 59)), isTrue);
    expect(withinDownloadHours(settings, DateTime(2030, 1, 1, 12)), isFalse);
    expect(
      nextDownloadHour(settings, DateTime(2030, 1, 1, 12)),
      DateTime(2030, 1, 1, 23),
    );
  });

  test('outside the hours only what was asked for starts', () async {
    final now = DateTime.now();
    final minute = now.hour * 60 + now.minute;
    database.writeTxnSync(() {
      database.settings.putSync(
        Settings()
          ..downloadAtHoursOnly = true
          ..downloadHoursFrom = (minute + 60) % 1440
          ..downloadHoursTo = (minute + 120) % 1440,
      );
      database.chapters.putAllSync([
        for (var i = 1; i <= 3; i++)
          Chapter(id: i, mangaId: i, name: 'Episode $i'),
      ]);
    });
    final chapters = database.chapters.where().findAllSync();
    await downloadRepository.enqueueAll(chapters, byItself: true);
    await downloadRepository.enqueue(chapters[1], byItself: false);
    final made = <int>[];
    final container = ProviderContainer(
      overrides: [
        downloadChapterProvider.overrideWith((ref, argument) async {
          made.add(argument.chapter.id!);
          DownloadGate.instance.giveUp(argument.chapter.id!);
        }),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(() => releaseDownloadLimits(container));

    await container.read(processDownloadsProvider.future);
    await pumpEventQueue();
    expect(made, [2]);
    expect(downloadHold.value, DownloadHold.hours);
  });

  test('asked for by hand, what waits no longer does', () async {
    database.writeTxnSync(() {
      database.settings.putSync(Settings());
      database.chapters.putSync(Chapter(id: 1, mangaId: 1, name: 'One'));
    });
    final chapters = database.chapters.where().findAllSync();
    await downloadRepository.enqueueAll(chapters, byItself: true);
    final container = ProviderContainer(
      overrides: [
        downloadChapterProvider.overrideWith((ref, argument) async {}),
        processDownloadsProvider.overrideWith((ref) async {}),
      ],
    );
    addTearDown(container.dispose);

    expect(await queueDownloads(container, chapters), hasLength(1));
    expect(downloadRepository.getById(1)!.byItself, isFalse);
  });
}
