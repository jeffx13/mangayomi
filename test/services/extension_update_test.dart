import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show Response;
import 'package:http/testing.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/extension_preferences_service.dart';
import 'package:mangayomi/services/extension_update.dart';
import 'package:mangayomi/services/fetch_item_sources.dart';
import 'package:mangayomi/services/extension_install.dart';
import 'package:mangayomi/services/fetch_sources_list.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../support/test_db.dart';

final _origin = Repo(name: 'Origin', jsonUrl: 'https://origin.test/index.json');
final _fork = Repo(name: 'Fork', jsonUrl: 'https://fork.test/index.json');
final _other = Repo(name: 'Other', jsonUrl: 'https://other.test/index.json');

Source _installed({
  String version = '1.0.0',
  Repo? repo,
  Repo? updateRepo,
  String? versionLast,
  String code = 'code',
}) => Source(id: 1, version: version, versionLast: versionLast ?? version)
  ..isAdded = true
  ..isLocal = false
  ..sourceCode = code
  ..itemType = ItemType.manga
  ..repo = repo
  ..updateRepo = updateRepo;

ExtensionOffer _offer(Repo repo, String version) =>
    ExtensionOffer(repo, Source(id: 1, version: version));

void main() {
  group('choosing the update', () {
    test('none when nothing is newer', () {
      expect(
        chooseUpdate(_installed(repo: _origin), [
          _offer(_origin, '1.0.0'),
          _offer(_fork, '0.9.0'),
        ]),
        isNull,
      );
    });

    test('the origin\'s, whenever it has one, over a newer fork', () {
      final picked = chooseUpdate(_installed(repo: _origin), [
        _offer(_fork, '3.0.0'),
        _offer(_origin, '1.1.0'),
      ]);
      expect(picked!.repo, _origin);
      expect(picked.listing.version, '1.1.0');
    });

    test('another repository\'s newest when the origin has nothing newer', () {
      final picked = chooseUpdate(_installed(repo: _origin), [
        _offer(_origin, '1.0.0'),
        _offer(_fork, '1.2.0'),
        _offer(_other, '1.10.0'),
      ]);
      expect(picked!.repo, _other);
    });

    test('with no known origin, the newest anywhere', () {
      final picked = chooseUpdate(_installed(), [
        _offer(_origin, '1.1.0'),
        _offer(_fork, '1.3.0'),
      ]);
      expect(picked!.repo, _fork);
    });
  });

  test('an update is foreign only when it comes from elsewhere', () {
    expect(isForeignUpdate(_installed(repo: _origin)), isFalse);
    expect(
      isForeignUpdate(_installed(repo: _origin, updateRepo: _origin)),
      isFalse,
    );
    expect(
      isForeignUpdate(_installed(repo: _origin, updateRepo: _fork)),
      isTrue,
    );
    expect(isForeignUpdate(_installed(updateRepo: _fork)), isFalse);
  });

  test('a repository is the same however its address is spelled', () {
    expect(
      isSameRepo(
        Repo(jsonUrl: 'https://Origin.test/index.json/ '),
        Repo(jsonUrl: 'https://origin.test/index.json'),
      ),
      isTrue,
    );
    expect(isSameRepo(_origin, _fork), isFalse);
    expect(isSameRepo(Repo(), Repo()), isFalse);
    // A name proves nothing: anyone can take one.
    expect(
      isSameRepo(
        Repo(name: 'Same', jsonUrl: 'https://a.test/index.json'),
        Repo(name: 'Same', jsonUrl: 'https://b.test/index.json'),
      ),
      isFalse,
    );
  });

  test('two repositories with one name read by their addresses', () {
    final twin = Repo(name: 'Origin', jsonUrl: 'https://twin.test/index.json');
    expect(repoLabel(_origin, _fork), 'Origin');
    expect(repoLabel(_origin, twin), 'origin.test');
    expect(repoLabel(twin, _origin), 'twin.test');
  });

  test('an update keeps the settings chosen, and brings its new defaults', () {
    List<SourcePreference> settings({
      required int mirror,
      required String login,
      required bool hd,
      List<String> mirrors = const ['a.test', 'b.test'],
    }) => [
      SourcePreference(
        key: 'mirror',
        listPreference: ListPreference(
          valueIndex: mirror,
          entries: mirrors,
          entryValues: mirrors,
        ),
      ),
      SourcePreference(
        key: 'login',
        editTextPreference: EditTextPreference(value: login),
      ),
      SourcePreference(
        key: 'hd',
        switchPreferenceCompat: SwitchPreferenceCompat(value: hd),
      ),
    ];
    final kept = keepChoices(
      settings(mirror: 1, login: '', hd: true),
      settings(mirror: 0, login: '', hd: true),
      settings(
        mirror: 0,
        login: 'guest',
        hd: false,
        mirrors: ['c.test', 'a.test', 'b.test'],
      ),
    );
    expect(kept[0].listPreference!.valueIndex, 2);
    expect(kept[1].editTextPreference!.value, 'guest');
    expect(kept[2].switchPreferenceCompat!.value, isFalse);
  });

  group('where an update is installed from', () {
    final repos = [_other, _origin, _fork];

    test('the repository the update was found in, alone', () {
      expect(
        reposForUpdate(
          repos,
          _installed(repo: _origin, updateRepo: _fork),
          anyVersion: false,
        ),
        [_fork],
      );
    });

    test('the origin when no update repository is known', () {
      expect(
        reposForUpdate(repos, _installed(repo: _origin), anyVersion: false),
        [_origin],
      );
    });

    test('a removed update repository falls back on the origin', () {
      expect(
        reposForUpdate(
          [_other, _origin],
          _installed(repo: _origin, updateRepo: _fork),
          anyVersion: false,
        ),
        [_origin],
      );
    });

    test('a reinstall asks the origin first, then the others', () {
      expect(
        reposForUpdate(repos, _installed(repo: _origin), anyVersion: true),
        [_origin, _other, _fork],
      );
    });

    test('with nothing known, every repository', () {
      expect(reposForUpdate(repos, _installed(), anyVersion: false), repos);
    });
  });

  group('recording updates', () {
    setUp(() async {
      await openTestDb();
    });

    Source stored() => isar.sources.getSync(1)!;

    Future<void> apply(List<ExtensionOffer> offers, {Set<String>? read}) =>
        applyExtensionUpdates(
          offers: {1: offers},
          readRepos:
              read ??
              {
                for (final r in [_origin, _fork, _other]) r.jsonUrl!,
              },
          autoUpdate: false,
          androidProxyServer: '',
          itemType: ItemType.manga,
        );

    test('code served without a charset is read as UTF-8', () async {
      const code = '// 中文源\nclass DefaultExtension extends MProvider {}';
      MClient.rhttpPool.clear();
      MClient.rhttpPool[(
        'dart',
        false,
        MClient.defaultRequestTimeout,
        MClient.defaultConnectTimeout,
        true,
        null,
      )] = MockClient(
        (_) async => Response.bytes(
          utf8.encode(code),
          200,
          headers: {'content-type': 'text/plain'},
        ),
      );
      addTearDown(MClient.rhttpPool.clear);
      final listing = _installed(repo: _origin)
        ..sourceCodeLanguage = SourceCodeLanguage.javascript
        ..sourceCodeUrl = 'https://origin.test/source.js';

      await updateSource(listing, '', _origin, ItemType.manga);

      expect(stored().sourceCode, code);
    });

    test('a fork\'s update is kept with where it comes from', () async {
      isar.writeTxnSync(() => isar.sources.putSync(_installed(repo: _origin)));
      await apply([_offer(_origin, '1.0.0'), _offer(_fork, '1.1.0')]);
      expect(stored().versionLast, '1.1.0');
      expect(stored().updateRepo, _fork);
      expect(stored().version, '1.0.0');
    });

    test('the origin catching up takes the update back over', () async {
      isar.writeTxnSync(
        () => isar.sources.putSync(
          _installed(repo: _origin, updateRepo: _fork, versionLast: '1.1.0'),
        ),
      );
      await apply([_offer(_origin, '1.2.0'), _offer(_fork, '1.1.0')]);
      expect(stored().versionLast, '1.2.0');
      expect(stored().updateRepo, _origin);
    });

    test('an update that is gone is taken back', () async {
      isar.writeTxnSync(
        () => isar.sources.putSync(
          _installed(repo: _origin, updateRepo: _fork, versionLast: '1.1.0'),
        ),
      );
      await apply([_offer(_origin, '1.0.0')]);
      expect(stored().versionLast, '1.0.0');
      expect(stored().updateRepo, isNull);
    });

    test('but not when its repository could not be read', () async {
      isar.writeTxnSync(
        () => isar.sources.putSync(
          _installed(repo: _origin, updateRepo: _fork, versionLast: '1.1.0'),
        ),
      );
      await apply([_offer(_origin, '1.0.0')], read: {_origin.jsonUrl!});
      expect(stored().versionLast, '1.1.0');
      expect(stored().updateRepo, _fork);
    });

    // Under flutter_test every request returns HTTP 400.
    test(
      'Update with the repository out of reach keeps the update and says why',
      () async {
        PackageInfo.setMockInitialValues(
          appName: 'Tabiyomi',
          packageName: 'mangayomi',
          version: '0.9.99',
          buildNumber: '1',
          buildSignature: '',
        );
        isar.writeTxnSync(
          () => isar.sources.putSync(
            _installed(
              repo: _origin,
              updateRepo: _origin,
              versionLast: '1.1.0',
            ),
          ),
        );
        await expectLater(
          installExtensionUpdate(
            installed: stored(),
            repos: [_origin],
            androidProxyServer: '',
            itemType: ItemType.manga,
          ),
          throwsA(anything),
        );
        expect(stored().versionLast, '1.1.0');
        expect(stored().updateRepo, _origin);
      },
    );

    test('an automatic update that fails stays offered', () async {
      isar.writeTxnSync(() => isar.sources.putSync(_installed(repo: _origin)));
      final result = await applyExtensionUpdates(
        offers: {
          1: [
            ExtensionOffer(
              _origin,
              Source(id: 1, version: '1.1.0')
                ..sourceCodeUrl = 'https://origin.test/extension.js',
            ),
          ],
        },
        readRepos: {_origin.jsonUrl!},
        autoUpdate: true,
        androidProxyServer: '',
        itemType: ItemType.manga,
      );
      expect(result.failed, hasLength(1));
      expect(result.updated, isEmpty);
      expect(stored().version, '1.0.0');
      expect(stored().versionLast, '1.1.0');
      expect(stored().updateRepo, _origin);
    });

    test('another repository leaves a dropped extension obsolete', () async {
      isar.writeTxnSync(() => isar.sources.putSync(_installed(repo: _origin)));
      Future<void> read(Repo repo, int lists) =>
          checkIfSourceIsObsolete([Source(id: lists)], repo, ItemType.manga);

      await read(_origin, 2);
      expect(stored().isObsolete, isTrue);
      await read(_fork, 3);
      expect(stored().isObsolete, isTrue);
      // One that lists it offers it again.
      await read(_fork, 1);
      expect(stored().isObsolete, isFalse);
    });

    /// Serves [answers] by path to the client the repositories are read with,
    /// and says what was asked for.
    List<String> serve(Map<String, String> answers) {
      final asked = <String>[];
      MClient.rhttpPool.clear();
      MClient.rhttpPool[(
        'dart',
        false,
        MClient.defaultRequestTimeout,
        MClient.defaultConnectTimeout,
        true,
        null,
      )] = MockClient((request) async {
        asked.add(request.url.path);
        final body = answers[request.url.path];
        return body == null
            ? Response('not here', 404)
            : Response.bytes(utf8.encode(body), 200);
      });
      addTearDown(MClient.rhttpPool.clear);
      return asked;
    }

    test('the three kinds share one download of an index', () async {
      PackageInfo.setMockInitialValues(
        appName: 'Tabiyomi',
        packageName: 'mangayomi',
        version: '1.0.0',
        buildNumber: '1',
        buildSignature: '',
      );
      final asked = serve({
        '/index.json': jsonEncode([
          for (final (id, type) in ItemType.values.indexed)
            {'id': id + 1, 'name': type.name, 'itemType': type.index},
        ]),
      });
      final read = await Future.wait([
        for (final type in ItemType.values)
          fetchRepoSources(repo: _origin, itemType: type),
      ]);
      expect(
        [for (final list in read) list.single.name],
        ['manga', 'anime', 'novel'],
      );
      expect(asked, ['/index.json', '/repo.json']);
    });

    test('a page that is no index fails, it does not read as empty', () async {
      serve({'/index.json': '<html>sign in to this network</html>'});
      await expectLater(fetchRepoIndex(_origin.jsonUrl!), throwsA(anything));
      serve({'/index.json': '{"message": "Not found"}'});
      await expectLater(
        fetchRepoIndex(_origin.jsonUrl!),
        throwsFormatException,
      );
    });

    Source listed(String version) => Source(
      id: 1,
      name: 'Listed',
      version: version,
      sourceCodeUrl: 'https://origin.test/$version.js',
    )..itemType = ItemType.manga;

    test('a listing not installed follows what the repository lists', () async {
      await recordRepoSources([listed('1.0.0')], _origin, ItemType.manga);
      isar.writeTxnSync(() => isar.sources.putSync(stored()..isPinned = true));
      await recordRepoSources([listed('1.1.0')], _origin, ItemType.manga);
      expect(stored().version, '1.1.0');
      expect(stored().sourceCodeUrl, 'https://origin.test/1.1.0.js');
      expect(stored().isPinned, isTrue);

      // Installed, it is what the reader installed until they update it.
      isar.writeTxnSync(() => isar.sources.putSync(stored()..isAdded = true));
      await recordRepoSources([listed('1.2.0')], _origin, ItemType.manga);
      expect(stored().version, '1.1.0');
    });

    test('the last source of a kind the repository drops is gone', () async {
      await recordRepoSources([listed('1.0.0')], _origin, ItemType.manga);
      await recordRepoSources(const [], _origin, ItemType.manga);
      expect(isar.sources.getSync(1), isNull);

      isar.writeTxnSync(() => isar.sources.putSync(_installed(repo: _origin)));
      await recordRepoSources(const [], _origin, ItemType.manga);
      expect(stored().isObsolete, isTrue);

      // One this version of the app cannot run is still listed.
      await recordRepoSources(
        const [],
        _origin,
        ItemType.manga,
        offered: [listed('9.0.0')],
      );
      expect(stored().isObsolete, isFalse);
    });

    test(
      'an address takes a library it has since gained sources for',
      () async {
        serve({
          '/index.json': jsonEncode([
            {'id': 7, 'name': 'New anime', 'itemType': ItemType.anime.index},
          ]),
        });
        isar.writeTxnSync(
          () => isar.settings.putSync(
            Settings()..mangaExtensionsRepo = [_origin],
          ),
        );
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final refresh = fetchItemSourcesListProvider(
          reFresh: true,
          itemType: ItemType.anime,
        );
        container.listen(refresh, (_, _) {});
        await container.read(refresh.future);

        expect(container.read(extensionsRepoStateProvider(ItemType.anime)), [
          _origin,
        ]);
        expect(isar.sources.getSync(7)!.itemType, ItemType.anime);
        // Every device finds this by itself: at a sync these settings are no
        // newer than another's.
        expect(isar.settings.getSync(227)!.updatedAt, 0);
      },
    );

    test('what was read while its repository is hidden can be shown', () async {
      final hidden = Repo(name: 'Origin', jsonUrl: _origin.jsonUrl)
        ..hidden = true;
      await recordRepoSources([listed('1.0.0')], hidden, ItemType.manga);
      final tab = sourceRepository.watchListedByItemType(ItemType.manga);
      expect((await tab.first).single.id, stored().id);
    });

    test('a run replaced while it reads does not call it silent', () async {
      serve({
        '/index.json': jsonEncode([
          {'id': 7, 'name': 'New anime', 'itemType': ItemType.anime.index},
        ]),
      });
      isar.writeTxnSync(
        () =>
            isar.settings.putSync(Settings()..mangaExtensionsRepo = [_origin]),
      );
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final silent = <String>{};
      container.listen(
        unansweredReposProvider,
        (_, urls) => silent.addAll(urls),
      );
      final refresh = fetchItemSourcesListProvider(
        reFresh: true,
        itemType: ItemType.anime,
      );
      container.listen(refresh, (_, _) {});
      container.invalidate(refresh);
      await container.read(refresh.future);

      expect(silent, isEmpty);
      expect(isar.sources.getSync(7), isNotNull);
    });

    group('listings of a removed repository', () {
      Source listing(int id, Repo? repo, {bool installed = false}) =>
          Source(id: id, version: '1.0.0', versionLast: '1.0.0')
            ..isAdded = installed
            ..isLocal = false
            ..sourceCode = installed ? 'code' : ''
            ..itemType = ItemType.manga
            ..repo = repo;

      List<int?> remaining() =>
          isar.sources.where().findAllSync().map((s) => s.id).toList();

      test('go once the repository is no longer in the list', () async {
        isar.writeTxnSync(
          () =>
              isar.sources.putAllSync([listing(1, _origin), listing(2, _fork)]),
        );
        await removeListingsOfRemovedRepos(
          repos: [_origin],
          offeredIds: {1},
          itemType: ItemType.manga,
        );
        expect(remaining(), [1]);
      });

      test('an installed extension stays, wherever it came from', () async {
        isar.writeTxnSync(
          () => isar.sources.putSync(listing(2, _fork, installed: true)),
        );
        await removeListingsOfRemovedRepos(
          repos: const [],
          offeredIds: const {},
          itemType: ItemType.manga,
        );
        expect(remaining(), [2]);
      });

      test('one a current repository still offers stays', () async {
        // Recorded with no repository, or one since renamed, but offered.
        isar.writeTxnSync(() => isar.sources.putSync(listing(3, null)));
        await removeListingsOfRemovedRepos(
          repos: [_origin],
          offeredIds: {3},
          itemType: ItemType.manga,
        );
        expect(remaining(), [3]);
      });

      test('a repository that could not be read keeps its listings', () async {
        isar.writeTxnSync(() => isar.sources.putSync(listing(4, _origin)));
        await removeListingsOfRemovedRepos(
          repos: [_origin],
          offeredIds: const {},
          itemType: ItemType.manga,
        );
        expect(remaining(), [4]);
      });

      test('the address is the same with a slash or capitals', () async {
        isar.writeTxnSync(() => isar.sources.putSync(listing(5, _origin)));
        await removeListingsOfRemovedRepos(
          repos: [Repo(jsonUrl: 'HTTPS://origin.test/index.json/')],
          offeredIds: const {},
          itemType: ItemType.manga,
        );
        expect(remaining(), [5]);
      });
    });

    group('a repository that moved', () {
      final legacy = Repo(
        name: 'Store',
        jsonUrl: 'https://raw.test/store/index.min.json',
      );
      final moved = Repo(name: 'Store', jsonUrl: 'https://store.test/index.pb');

      Future<void> refresh(
        Map<String, String?> resolves, {
        List<ExtensionOffer>? offers,
      }) async {
        final byId = {
          1: offers ?? [_offer(moved, '1.1.0')],
        };
        await followMovedRepos(
          repos: [moved],
          offers: byId,
          itemType: ItemType.manga,
          resolveIndexUrl: (url) async => resolves[url],
        );
        await applyExtensionUpdates(
          offers: byId,
          readRepos: {moved.jsonUrl!},
          autoUpdate: false,
          androidProxyServer: '',
          itemType: ItemType.manga,
        );
      }

      test(
        'its update is no one else\'s, once the old address says so',
        () async {
          isar.writeTxnSync(
            () => isar.sources.putSync(_installed(repo: legacy)),
          );
          await refresh({legacy.jsonUrl!: moved.jsonUrl});
          expect(stored().repo, moved);
          expect(stored().versionLast, '1.1.0');
          expect(isForeignUpdate(stored()), isFalse);
        },
      );

      test('an update already marked foreign is cleared by it', () async {
        isar.writeTxnSync(
          () => isar.sources.putSync(
            _installed(repo: legacy, updateRepo: moved, versionLast: '1.1.0'),
          ),
        );
        expect(isForeignUpdate(stored()), isTrue);
        await refresh({legacy.jsonUrl!: moved.jsonUrl});
        expect(isForeignUpdate(stored()), isFalse);
      });

      test(
        'the same name alone does not make it the same repository',
        () async {
          isar.writeTxnSync(
            () => isar.sources.putSync(_installed(repo: legacy)),
          );
          await refresh({legacy.jsonUrl!: 'https://elsewhere.test/index.pb'});
          expect(stored().repo, legacy);
          expect(isForeignUpdate(stored()), isTrue);
        },
      );

      test('an old address that cannot be read changes nothing', () async {
        isar.writeTxnSync(() => isar.sources.putSync(_installed(repo: legacy)));
        await refresh({legacy.jsonUrl!: null});
        expect(stored().repo, legacy);
        expect(isForeignUpdate(stored()), isTrue);
      });

      test('it is not looked up when no update depends on it', () async {
        isar.writeTxnSync(() => isar.sources.putSync(_installed(repo: legacy)));
        var asked = false;
        await followMovedRepos(
          repos: [moved],
          offers: {
            1: [_offer(moved, '1.0.0')],
          },
          itemType: ItemType.manga,
          resolveIndexUrl: (url) async {
            asked = true;
            return moved.jsonUrl;
          },
        );
        expect(asked, isFalse);
      });
    });

    test('a foreign update is never installed on its own', () async {
      // autoUpdate would install an update from the origin; this one stays
      // pending, so nothing is fetched.
      isar.writeTxnSync(() => isar.sources.putSync(_installed(repo: _origin)));
      await applyExtensionUpdates(
        offers: {
          1: [_offer(_fork, '2.0.0')],
        },
        readRepos: {_origin.jsonUrl!, _fork.jsonUrl!},
        autoUpdate: true,
        androidProxyServer: '',
        itemType: ItemType.manga,
      );
      expect(stored().version, '1.0.0');
      expect(stored().versionLast, '2.0.0');
      expect(stored().updateRepo, _fork);
    });
  });
}
