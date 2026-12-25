import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/bar_buttons.dart';

void main() {
  test('a new install shows the default buttons', () {
    expect(BarButtons.of(BarOf.manga, null).shown, [
      'chapters',
      'pages',
      'mode',
      'crop',
      'double',
      'autoScroll',
      'lock',
      'settings',
    ]);
  });

  test('a button that is new comes where the default list has it', () {
    // As kept before "mode" and "autoScroll" were there, moved around.
    final buttons = BarButtons.merge(
      BarOf.manga,
      order: ['settings', 'pages', 'gone', 'chapters', 'double', 'lock'],
      off: ['pages', 'gone'],
    );
    expect(buttons.order.take(9), [
      'settings',
      'rotate',
      'brightness',
      'bookmark',
      'savePage',
      'share',
      'webView',
      'pages',
      'mode',
    ]);
    expect(buttons.order.indexOf('autoScroll'), greaterThan(0));
    expect(
      buttons.order.indexOf('autoScroll'),
      buttons.order.indexOf('double') + 1,
    );
    expect(buttons.order, isNot(contains('gone')));
    expect(buttons.shown, containsAll(['mode', 'crop', 'autoScroll']));
    expect(buttons.leftOut, containsAll(['pages', 'savePage', 'share']));
  });

  test('Settings stays in the bar', () {
    final buttons = BarButtons.merge(BarOf.manga, off: ['settings', 'lock']);
    expect(buttons.shown, contains('settings'));
    expect(buttons.withShown('settings', false).shown, contains('settings'));
    expect(buttons.shown, isNot(contains('lock')));
  });

  test('a drag among the listed buttons leaves the others in their places', () {
    // A device with no use for "pages" and "mode".
    final listed = ['chapters', 'crop', 'double'];
    final moved = BarButtons.of(BarOf.manga, null).moved(listed, 2, 0);
    expect(moved.order.take(5), [
      'double',
      'pages',
      'mode',
      'chapters',
      'crop',
    ]);
  });

  test('each bar is kept on its own, and Reset drops it', () {
    var stored = BarButtons.store(
      null,
      BarOf.manga,
      BarButtons.of(BarOf.manga, null).withShown('crop', false),
    );
    stored = BarButtons.store(
      stored,
      BarOf.player,
      BarButtons.of(BarOf.player, null).withShown('fit', true),
    );
    expect(BarButtons.of(BarOf.manga, stored).leftOut, contains('crop'));
    expect(BarButtons.of(BarOf.player, stored).shown, contains('fit'));
    stored = BarButtons.store(stored, BarOf.manga, null);
    expect(BarButtons.of(BarOf.manga, stored).shown, contains('crop'));
    expect(BarButtons.of(BarOf.player, stored).shown, contains('fit'));
  });
}
