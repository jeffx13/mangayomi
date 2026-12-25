import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/main_view/controllers/main_screen_lifecycle_mixin.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/auto_backup.dart';
import 'package:mangayomi/router/router.dart';
import 'package:material_ui/material_ui.dart';

class _Home extends ConsumerStatefulWidget {
  const _Home();

  @override
  ConsumerState<_Home> createState() => _HomeState();
}

class _HomeState extends ConsumerState<_Home> with MainScreenLifecycleMixin {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => watchBackups());
  }

  @override
  void dispose() {
    disposeLifecycleServices();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

void main() {
  testWidgets('a scheduled backup waits while something is played', (
    tester,
  ) async {
    var looked = 0;
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const _Home()),
        GoRoute(path: '/animePlayerView', builder: (_, _) => const SizedBox()),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          routerProvider.overrideWithValue(router),
          checkAndBackupProvider.overrideWith((ref) async => looked++),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    router.push('/animePlayerView');
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 5));
    expect(looked, 0);

    router.pop();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    expect(looked, 1);

    // Or the app is left with it still playing.
    router.push('/animePlayerView');
    await tester.pumpAndSettle();
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(looked, 2);

    await tester.pumpWidget(const SizedBox());
  });
}
