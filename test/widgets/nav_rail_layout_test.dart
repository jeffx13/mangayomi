import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('a phone in landscape is still a phone', () {
    // Judged on the shortest side. By width alone a rotated phone is over 600
    // and was handed a rail the moment it turned.
    expect(sizeWantsNavRail(const Size(390, 844)), isFalse, reason: 'portrait');
    expect(
      sizeWantsNavRail(const Size(844, 390)),
      isFalse,
      reason: 'the same phone, rotated',
    );
    expect(sizeWantsNavRail(const Size(1024, 768)), isTrue, reason: 'tablet');
    expect(sizeWantsNavRail(const Size(768, 1024)), isTrue);
  });

  test('a tablet keeps its rail until Glass is picked there', () {
    expect(wantsNavRail(const Size(1024, 768)), isTrue);
    expect(wantsNavRail(const Size(1024, 768), glassPicked: true), isFalse);
    expect(wantsNavRail(const Size(390, 844)), isFalse);
  });

  test('a phone on its side has its tabs at the side, whatever the bar', () {
    expect(wantsNavRail(const Size(852, 393)), isTrue);
    expect(wantsNavRail(const Size(852, 393), glassPicked: true), isTrue);
    expect(wantsNavRail(const Size(667, 375)), isTrue);
    expect(wantsNavRail(const Size(393, 852)), isFalse);
  });
}
