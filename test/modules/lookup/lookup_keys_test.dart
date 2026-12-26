import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/lookup/ask_services.dart';
import 'package:mangayomi/modules/lookup/lookup_keys.dart';
import 'package:mangayomi/modules/lookup/ask_answerers.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/services/secure_storage.dart';

void main() {
  test('keys that cannot be read are empty', () async {
    // No keychain plugin answers in a test, as on a device without one.
    await LookupKeys.load();
    expect(LookupKeys.get(LookupKeys.deepl), '');
  });

  test('a key removed while it is being stored stays gone', () async {
    FlutterSecureStorage.setMockInitialValues({});
    const name = LookupKeys.deepl;
    final typed = LookupKeys.set(name, 'typed');
    await LookupKeys.set(name, '');
    await typed;
    expect(await deviceOnlySecureStorage.read(key: name), isNull);
  });

  test('a service gets its own key and no other\'s', () async {
    final services = aiServices.where((s) => s.takesKey);
    FlutterSecureStorage.setMockInitialValues({
      for (final s in services) LookupKeys.ask(s.id): 'key of ${s.id}',
    });
    await LookupKeys.load();
    // The AI translator's key stays where it was, as another address's.
    expect(LookupKeys.ask('custom'), LookupKeys.ai);
    expect(
      LookupKeys.all,
      containsAll(services.map((s) => LookupKeys.ask(s.id))),
    );
    expect(LookupKeys.all, everyElement(startsWith(LookupKeys.prefix)));
    final o = BookReaderOptions()
      ..aiUrl = 'example.test/v1'
      ..aiModel = 'm'
      ..askComputerUrl = '192.168.1.5:11434';
    for (final s in aiServices) {
      final config = askConfig(o, s.id)!;
      expect(config.key, s.takesKey ? 'key of ${s.id}' : '', reason: s.id);
      expect(config.url, switch (s.id) {
        'custom' => 'https://example.test/v1',
        'computer' => 'http://192.168.1.5:11434/v1',
        _ => s.url,
      });
    }
  });

  test('the AI translator\'s address is the service until one is chosen', () {
    final o = BookReaderOptions();
    expect(askServiceId(o), '');
    o
      ..aiUrl = 'http://localhost/v1'
      ..aiModel = 'm';
    expect(askServiceId(o), 'custom');
    o.askService = 'groq';
    final back = BookReaderOptions.fromJson(
      (o..askModels = {'groq': 'x'}).toJson(),
    );
    expect(askConfig(back)!.model, 'x');
  });
}
