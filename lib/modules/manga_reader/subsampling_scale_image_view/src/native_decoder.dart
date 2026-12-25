import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

// The native C++ decoder's library and its three functions.

DynamicLibrary? _dylib;

DynamicLibrary _openFirst(List<String> paths) {
  for (final path in paths) {
    try {
      return DynamicLibrary.open(path);
    } catch (_) {}
  }
  return DynamicLibrary.process();
}

DynamicLibrary get _library {
  if (_dylib == null) {
    if (Platform.isAndroid) {
      _dylib = DynamicLibrary.open("libsubsampling_scale_image_view.so");
    } else if (Platform.isIOS || Platform.isMacOS) {
      try {
        _dylib = DynamicLibrary.open(
          "subsampling_scale_image_view.framework/subsampling_scale_image_view",
        );
      } catch (_) {
        _dylib = DynamicLibrary.process();
      }
    } else if (Platform.isWindows) {
      final exeDir = File(Platform.resolvedExecutable).parent.path;
      _dylib = _openFirst([
        "$exeDir\\subsampling_scale_image_view.dll",
        "subsampling_scale_image_view.dll",
        "libsubsampling_scale_image_view.dll",
        "$exeDir\\libsubsampling_scale_image_view.dll",
        "${Directory.current.path}\\build\\native_assets\\windows\\subsampling_scale_image_view.dll",
        "$exeDir\\..\\..\\..\\native_assets\\windows\\subsampling_scale_image_view.dll",
      ]);
    } else if (Platform.isLinux) {
      final exeDir = File(Platform.resolvedExecutable).parent.path;
      _dylib = _openFirst([
        "$exeDir/lib/libsubsampling_scale_image_view.so",
        "$exeDir/libsubsampling_scale_image_view.so",
        "libsubsampling_scale_image_view.so",
        "${Directory.current.path}/build/native_assets/linux/libsubsampling_scale_image_view.so",
      ]);
    } else {
      _dylib = DynamicLibrary.process();
    }
  }
  return _dylib!;
}

final Pointer<Opaque> Function(
  Pointer<Utf8>,
  bool,
  Pointer<Int32>,
  Pointer<Int32>,
)
nativeInitDecoder = _library
    .lookupFunction<
      Pointer<Opaque> Function(
        Pointer<Utf8>,
        Bool,
        Pointer<Int32>,
        Pointer<Int32>,
      ),
      Pointer<Opaque> Function(
        Pointer<Utf8>,
        bool,
        Pointer<Int32>,
        Pointer<Int32>,
      )
    >('init_decoder');

final bool Function(Pointer<Opaque>, int, int, int, int, int, Pointer<Uint8>)
nativeDecodeRegion = _library
    .lookupFunction<
      Bool Function(
        Pointer<Opaque>,
        Int32,
        Int32,
        Int32,
        Int32,
        Int32,
        Pointer<Uint8>,
      ),
      bool Function(Pointer<Opaque>, int, int, int, int, int, Pointer<Uint8>)
    >('decode_region');

final void Function(Pointer<Opaque>) nativeFreeDecoder = _library
    .lookupFunction<
      Void Function(Pointer<Opaque>),
      void Function(Pointer<Opaque>)
    >('free_decoder');
