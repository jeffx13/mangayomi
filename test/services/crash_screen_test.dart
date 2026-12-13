import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/crash_report.dart';
import 'package:mangayomi/services/crash_screen.dart';

void main() {
  setUp(CrashReports.resetForTest);
  tearDown(CrashReports.resetForTest);

  String? screenOf(String? location) {
    recordCrashScreen(location);
    CrashReports.record(source: 'test', error: StateError('x'));
    return CrashReports.latest!.screen;
  }

  test('the screen is the first path segment, without ids or queries', () {
    expect(screenOf('/mangaDetail/1234?x=1'), '/mangaDetail');
    CrashReports.resetForTest();
    expect(screenOf('/'), '/');
    CrashReports.resetForTest();
    expect(screenOf(null), isNull);
  });
}
