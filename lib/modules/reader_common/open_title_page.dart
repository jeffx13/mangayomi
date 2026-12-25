import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// From a reader to the page of title [id]: back to it where the reader was
/// opened over it, else in the reader's place.
void openTitlePage(BuildContext context, int id) {
  const location = '/manga-reader/detail';
  final matches = GoRouter.of(context)
      .routerDelegate
      .currentConfiguration
      .matches
      .whereType<ImperativeRouteMatch>()
      .where((m) => m.matches.uri.path == location && m.matches.extra == id);
  if (matches.isEmpty) return context.pushReplacement(location, extra: id);
  // Told by the page's key: the router gives it no name.
  final under = matches.last.pageKey;
  Navigator.of(context).popUntil(
    (route) => (route.settings as Page?)?.key == under || route.isFirst,
  );
}
