import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

import 'generated_bindings.dart';

Future<int> start(String mcfg) async {
  final res = using(
    (arena) => _bindings.Start(mcfg.toNativeUtf8(allocator: arena).cast()),
  );
  if (res.r1 != nullptr) {
    throw Exception(res.r1.cast<Utf8>().toDartString());
  }
  return res.r0;
}

const String _libName = 'libmtorrentserver';

final DynamicLibrary _dylib = () {
  if (Platform.isMacOS) {
    return DynamicLibrary.open('$_libName.dylib');
  }
  if (Platform.isLinux) {
    return DynamicLibrary.open('$_libName.so');
  }
  if (Platform.isWindows) {
    return DynamicLibrary.open('$_libName.dll');
  }
  throw UnsupportedError('Unknown platform: ${Platform.operatingSystem}');
}();

final TorrentLibrary _bindings = TorrentLibrary(_dylib);
