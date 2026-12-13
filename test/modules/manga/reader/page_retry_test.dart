// ignore_for_file: depend_on_referenced_packages

import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:mangayomi/modules/manga/reader/subsampling_scale_image_view/subsampling_scale_image_view.dart'
    as ssiv;
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';

class _TempPaths extends PathProviderPlatform {
  _TempPaths(this.path);
  final String path;
  @override
  Future<String?> getTemporaryPath() async => path;
}

class _CountingProvider extends ImageProvider<Object> {
  int resolved = 0;

  @override
  Future<Object> obtainKey(ImageConfiguration configuration) =>
      Future.value(this);

  @override
  ImageStreamCompleter loadImage(Object key, ImageDecoderCallback decode) {
    resolved++;
    return OneFrameImageStreamCompleter(
      Future<ImageInfo>.error(StateError('no page')),
    );
  }
}

Future<void> settle(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 400 && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
}

void main() {
  testWidgets('retrying a failed page fetches it again rather than reusing the '
      'path of the file that was deleted', (tester) async {
    final dir = Directory.systemTemp.createTempSync('page-retry-');
    final previous = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _TempPaths(dir.path);
    addTearDown(() {
      PathProviderPlatform.instance = previous;
      dir.deleteSync(recursive: true);
    });
    final provider = _CountingProvider();
    final data = UChapDataPreload(
      null,
      null,
      null,
      null,
      null,
      null,
      null,
      null,
    )..resolvedFilePath = '/gone/page.jpg';
    ssiv.SubsamplingImageState? state;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ssiv.SubsamplingScaleImageView(
          image: provider,
          resolvedFilePath: data.resolvedFilePath,
          preloadData: data,
          loadStateChanged: (s) {
            state = s;
            return const SizedBox();
          },
        ),
      ),
    );
    await settle(tester, () => state?.loadState == ssiv.LoadState.failed);
    expect(state?.loadState, ssiv.LoadState.failed);
    expect(provider.resolved, 0);

    state!.reLoadImage();
    await settle(tester, () => provider.resolved > 0);

    expect(provider.resolved, 1);
    expect(data.resolvedFilePath, isNull);
  });
}
