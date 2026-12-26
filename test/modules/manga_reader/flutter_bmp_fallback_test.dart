// ignore_for_file: depend_on_referenced_packages

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/subsampling_image_resolver.dart';

/// A 6 by 4 JPEG.
final _jpeg = base64Decode(
  '/9j/4AAQSkZJRgABAQABLAEsAAD/4QCARXhpZgAATU0AKgAAAAgABAEaAAUAAAABAAAAPgEbAAUAAAABAAAARgEoAAMAAAABAAIAAIdpAAQAAAABAAAATgAAAAAAAAEsAAAAAQAAASwAAAABAAOgAQADAAAAAQABAACgAgAEAAAAAQAAAAagAwAEAAAAAQAAAAQAAAAA/+0AOFBob3Rvc2hvcCAzLjAAOEJJTQQEAAAAAAAAOEJJTQQlAAAAAAAQ1B2M2Y8AsgTpgAmY7PhCfv/AABEIAAQABgMBIgACEQEDEQH/xAAfAAABBQEBAQEBAQAAAAAAAAAAAQIDBAUGBwgJCgv/xAC1EAACAQMDAgQDBQUEBAAAAX0BAgMABBEFEiExQQYTUWEHInEUMoGRoQgjQrHBFVLR8CQzYnKCCQoWFxgZGiUmJygpKjQ1Njc4OTpDREVGR0hJSlNUVVZXWFlaY2RlZmdoaWpzdHV2d3h5eoOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4eLj5OXm5+jp6vHy8/T19vf4+fr/xAAfAQADAQEBAQEBAQEBAAAAAAAAAQIDBAUGBwgJCgv/xAC1EQACAQIEBAMEBwUEBAABAncAAQIDEQQFITEGEkFRB2FxEyIygQgUQpGhscEJIzNS8BVictEKFiQ04SXxFxgZGiYnKCkqNTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqCg4SFhoeIiYqSk5SVlpeYmZqio6Slpqeoqaqys7S1tre4ubrCw8TFxsfIycrS09TV1tfY2dri4+Tl5ufo6ery8/T19vf4+fr/2wBDAAYGBgYGBgoGBgoOCgoKDhIODg4OEhcSEhISEhccFxcXFxcXHBwcHBwcHBwiIiIiIiInJycnJywsLCwsLCwsLCz/2wBDAQcHBwsKCxMKChMuHxofLi4uLi4uLi4uLi4uLi4uLi4uLi4uLi4uLi4uLi4uLi4uLi4uLi4uLi4uLi4uLi4uLi7/3QAEAAH/2gAMAwEAAhEDEQA/APabC3ll8QahG11PtU5AD8cn6du3pXR/2cf+fm4/77/+tWNpn/Ix6l+H866quRH1MorTTovyP//Z',
);

class _FixturePaths extends PathProviderPlatform {
  _FixturePaths(this.path);
  final String path;
  @override
  Future<String?> getTemporaryPath() async => path;
}

void main() {
  testWidgets('a page the native decoder cannot read becomes a BMP of '
      'what Flutter decoded', (tester) async {
    await tester.runAsync(() async {
      final dir = await Directory.systemTemp.createTemp('flutter-png-');
      final previous = PathProviderPlatform.instance;
      PathProviderPlatform.instance = _FixturePaths(dir.path);
      try {
        final source = File(p.join(dir.path, 'page.jpg'))
          ..writeAsBytesSync(_jpeg);
        final path = await convertWithFlutterToBmp(source.path);
        final bmp = File(path!).readAsBytesSync();
        // What the native decoder asks of one: 32 bits, rows from the top.
        final header = ByteData.sublistView(bmp);
        expect(bmp.sublist(0, 2), [0x42, 0x4D]);
        expect(header.getInt16(28, Endian.little), 32);
        expect(header.getInt32(22, Endian.little), -4);
        expect(bmp.length, 54 + 6 * 4 * 4);
        final codec = await ui.instantiateImageCodec(bmp);
        final frame = await codec.getNextFrame();
        expect([frame.image.width, frame.image.height], [6, 4]);
        frame.image.dispose();
        codec.dispose();
      } finally {
        PathProviderPlatform.instance = previous;
        await dir.delete(recursive: true);
      }
    });
  });
}
