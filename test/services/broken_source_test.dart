import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/services/get_filter_list.dart';
import 'package:mangayomi/services/get_source_preference.dart';
import 'package:mangayomi/services/supports_latest.dart';

import '../support/test_db.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // A source whose code will not run: empty, as when half installed.
  Source broken() => Source(
    id: 4242,
    name: 'Broken',
    lang: 'en',
    baseUrl: 'https://broken.test',
    sourceCode: '',
  );

  test('a source whose code will not run has no filters or settings', () {
    expect(getFilterList(source: broken()), isEmpty);
    expect(getSourcePreference(source: broken()), isEmpty);
  });

  test('nor Latest, rather than an error where its tabs go', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(supportsLatestProvider(source: broken())), isFalse);
  });

  test("a script's missing Latest is kept for Browse's list", () async {
    final db = await openTestDb();
    final source = Source(
      id: 7,
      name: 'Popular only',
      lang: 'en',
      baseUrl: 'https://popular.test',
      sourceCode: '''
        class DefaultExtension extends MProvider {
          get supportsLatest() { return false; }
        }
      ''',
    )..sourceCodeLanguage = SourceCodeLanguage.javascript;
    db.writeTxnSync(() => db.sources.putSync(source));
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(supportsLatestProvider(source: source)), isFalse);
    await dbWriteQueue.run(() {});

    expect(db.sources.getSync(7)!.supportLatest, isFalse);

    // Edited to have one: the list shows it again.
    final edited = db.sources.getSync(7)!
      ..sourceCode = source.sourceCode!.replaceFirst('false', 'true');
    db.writeTxnSync(() => db.sources.putSync(edited));
    expect(container.read(supportsLatestProvider(source: edited)), isTrue);
    await dbWriteQueue.run(() {});

    expect(db.sources.getSync(7)!.supportLatest, isNull);
  });
}
