import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/sleep_timer.dart';

void main() {
  late SleepTimer timer;
  late DateTime now;
  var plays = true;
  var asleep = 0;

  setUp(() {
    now = DateTime(2026, 1, 1, 23);
    plays = true;
    asleep = 0;
    timer = SleepTimer()..clock = () => now;
    timer.attach(#player, plays: () => plays, asleep: () => asleep++);
  });
  tearDown(() => timer.dispose());

  testWidgets('a time passes only while it plays, and ends once', (
    tester,
  ) async {
    timer.set(const Sleep.after(Duration(minutes: 2)));
    expect(timer.minutes.value, 2);
    await tester.pump(const Duration(seconds: 59));
    expect(timer.value!.left, const Duration(seconds: 61));
    expect(timer.minutes.value, 2, reason: 'the one running out counts');
    await tester.pump(const Duration(seconds: 1));
    expect((timer.minutes.value, timer.value!.share), (1, 0.5));

    plays = false;
    await tester.pump(const Duration(minutes: 9));
    expect(timer.value!.left, const Duration(minutes: 1));

    plays = true;
    await tester.pump(const Duration(minutes: 1));
    expect((timer.value, timer.minutes.value, asleep), (null, null, 1));
    await tester.pump(const Duration(minutes: 1));
    expect(asleep, 1);
  });

  testWidgets('an end is waited for however long it takes', (tester) async {
    timer.set(const Sleep.at(SleepEnd.chapter));
    expect((timer.atAnEnd, timer.minutes.value), (true, 0));
    timer.follow(
      length: const Duration(minutes: 20),
      left: const Duration(minutes: 5, seconds: 1),
    );
    expect((timer.minutes.value, timer.value!.share), (6, 301 / 1200));
    await tester.pump(const Duration(hours: 1));
    expect(asleep, 0);

    timer.fallAsleep();
    timer.fallAsleep();
    expect((timer.value, asleep), (null, 1));
    timer.follow(left: Duration.zero);
    expect(timer.value, isNull);
  });

  test('what ran out lately is set again as it was, once', () {
    timer.set(
      const Sleep.after(Duration(minutes: 30), left: Duration(seconds: 1)),
    );
    timer.fallAsleep();
    now = now.add(const Duration(minutes: 4));
    expect(timer.again()?.left, const Duration(minutes: 30));
    expect(timer.again(), isNull);

    timer.set(const Sleep.at(SleepEnd.file, left: Duration.zero));
    timer.fallAsleep();
    expect(timer.again()?.end, SleepEnd.file);

    timer.set(const Sleep.after(Duration(minutes: 30)));
    timer.fallAsleep();
    now = now.add(const Duration(minutes: 6));
    expect(timer.again(), isNull, reason: 'asleep by now');

    timer.set(const Sleep.after(Duration(minutes: 30)));
    timer.fallAsleep();
    timer.set(null);
    expect(timer.again(), isNull, reason: 'turned off since');
  });

  test('says when it is over, and one time while it plays on', () {
    timer.set(const Sleep.after(Duration(minutes: 30)));
    expect(timer.stopsAt, DateTime(2026, 1, 1, 23, 30));
    // A second counted a little late.
    now = now.add(const Duration(milliseconds: 1400));
    expect(timer.stopsAt, DateTime(2026, 1, 1, 23, 30));
    now = now.add(const Duration(minutes: 1));
    expect(timer.stopsAt!.minute, 31, reason: 'it was paused');
    timer.set(const Sleep.at(SleepEnd.file));
    expect(timer.stopsAt, isNull);
  });

  testWidgets('goes on with the next player, whose place the old one keeps out '
      'of', (tester) async {
    timer.set(const Sleep.after(Duration(minutes: 1)));
    var next = 0;
    timer.attach(#next, plays: () => true, asleep: () => next++);
    timer.detach(#player);
    await tester.pump(const Duration(minutes: 1));
    expect((asleep, next), (0, 1));

    timer.set(const Sleep.after(Duration(minutes: 1)));
    timer.detach(#next);
    await tester.pump(const Duration(minutes: 5));
    expect(timer.value!.left, const Duration(minutes: 1));
  });
}
