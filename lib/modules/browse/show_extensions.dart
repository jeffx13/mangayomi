import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/browse/browse_screen.dart';
import 'package:mangayomi/modules/browse/providers/browse_initial_tab_provider.dart';

/// Where an empty page leads when it is extensions that are missing.
void showExtensionsPage(WidgetRef ref, BuildContext context, ItemType kind) {
  ref
      .read(browseInitialTabProvider.notifier)
      .request(BrowseTab(kind, BrowseTabKind.extensions));
  context.go('/browse');
}
