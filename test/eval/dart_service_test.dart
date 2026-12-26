import 'package:flutter_qjs/quickjs/ffi.dart' show runtimeOpaques;
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/dart/service.dart';
import 'package:mangayomi/models/source.dart';

const _source = r'''
import 'package:mangayomi/bridge_lib.dart';

class Test extends MProvider {
  Test({required this.source});
  MSource source;

  @override
  Map<String, String> get headers {
    evalJsSync("1 + 1");
    return {};
  }

  @override
  Future<String> getHtmlContent(String name, String url) async {
    final result = await evalJs(url);
    return result.toString();
  }
}

Test main(MSource source) {
  return Test(source: source);
}
''';

const _broken = r'''
import 'package:mangayomi/bridge_lib.dart';

class Test extends MProvider {
  Test({required this.source});
  MSource source;

  @override
  List<dynamic> getFilterList() => throw 'bad filters';

  @override
  List<dynamic> getSourcePreferences() => throw 'bad settings';
}

Test main(MSource source) {
  return Test(source: source);
}
''';

DartExtensionService _service(String code) => DartExtensionService(
  Source()
    ..id = 1
    ..name = 'Script'
    ..sourceCodeLanguage = SourceCodeLanguage.dart
    ..sourceCode = code,
);

void main() {
  test('a script a source runs leaves no engine behind', () async {
    final engines = runtimeOpaques.length;
    final service = _service(_source);
    service.getHeaders();
    expect(await service.getHtmlContent('', '"a" + "b"'), 'ab');
    expect(await service.getHtmlContent('', 'Promise.resolve(6)'), '6');

    expect(runtimeOpaques, hasLength(engines));
    service.dispose();
  });

  test('filters and settings that throw say so', () {
    final service = _service(_broken);
    for (final (call, reason) in [
      (() => service.getFilterList(), 'bad filters'),
      (() => service.getSourcePreferences(), 'bad settings'),
    ]) {
      expect(call, throwsA(predicate((e) => '$e'.contains(reason))));
    }
    service.dispose();
  });
}
