import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart'
    show FlutterSecureStorage;
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/modules/lookup/lookup_keys.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_decoder.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_lock.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_secrets.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/pre_import_backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/rollback_last_change_tile.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/unified_restore.dart';
import 'package:mangayomi/modules/read_aloud/azure_speech_settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/onboarding/onboarding_screen.dart';
import 'package:mangayomi/modules/onboarding/providers/onboarding_state_provider.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/backup_password_storage.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:material_ui/material_ui.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shiori/shiori.dart';

import '../../../support/pump_until.dart';
import '../../../support/test_app.dart';
import '../../../support/test_db.dart';
import '../../../support/test_paths.dart';

/// What device A keeps in its keychain and database that a backup carries.
const _secrets = [
  'mal-secret-token',
  'anilist-secret-token',
  'secretcookie',
  'deepl-secret',
  'gemini-secret',
  'speech-secret',
];

/// What it keeps there that no backup may hold.
const _neverCarried = ['identity-secret', 'paired-secret', 'port-secret'];

final _l10n = lookupAppLocalizations(const Locale('en'));

class _NoRouterLocation extends RouterCurrentLocationState {
  @override
  String? build() => null;

  @override
  void refresh() {}
}

class _Paths extends PathProviderPlatform {
  _Paths(this.dir);
  final String dir;
  @override
  Future<String?> getTemporaryPath() async => '$dir/tmp';
  @override
  Future<String?> getApplicationSupportPath() async => '$dir/support';
  @override
  Future<String?> getApplicationDocumentsPath() async => '$dir/docs';
  @override
  Future<String?> getDownloadsPath() async => '$dir/downloads';
}

class _Picker extends FilePickerPlatform {
  _Picker(this.path);
  final String path;
  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => _Picked(File(path));
}

final class _Picked extends PlatformFile {
  _Picked(this._file);
  final File _file;
  @override
  String get name => 'library.backup';
  @override
  Uri get uri => _file.uri;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Manga _manga(String name) => Manga(
  source: 'src',
  author: '',
  artist: '',
  genre: const [],
  imageUrl: '',
  lang: 'en',
  link: '/$name',
  name: name,
  status: Status.unknown,
  description: '',
  sourceId: 1,
  favorite: true,
);

/// A device with every kind of secret there is.
Future<void> _signEverythingIn() async {
  FlutterSecureStorage.setMockInitialValues({
    'book_lookup_deepl_key': 'deepl-secret',
    'book_lookup_ai_gemini_key': 'gemini-secret',
    'sync_identity': 'identity-secret',
    'sync_host_paired_devices': 'paired-secret',
    'sync_host_port': 'port-secret',
  });
  await AzureSpeechSettings.save(
    const AzureSpeechSettings(key: 'speech-secret', region: 'eastus'),
  );
  await isar.writeTxn(() async {
    await isar.settings.put(
      Settings()
        ..cookiesList = [
          MCookie(host: 'example.com', cookie: 'cf=secretcookie'),
        ],
    );
    await isar.trackPreferences.putAll([
      TrackPreference(syncId: 1, username: 'me', oAuth: 'mal-secret-token'),
      TrackPreference(syncId: 2, username: '7', oAuth: 'anilist-secret-token'),
    ]);
  });
}

/// The app as it is on a device it was just installed on.
Future<void> _emptyDevice() async {
  FlutterSecureStorage.setMockInitialValues({});
  await AzureSpeechSettings.clear();
  await isar.writeTxn(() async {
    await isar.clear();
    await isar.settings.put(Settings());
  });
}

Future<Map<String, String>> _keychain() =>
    const FlutterSecureStorage().readAll();

String _entryName(String path) =>
    (ZipDecoder()..decodeBytes(File(path).readAsBytesSync()))
        .directory
        .fileHeaders
        .single
        .filename;

/// The JSON in the backup at [path], opened with [password].
String _contents(String path, [String? password]) {
  final archive = ZipDecoder().decodeBytes(
    File(path).readAsBytesSync(),
    password: password == null
        ? null
        : zipPasswordFor(password, backupLockOf(_entryName(path))),
  );
  return utf8.decode(archive.files.single.content as List<int>);
}

/// The backup at [path] as an older app wrote it with keys and sign-ins alone
/// ticked.
String _keysAlone(String path, String password) {
  final data = jsonDecode(_contents(path, password)) as Map<String, dynamic>;
  data.removeWhere((key, _) => key != 'version' && key != 'signIns');
  final file = path.replaceFirst(RegExp(r'\.backup$'), '_keys.backup');
  File(file).writeAsBytesSync(
    ZipEncoder(password: password).encode(
      Archive()
        ..addFile(ArchiveFile.string('keys.backup.db', jsonEncode(data))),
    ),
  );
  return file;
}

Future<(BuildContext, WidgetRef)> _pumpShell(WidgetTester tester) async {
  late BuildContext context;
  late WidgetRef ref;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        routerCurrentLocationStateProvider.overrideWith(_NoRouterLocation.new),
        localScanProvider.overrideWithValue(
          ({bool asked = false}) async => const [],
        ),
      ],
      child: MaterialApp(
        builder: BotToastInit(),
        navigatorObservers: [BotToastNavigatorObserver()],
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Consumer(
          builder: (c, r, _) {
            context = c;
            ref = r;
            return const Scaffold();
          },
        ),
      ),
    ),
  );
  return (context, ref);
}

/// The first run as the app mounts it, gone once it is completed.
Widget _welcome() => ProviderScope(
  overrides: [
    localScanProvider.overrideWithValue(
      ({bool asked = false}) async => const [],
    ),
  ],
  child: MaterialApp(
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: BotToastInit(),
    home: Consumer(
      builder: (context, ref, _) => ref.watch(onboardingCompletedStateProvider)
          ? const Scaffold()
          : const OnboardingScreen(),
    ),
  ),
);

/// What is queued has to finish on the real clock: the test's own stands still
/// once it ends.
Future<void> _finishWrites(WidgetTester tester) async {
  var written = false;
  unawaited(dbWriteQueue.run(() => written = true));
  await pumpUntil(tester, () => written);
  await tester.runAsync(() async => unawaited(dbWriteQueue.run(() {})));
}

/// Waits for [text], which may be a decryption away.
Future<void> _see(WidgetTester tester, Pattern text) => pumpUntil(
  tester,
  () => find.textContaining(text).evaluate().isNotEmpty,
  timeout: const Duration(seconds: 30),
);

Future<void> _tap(WidgetTester tester, String text) async {
  await _see(tester, text);
  // A dialog still coming in misses a tap.
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(find.text(text).last);
  await tester.pump();
}

void main() {
  late Directory directory;

  setUp(() async {
    directory = testFolder();
    PathProviderPlatform.instance = _Paths(directory.path);
    await openTestDb();
  });

  Future<String> backUp({String? password, bool scheduled = false}) =>
      writeMangayomiBackupZip(
        directory: directory.path,
        signIns: true,
        password: password,
        scheduled: scheduled,
      );

  test('the key is stretched as PBKDF2-HMAC-SHA256 does', () {
    String hex(List<int> bytes) =>
        [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')].join();
    expect(
      hex(pbkdf2('password', utf8.encode('salt'), 2)),
      'ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43',
    );
  });

  test('without a password no secret is written', () async {
    await _signEverythingIn();
    final plain = await backUp();
    // A scheduled backup is encrypted with the stored password, and still
    // holds none.
    await isar.writeTxn(() async {
      final settings = (await isar.settings.get(227))!
        ..backupEncryptionEnabled = true;
      await isar.settings.put(settings);
    });
    await BackupPasswordStorage.save('stored');
    final scheduled = await backUp(scheduled: true);

    expect(backupLockOf(_entryName(scheduled)), isNull);
    for (final json in [_contents(plain), _contents(scheduled, 'stored')]) {
      for (final secret in [..._secrets, ..._neverCarried]) {
        expect(json, isNot(contains(secret)));
      }
      expect((jsonDecode(json) as Map).keys, isNot(contains('signIns')));
    }
  });

  test(
    'keys and sign-ins go into a locked file, without the sync identity',
    () async {
      await _signEverythingIn();
      final path = await backUp(password: 'hunter2');

      expect(backupLockOf(_entryName(path)), isNotNull);
      final onDisk = latin1.decode(File(path).readAsBytesSync());
      for (final secret in [..._secrets, 'hunter2']) {
        expect(onDisk, isNot(contains(secret)));
      }
      // The password as it is does not open it: only the stretched one does.
      expect(
        () => ZipDecoder()
            .decodeBytes(File(path).readAsBytesSync(), password: 'hunter2')
            .files
            .single
            .content,
        throwsA(isA<ArchiveException>()),
      );
      final json = _contents(path, 'hunter2');
      for (final secret in _secrets) {
        expect(json, contains(secret));
      }
      for (final other in [..._neverCarried, 'sync_identity', 'hunter2']) {
        expect(json, isNot(contains(other)));
      }
    },
  );

  test('a made-up file cannot write over what is never carried', () {
    final secrets = BackupSecrets.takeFrom({
      'signIns': {
        'keys': {'sync_identity': 'x', 'backup_encryption_password': 'x'},
      },
    });
    expect(secrets.keys, isEmpty);
  });

  testWidgets('a locked backup restores everything into an empty app', (
    tester,
  ) async {
    final (context, ref) = await _pumpShell(tester);
    await tester.runAsync(() async {
      await _signEverythingIn();
      FilePickerPlatform.instance = _Picker(await backUp(password: 'hunter2'));
      await _emptyDevice();
    });

    bool? restored;
    performRestore(context, ref).then((value) => restored = value);
    // The file says what it holds before it is opened.
    await _see(tester, _l10n.backup_locked_keys_info);
    await tester.enterText(find.byType(TextField), 'wrong');
    await tester.pump();
    await _tap(tester, _l10n.unlock);
    await _see(tester, _l10n.incorrect_password_try_again);
    await tester.enterText(find.byType(TextField), 'hunter2');
    await tester.pump();
    await _tap(tester, _l10n.unlock);

    await _see(tester, '2 sign-ins: MyAnimeList, AniList');
    expect(find.textContaining('3 keys'), findsOneWidget);
    expect(find.textContaining('Cookies for 1 site'), findsOneWidget);
    expect((await tester.runAsync(_keychain))!, isEmpty);
    await _tap(tester, _l10n.restore);

    await _see(tester, _l10n.backup_by_hand);
    expect(find.textContaining(_l10n.backup_came_along), findsOneWidget);
    await _tap(tester, _l10n.ok);
    await pumpUntil(tester, () => restored != null);
    expect(restored, isTrue);

    final keychain = (await tester.runAsync(_keychain))!;
    // What rolling back undoes.
    keychain.removeWhere((name, _) => name.startsWith('sign_ins_'));
    expect(keychain, {
      'book_lookup_deepl_key': 'deepl-secret',
      'book_lookup_ai_gemini_key': 'gemini-secret',
      'tts_azure_key': 'speech-secret',
      'tts_azure_region': 'eastus',
    });
    expect(isar.trackPreferences.getSync(2)!.oAuth, 'anilist-secret-token');
    expect(
      isar.settings.getSync(227)!.cookiesList!.single.cookie,
      'cf=secretcookie',
    );
    // The password typed for this file is nobody's to keep.
    expect(await tester.runAsync(BackupPasswordStorage.get), isNull);
    await _finishWrites(tester);
  });

  testWidgets('a merge keeps this device\'s sign-ins when told to', (
    tester,
  ) async {
    final (context, ref) = await _pumpShell(tester);
    await tester.runAsync(() async {
      await _signEverythingIn();
      await isar.writeTxn(() => isar.mangas.put(_manga('Backed up')));
      FilePickerPlatform.instance = _Picker(await backUp(password: 'hunter2'));
      await _emptyDevice();
      FlutterSecureStorage.setMockInitialValues({
        'book_lookup_deepl_key': 'newer-deepl',
        // Remembered, so no password is asked for.
        'backup_encryption_password': 'hunter2',
      });
      await isar.writeTxn(() async {
        await isar.mangas.put(_manga('Here'));
        await isar.trackPreferences.put(
          TrackPreference(syncId: 2, oAuth: 'newer-anilist'),
        );
      });
    });

    bool? restored;
    performRestore(context, ref).then((value) => restored = value);
    await _see(tester, _l10n.backup_differs('AniList, DeepL'));
    await _tap(tester, _l10n.backup_keep_device);
    await _tap(tester, _l10n.import_mode_keep_existing);
    // The sample's source is not installed here, and nothing can stand in:
    // nothing is asked about it.
    await _tap(tester, _l10n.import_summary_confirm);
    await _see(tester, '1 sign-in: MyAnimeList');
    // No repository to get them from, so one is asked for.
    await _see(tester, _l10n.sources_need_repository(2));
    expect(find.text(_l10n.add_repository), findsOneWidget);
    expect(find.text(_l10n.later), findsOneWidget);
    await _tap(tester, _l10n.later);
    await pumpUntil(tester, () => restored != null);

    expect(isar.trackPreferences.getSync(2)!.oAuth, 'newer-anilist');
    expect(isar.trackPreferences.getSync(1)!.oAuth, 'mal-secret-token');
    final keychain = (await tester.runAsync(_keychain))!;
    expect(keychain['book_lookup_deepl_key'], 'newer-deepl');
    expect(keychain['book_lookup_ai_gemini_key'], 'gemini-secret');
    expect(isar.mangas.countSync(), 2);
    await _finishWrites(tester);
  });

  testWidgets('a backup of keys alone asks nothing about the library', (
    tester,
  ) async {
    final (context, ref) = await _pumpShell(tester);
    await tester.runAsync(() async {
      await _signEverythingIn();
      FilePickerPlatform.instance = _Picker(
        _keysAlone(await backUp(password: 'hunter2'), 'hunter2'),
      );
      await _emptyDevice();
      FlutterSecureStorage.setMockInitialValues({
        'backup_encryption_password': 'hunter2',
      });
      await isar.writeTxn(() => isar.mangas.put(_manga('Here')));
    });

    bool? restored;
    performRestore(context, ref).then((value) => restored = value);
    await _tap(tester, _l10n.restore);
    await _see(tester, _l10n.backup_by_hand);
    expect(find.textContaining(_l10n.backup_came_along), findsOneWidget);
    await _tap(tester, _l10n.ok);
    await pumpUntil(tester, () => restored != null);

    expect(restored, isTrue);
    expect(isar.mangas.countSync(), 1);
    expect(isar.trackPreferences.getSync(2)!.oAuth, 'anilist-secret-token');
    await _finishWrites(tester);
  });

  testWidgets('rolling back undoes what the restore did to the sign-ins, and '
      'that alone', (tester) async {
    final (context, ref) = await _pumpShell(tester);
    late String file;
    await tester.runAsync(() async {
      await _signEverythingIn();
      await isar.writeTxn(() => isar.mangas.put(_manga('Backed up')));
      file = await backUp(password: 'hunter2');
      await _emptyDevice();
      FlutterSecureStorage.setMockInitialValues({
        'backup_encryption_password': 'hunter2',
      });
      await LookupKeys.set(LookupKeys.deepl, 'here-deepl');
      await isar.writeTxn(() async {
        await isar.mangas.put(_manga('Here'));
        await isar.trackPreferences.put(
          TrackPreference(syncId: 2, username: '5', oAuth: 'here-anilist'),
        );
      });
    });
    Map<int?, String?> trackers() => {
      for (final t in isar.trackPreferences.where().findAllSync())
        t.syncId: t.oAuth,
    };
    Future<String?> deepl() async =>
        (await tester.runAsync(_keychain))![LookupKeys.deepl];

    // As the restore's page does: a safety copy, then the file over it.
    final copy = (await tester.runAsync(createLibrarySafetyBackup))!;
    var done = false;
    ref
        .read(
          doRestoreProvider(
            path: file,
            context: context,
            safetyCopy: copy,
          ).future,
        )
        .then((_) => done = true);
    await pumpUntil(tester, () => done, timeout: const Duration(seconds: 30));
    expect(trackers(), {1: 'mal-secret-token', 2: 'anilist-secret-token'});
    expect(await deepl(), 'deepl-secret');
    expect(
      (await tester.runAsync(() async => _contents(copy)))!,
      isNot(contains('here-anilist')),
    );

    // Since then: a sign-in of its own, and a token renewed.
    await tester.runAsync(
      () => isar.writeTxn(() async {
        await isar.trackPreferences.putAll([
          TrackPreference(syncId: 3, username: 'k', oAuth: 'kitsu'),
          TrackPreference(syncId: 2, username: '7', oAuth: 'renewed'),
        ]);
      }),
    );

    Future<void> rollBack(String copy) async {
      var done = false;
      offerLibraryRollback(context, copy).then((_) => done = true);
      await _tap(tester, _l10n.roll_back);
      await pumpUntil(tester, () => done, timeout: const Duration(seconds: 30));
    }

    await rollBack(copy);
    expect(isar.mangas.where().findAllSync().single.name, 'Here');
    expect(trackers(), {2: 'here-anilist', 3: 'kitsu'});
    expect(await deepl(), 'here-deepl');
    expect(isar.settings.getSync(227)!.cookiesList, isEmpty);
    final here = (await tester.runAsync(_keychain))!;
    expect(here.containsKey('tts_azure_key'), isFalse);
    expect(
      here.keys.where((name) => name.startsWith('sign_ins_')),
      hasLength(1),
    );

    // The way back from the roll back.
    final undo = (await tester.runAsync(
      () => ref.read(lastLibrarySnapshotProvider.future),
    ))!.first;
    await rollBack(undo.backupPath);
    expect(isar.mangas.where().findAllSync().single.name, 'Backed up');
    expect(trackers(), {1: 'mal-secret-token', 2: 'renewed', 3: 'kitsu'});
    expect(await deepl(), 'deepl-secret');
    await _finishWrites(tester);
  });

  testWidgets('a backup made with backups encrypted brings its password', (
    tester,
  ) async {
    final (context, ref) = await _pumpShell(tester);
    late String file;
    await tester.runAsync(() async {
      await _emptyDevice();
      await isar.writeTxn(
        () async => isar.settings.put(
          (await isar.settings.get(227))!..backupEncryptionEnabled = true,
        ),
      );
      await BackupPasswordStorage.save('hunter2');
      file = await backUp();
      await _emptyDevice();
    });
    FilePickerPlatform.instance = _Picker(file);

    bool? restored;
    performRestore(context, ref).then((value) => restored = value);
    await _see(tester, _l10n.unlock);
    await tester.enterText(find.byType(TextField), 'hunter2');
    await tester.pump();
    await _tap(tester, _l10n.unlock);
    // Then what came back, to be closed.
    await _see(tester, _l10n.backup_restored);
    await _tap(tester, _l10n.ok);
    await pumpUntil(tester, () => restored != null);

    expect(await tester.runAsync(BackupPasswordStorage.get), 'hunter2');
    await _finishWrites(tester);
  });

  testWidgets('the welcome ends only once what came back is closed', (
    tester,
  ) async {
    // A phone, tall, so a tap reaches the foot of every step.
    useScreen(tester, const Size(400, 2000));
    await tester.runAsync(() async {
      await _emptyDevice();
      await isar.writeTxn(() async {
        await isar.mangas.put(_manga('Backed up'));
        await isar.sources.put(
          Source(id: 1, name: 'src', lang: 'en', itemType: ItemType.manga),
        );
      });
      FilePickerPlatform.instance = _Picker(await backUp());
      await _emptyDevice();
      await isar.writeTxn(
        () => isar.settings.put(Settings()..onboardingCompleted = false),
      );
    });
    await tester.pumpWidget(_welcome());

    await _tap(tester, _l10n.onboarding_next);
    await _tap(tester, _l10n.onboarding_restore);
    await _see(tester, _l10n.install_n_sources(1));
    expect(find.text(_l10n.missing_sources_title), findsOneWidget);
    expect(find.textContaining(_l10n.n_manga(1)), findsOneWidget);
    // Long enough for a welcome that didn't wait to be gone.
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(OnboardingScreen), findsOneWidget);

    // The backup held no repository, so the welcome asks for one.
    await _tap(tester, _l10n.later);
    await _see(tester, _l10n.onboarding_repo_title);
    ProviderScope.containerOf(tester.element(find.byType(TextField)))
        .read(extensionsRepoStateProvider(ItemType.manga).notifier)
        .set([
          Repo(name: 'Repo', jsonUrl: 'https://example.invalid/a.json'),
        ], refresh: false)
        .ignore();
    // With one, its sources are offered before the welcome ends.
    await _tap(tester, _l10n.onboarding_continue);
    await _see(tester, _l10n.install_n_sources(1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(OnboardingScreen), findsOneWidget);

    await _tap(tester, _l10n.later);
    await pumpUntil(
      tester,
      () => find.byType(OnboardingScreen).evaluate().isEmpty,
    );
    await pumpUntil(
      tester,
      () => isar.settings.getSync(227)!.missingSourcesPutOff == true,
    );
    await _finishWrites(tester);
  });

  testWidgets('a restore rolled back counts as nothing restored', (
    tester,
  ) async {
    // Or the welcome would go on as if a library had arrived.
    final (context, ref) = await _pumpShell(tester);
    await tester.runAsync(() async {
      await isar.writeTxn(() => isar.mangas.put(_manga('Backed up')));
      FilePickerPlatform.instance = _Picker(await backUp());
      await _emptyDevice();
    });

    bool? restored;
    performRestore(context, ref).then((value) => restored = value);
    await _tap(tester, _l10n.roll_back);
    await _see(tester, _l10n.roll_back_confirm_message);
    await tester.tap(find.widgetWithText(ShioriButton, _l10n.roll_back).last);
    await pumpUntil(tester, () => restored != null);

    expect(restored, isFalse);
    expect(await tester.runAsync(() => isar.mangas.count()), 0);
    await _finishWrites(tester);
  });

  testWidgets('a backup made before brings its plain sign-ins', (tester) async {
    final (context, ref) = await _pumpShell(tester);
    final path = '${directory.path}/old.backup';
    await tester.runAsync(() async {
      await _emptyDevice();
      final old = ZipEncoder().encodeBytes(
        Archive()..addFile(
          ArchiveFile.string(
            'old.backup.db',
            jsonEncode({
              'version': '2',
              'settings': [
                (Settings()
                      ..cookiesList = [
                        MCookie(host: 'old.example', cookie: 'a=b'),
                      ])
                    .toJson(),
              ],
              'trackPreferences': [
                TrackPreference(syncId: 3, oAuth: 'kitsu-token').toJson(),
              ],
              // An account of a sync server that had them, which no app has.
              'signIns': {
                'account': {
                  'server': 'https://old.example',
                  'email': 'me@example.com',
                  'token': 't',
                },
              },
            }),
          ),
        ),
      );
      await File(path).writeAsBytes(old);
    });

    var done = false;
    ref
        .read(doRestoreProvider(path: path, context: context).future)
        .then((_) => done = true);
    await pumpUntil(tester, () => done);

    expect(isar.trackPreferences.getSync(3)!.oAuth, 'kitsu-token');
    expect(isar.settings.getSync(227)!.cookiesList!.single.cookie, 'a=b');
    await _finishWrites(tester);
  });

  testWidgets('a changed or cut file is damaged, not a wrong password', (
    tester,
  ) async {
    final (context, _) = await _pumpShell(tester);
    late String changed, cut;
    await tester.runAsync(() async {
      await _signEverythingIn();
      await BackupPasswordStorage.save('hunter2');
      final bytes = File(await backUp(password: 'hunter2')).readAsBytesSync();
      cut = '${directory.path}/cut.backup';
      await File(cut).writeAsBytes(bytes.sublist(0, bytes.length ~/ 2));
      // One bit of the encrypted content, which the zip reader lets through.
      bytes[bytes.length ~/ 2] ^= 1;
      changed = '${directory.path}/changed.backup';
      await File(changed).writeAsBytes(bytes);
    });

    Object? error;
    decodeMangayomiBackup(
      changed,
      context,
    ).then<void>((_) {}, onError: (Object e) => error = e);
    await pumpUntil(
      tester,
      () => error != null,
      timeout: const Duration(seconds: 30),
    );
    expect(error, isA<DamagedBackupException>());
    expect('$error', _l10n.backup_damaged);
    expect(isCutShort(cut), isTrue);
    expect(isCutShort(changed), isFalse);
  });
}
