import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// Read from the wrong place, the room kept for the floating bar is silently
/// zero.
void main() {
  const reserved = 90.0;

  /// As in the library: a Scaffold with extendBody and a bottom bar, whose body
  /// holds a navigator and in it a screen with a Scaffold and bottom bar of its
  /// own.
  Widget shell({
    required void Function(double) onScreenInset,
    required void Function(double) onPushedInset,
  }) {
    return MediaQuery(
      data: const MediaQueryData(padding: EdgeInsets.only(bottom: reserved)),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Scaffold(
          extendBody: true,
          bottomNavigationBar: const SizedBox(height: reserved),
          body: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (context) => Scaffold(
                bottomNavigationBar: const SizedBox(height: 40),
                body: Builder(
                  builder: (inner) {
                    onScreenInset(MediaQuery.paddingOf(inner).bottom);
                    return TextButton(
                      onPressed: () => Navigator.of(inner).push(
                        MaterialPageRoute<void>(
                          builder: (pushed) {
                            onPushedInset(MediaQuery.paddingOf(pushed).bottom);
                            return const SizedBox();
                          },
                        ),
                      ),
                      child: const Text('open'),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('a screen with its own bottom bar cannot see the reservation', (
    tester,
  ) async {
    var screenInset = -1.0;
    await tester.pumpWidget(
      shell(onScreenInset: (v) => screenInset = v, onPushedInset: (_) {}),
    );
    await tester.pumpAndSettle();

    // Scaffold takes padding.bottom from its own body when it has a
    // bottomNavigationBar.
    expect(screenInset, 0);
  });

  testWidgets('a route pushed on the navigator can', (tester) async {
    var pushedInset = -1.0;
    await tester.pumpWidget(
      shell(onScreenInset: (_) {}, onPushedInset: (v) => pushedInset = v),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // The sheet is pushed here, a sibling of the screen rather than a child of
    // its Scaffold, so the shell's reservation is intact.
    expect(pushedInset, reserved);
  });

  testWidgets("the floating bar's room follows the shell toggle", (
    tester,
  ) async {
    var inset = -1.0;

    Future<void> pumpProbe(bool enabled) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            padding: EdgeInsets.only(bottom: reserved),
          ),
          child: FloatingNavigationScope(
            enabled: enabled,
            child: Builder(
              builder: (context) {
                inset = pageBottomInsets(context).bottom;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
    }

    // Without the floating bar, what covers the bottom is the system's own
    // bar: the page leaves its room, and none for a bar it does not have.
    await pumpProbe(false);
    expect(inset, reserved);

    await pumpProbe(true);
    expect(inset, reserved + 8);
  });

  testWidgets('a page leaves the system bar room below its last row', (
    tester,
  ) async {
    // Android draws the app edge to edge: a list with a padding of its own must
    // add the navigation buttons' height back.
    late EdgeInsets insets;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(padding: EdgeInsets.only(bottom: reserved)),
        child: Builder(
          builder: (context) {
            insets = pageInsets(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(insets, const EdgeInsets.only(bottom: reserved));
  });
}
