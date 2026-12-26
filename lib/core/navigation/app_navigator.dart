import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// The welcome screens' own navigator. They stand in place of the router,
/// whose [navigatorKey] then has no context to open a dialog from.
final GlobalKey<NavigatorState> onboardingNavigatorKey =
    GlobalKey<NavigatorState>();

/// How providers, services and utils reach the widget tree, without importing
/// [navigatorKey] or a `BuildContext`.
class AppNavigator {
  const AppNavigator._();

  /// Whether there are pages to go to: not while the welcome is on show.
  static bool get ready => navigatorKey.currentContext != null;

  /// What a question asked from outside the widget tree goes over.
  static BuildContext? get context => navigatorKey.currentContext;

  /// Navigates to [location] from outside the widget tree. A no-op if there
  /// is currently no active navigator context (e.g. during startup).
  static void push(String location, {Object? extra}) {
    navigatorKey.currentContext?.push(location, extra: extra);
  }
}
