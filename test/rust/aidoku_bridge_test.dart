import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/aidoku/service.dart';
import 'package:mangayomi/eval/aidoku/src/interpreter/rust_runner.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/source_code_errors.dart';
import 'package:mangayomi/src/rust/frb_generated.dart';

/// Stores the text "abc" under "token" as it starts.
const _source = r"""
(module
  (import "defaults" "set" (func $set (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  (data (i32.const 0) "token")
  (data (i32.const 16) "\0c\00\00\00\00\00\00\00\03abc")
  (func (export "start")
    (drop (call $set (i32.const 0) (i32.const 5) (i32.const 4) (i32.const 16)))))
""";

/// Fails when asked for its listings the first time, then has none.
const _flaky = r"""
(module
  (memory (export "memory") 1)
  (global $asked (mut i32) (i32.const 0))
  (data (i32.const 8) "\09\00\00\00\00\00\00\00\00")
  (func (export "get_listings") (result i32)
    (global.set $asked (i32.add (global.get $asked) (i32.const 1)))
    (select (i32.const -1) (i32.const 8)
      (i32.eq (global.get $asked) (i32.const 1)))))
""";

/// The package of a source that runs [wasm].
String _package(String wasm) {
  const info = {
    'info': {'id': 'flaky', 'name': 'Flaky', 'version': 1},
  };
  final archive = Archive()
    ..addFile(ArchiveFile.string('source.json', jsonEncode(info)))
    ..addFile(ArchiveFile.string('main.wasm', wasm));
  return base64Encode(ZipEncoder().encode(archive));
}

/// Needs the crate built for this machine (`cargo build --lib` in rust/);
/// skipped without it.
void main() {
  final library = File(switch (Platform.operatingSystem) {
    'macos' => 'rust/target/debug/librust_lib_mangayomi.dylib',
    'linux' => 'rust/target/debug/librust_lib_mangayomi.so',
    _ => 'rust/target/debug/rust_lib_mangayomi.dll',
  });
  final skip = library.existsSync()
      ? null
      : 'Build the Rust crate first: cargo build --lib in rust/';

  setUpAll(() async {
    if (skip != null) return;
    await RustLib.init(
      externalLibrary: ExternalLibrary.open(library.absolute.path),
    );
  });

  test("a source's defaults.set reaches the app", () async {
    final saved = <(String, Object?)>[];
    final runner = await AidokuRustRunner.create(
      bytes: utf8.encode(_source),
      sourceKey: 'bridge.en',
      requestHandler: (_) => throw StateError('no requests'),
      onDefaultSet: (key, value) => saved.add((key, value)),
    );
    expect(saved, [('bridge.en.token', 'abc')]);
    runner.dispose();
  }, skip: skip);

  test('calls made together ask for the listings once', () async {
    final service = AidokuExtensionService(
      Source()
        ..id = 5
        ..name = 'Flaky'
        ..sourceCodeLanguage = SourceCodeLanguage.aidoku
        ..sourceCode = _package(_flaky),
    );
    await Future.wait([service.fetchFilterList(), service.fetchFilterList()]);
    expect(service.supportsLatest, isTrue, reason: 'one ask, which failed');
    service.dispose();
  }, skip: skip);

  test('listings that failed to load are asked for again', () async {
    final service = AidokuExtensionService(
      Source()
        ..id = 4
        ..name = 'Flaky'
        ..sourceCodeLanguage = SourceCodeLanguage.aidoku
        ..sourceCode = _package(_flaky),
    );
    await service.fetchFilterList();
    await pumpEventQueue();
    expect(SourceCodeErrors.of(4)?.what, 'Listings');
    expect(service.supportsLatest, isTrue, reason: 'not known yet');

    expect((await service.getLatestUpdates(1)).list, isEmpty);
    expect(service.supportsLatest, isFalse, reason: 'it has none');
    service.dispose();
  }, skip: skip);
}
