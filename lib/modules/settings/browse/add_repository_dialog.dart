import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/browse/browse_screen.dart';
import 'package:mangayomi/modules/browse/providers/browse_initial_tab_provider.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/extension_update.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:shiori/shiori.dart';

/// The button on the message that a repository was added: the extensions of
/// the first library, of those shown, that it has sources for.
List<ShioriToastAction> showExtensionsActions(
  WidgetRef ref,
  BuildContext context,
  Set<ItemType> kinds,
) {
  const libraries = {
    ItemType.manga: '/MangaLibrary',
    ItemType.anime: '/AnimeLibrary',
    ItemType.novel: '/NovelLibrary',
  };
  final hidden = ref.read(hideItemsStateProvider);
  final kind = ItemType.values
      .where((t) => kinds.contains(t) && !hidden.contains(libraries[t]))
      .firstOrNull;
  if (kind == null) return const [];
  // Taken now: the message outlives the page or dialog that shows it.
  final tab = ref.read(browseInitialTabProvider.notifier);
  final router = ref.read(routerProvider);
  return [
    ShioriToastAction(context.l10n.show, () {
      tab.request(BrowseTab(kind, BrowseTabKind.extensions));
      router.go('/browse');
    }),
  ];
}

Future<void> showAddRepoDialog(BuildContext page, WidgetRef ref) =>
    showDialog<void>(
      context: page,
      builder: (_) => _AddRepositoryDialog(page: page, ref: ref),
    );

bool _isWebUrl(String text) {
  final uri = Uri.tryParse(text);
  return uri != null &&
      uri.isAbsolute &&
      (uri.scheme == 'http' || uri.scheme == 'https');
}

class _AddRepositoryDialog extends StatefulWidget {
  const _AddRepositoryDialog({required this.page, required this.ref});

  /// The page that asked, and its ref, which outlive the dialog.
  final BuildContext page;
  final WidgetRef ref;

  @override
  State<_AddRepositoryDialog> createState() => _AddRepositoryDialogState();
}

class _AddRepositoryDialogState extends State<_AddRepositoryDialog> {
  final _field = TextEditingController();
  String _url = '';
  bool _adding = false;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  bool _added(String text) => widget.ref
      .read(allRepositoriesProvider)
      .any((r) => isSameRepo(r, Repo(jsonUrl: text)));

  Future<void> _add(String address) async {
    final ref = widget.ref;
    final page = widget.page;
    final l10n = context.l10n;
    void stay(String message) {
      setState(() => _adding = false);
      botToast(message);
    }

    setState(() => _adding = true);
    try {
      final info = await ref.read(
        getRepoInfosProvider(jsonUrl: address).future,
      );
      // Closed meanwhile: not wanted any more.
      if (!mounted) return;
      if (info == null) {
        stay(l10n.unsupported_repo);
        return;
      }
      final isNew = await addRepository(ref, info);
      if (!page.mounted || !mounted) return;
      botToast(
        isNew ? l10n.repo_added : l10n.repo_already_exists,
        actions: isNew
            ? showExtensionsActions(ref, context, info.kinds)
            : const [],
      );
    } catch (e, s) {
      recordError(e, stack: s, source: 'sourceRepositories');
      if (mounted) stay(l10n.repo_unreachable);
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final address = _url.trim();
    final isValid =
        address.isNotEmpty && _isWebUrl(address) && !_added(address);
    return ShioriDialog(
      title: l10n.add_repository,
      content: TextFormField(
        // Not on TV, where focus opens a full-screen keyboard over the buttons.
        autofocus: !isTv,
        keyboardType: TextInputType.url,
        controller: _field,
        onChanged: (value) => setState(() => _url = value),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return l10n.url_cannot_be_empty;
          }
          if (!_isWebUrl(value.trim())) return l10n.invalid_url_format;
          return _added(value) ? l10n.repo_already_exists : null;
        },
        autovalidateMode: AutovalidateMode.onUserInteraction,
        decoration: pasteDecoration(
          InputDecoration(
            labelText: l10n.repo_url,
            hintText: l10n.repo_url_hint,
            hintMaxLines: 2,
          ),
          _field,
          onPasted: (value) => setState(() => _url = value),
        ),
      ),
      actions: [
        ShioriButton.quiet(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context),
        ),
        if (_adding)
          const Padding(
            padding: EdgeInsets.all(ShioriSpace.s8),
            child: ShioriLoading.inline(),
          )
        else
          ShioriButton(
            label: l10n.add,
            onPressed: isValid ? () => _add(address) : null,
          ),
      ],
    );
  }
}
