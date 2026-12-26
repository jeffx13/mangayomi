import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations_en.dart';
import 'package:mangayomi/modules/player/utils/player_labels.dart';

void main() {
  test('quality keeps the resolution and the sub/dub tag', () {
    expect(shortQualityLabel('1080p (Sub)'), '1080-sub');
    expect(shortQualityLabel('720p Dub'), '720-dub');
    expect(shortQualityLabel('480p'), '480p');
    expect(shortQualityLabel('Default'), 'Default');
  });

  test('track names keep their bracketed tag or leading word', () {
    expect(shortTrackLabel('[English] Full'), 'English');
    expect(shortTrackLabel('(jpn) Main'), 'jpn');
    expect(shortTrackLabel('French - Forced'), 'French');
    expect(shortTrackLabel('Portuguese'), 'Portug');
    expect(shortTrackLabel('  '), '');
  });

  test('every fit is listed under a name of its own', () {
    expect(videoFits.toSet(), BoxFit.values.toSet());
    final l10n = AppLocalizationsEn();
    expect({
      for (final fit in BoxFit.values) fitLabel(l10n, fit),
    }, hasLength(BoxFit.values.length));
  });

  test('each press of the fit button shows the picture another way', () {
    List<BoxFit> round(Size video, Size screen) {
      final fits = [BoxFit.contain];
      do {
        fits.add(nextFit(fits.last, video, screen));
      } while (fits.last != BoxFit.contain && fits.length < 10);
      return fits;
    }

    const full = Size(1920, 1080), phone = Size(852, 393);
    const contain = BoxFit.contain, none = BoxFit.none;
    expect(round(full, phone), [
      contain,
      BoxFit.cover,
      BoxFit.fill,
      none,
      contain,
    ]);
    // Upright, filling the height is what crops.
    expect(round(full, phone.flipped), [
      contain,
      BoxFit.cover,
      BoxFit.fill,
      none,
      contain,
    ]);
    // A fit that looks like another goes on from where that one is.
    expect(nextFit(BoxFit.fitHeight, full, phone), BoxFit.cover);
    expect(nextFit(BoxFit.fitWidth, full, phone), BoxFit.fill);
    // The same shape as the screen: only the size can differ.
    expect(round(const Size(1280, 720), const Size(640, 360)), [
      contain,
      none,
      contain,
    ]);
  });

  test('a comment delay reads with its sign', () {
    String label(double seconds) =>
        commentDelayLabel(AppLocalizationsEn(), seconds);
    expect([0, 1.5, -3, 60].map((s) => label(s.toDouble())), [
      '0 s',
      '+1.5 s',
      '-3 s',
      '+60 s',
    ]);
  });
}
