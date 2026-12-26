import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/release_plan.dart';
import 'package:mangayomi/modules/widgets/next_release_line.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';
import '../../support/test_db.dart';

void main() {
  late Isar db;
  setUp(() async => db = await openTestDb());

  testWidgets('says the day and the hour the next episode airs', (
    tester,
  ) async {
    final manga = Manga(
      source: 'test',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: '',
      lang: 'en',
      link: '',
      name: 'Frieren',
      status: Status.ongoing,
      description: '',
      sourceId: null,
      itemType: ItemType.anime,
    )..id = 7;
    db.writeTxnSync(() {
      db.mangas.putSync(manga);
      db.chapters.putSync(
        Chapter(mangaId: 7, name: 'Episode 12')..manga.value = manga,
      );
    });
    final now = DateTime.now();

    Future<void> pump(DateTime at) => tester.pumpWidget(
      ProviderScope(
        key: ValueKey(at),
        child: testApp(
          Scaffold(
            body: NextReleaseLine(
              manga: manga
                ..releasePlan = ReleasePlan({
                  at.weekday,
                }, minute: at.hour * 60 + at.minute).encode(),
            ),
          ),
        ),
      ),
    );

    final later = DateTime(now.year, now.month, now.day + 3, 17, 30);
    await pump(later);
    final weekday = DateFormat.EEEE('en').format(later);
    expect(find.textContaining('Episode 13 airs $weekday, 5:30'), findsOne);

    await pump(DateTime(now.year, now.month, now.day + 1, 9, 5));
    expect(find.textContaining('Episode 13 airs tomorrow, 9:05'), findsOne);
  });
}
