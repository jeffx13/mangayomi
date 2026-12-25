import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/modules/library/widgets/search_text_form_field.dart';
import 'package:mangayomi/modules/migration/services/mass_migration_match.dart';
import 'package:mangayomi/modules/title/widgets/migrate_source_row.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/discovery/title_match.dart';
import 'package:mangayomi/services/fetch_gate.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

class MigrationScreen extends ConsumerStatefulWidget {
  final Manga manga;
  final TrackSearch? trackSearch;
  const MigrationScreen({required this.manga, this.trackSearch, super.key});

  @override
  ConsumerState<MigrationScreen> createState() => _MigrationScreenScreenState();
}

class _MigrationScreenScreenState extends ConsumerState<MigrationScreen> {
  String _query = "";
  final _textEditingController = TextEditingController();
  late final List<Source> sourceList = [
    for (final source in sourceRepository.getUsableByItemType(
      widget.manga.itemType,
      pinnedOnly: ref.read(onlyIncludePinnedSourceStateProvider),
    ))
      if (!(source.isNsfw ?? false) || ref.read(showNSFWStateProvider)) source,
  ];
  // More at once floods the isolate pool and freezes slower devices.
  var _fetchGate = FetchGate(3);

  /// Counts the searches asked for, so that the same one again runs again.
  var _search = 0;
  // So that no later row steals the TV autofocus.
  bool _autofocusClaimed = false;
  bool _claimAutofocus() {
    if (_autofocusClaimed) return false;
    _autofocusClaimed = true;
    return true;
  }

  /// The title as it is searched for, without the source's dub mark.
  late final String _title = withoutDub(
    widget.manga.name ?? widget.manga.author ?? "",
  );

  /// What a source that finds nothing under [_title] is asked next.
  late final List<String> _otherNames = [
    for (final name in buildMassMigrationQueries(widget.manga))
      if (name != _title) name,
  ];

  @override
  void initState() {
    super.initState();
    _textEditingController.text = _title;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    final query = _query.isNotEmpty ? _query : _title;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.trackSearch == null ? l10n.migrate : l10n.add_to_library,
        ),
        leading: Container(),
        actions: [
          SeachFormTextField(
            onChanged: (value) {},
            onPressed: () {
              Navigator.pop(context);
            },
            onFieldSubmitted: (value) => setState(() {
              _query = value.trim();
              _search++;
              _fetchGate = FetchGate(3);
            }),
            onSuffixPressed: () {
              _textEditingController.clear();
              setState(() {
                _query = "";
              });
            },
            controller: _textEditingController,
            autofocus: false,
          ),
        ],
      ),
      body: query.isNotEmpty
          ? SuperListView.builder(
              padding: pageInsets(context),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              itemCount: sourceList.length,
              itemBuilder: (context, index) {
                final source = sourceList[index];
                return MigrationSourceRow(
                  // Per source too: siblings can't share a key.
                  key: ValueKey('$_search#$query#${source.id}'),
                  query: query,
                  // What was typed is searched as typed.
                  otherNames: _query.isEmpty ? _otherNames : const [],
                  manga: widget.manga,
                  source: source,
                  fetchGate: _fetchGate,
                  trackSearch: widget.trackSearch,
                  isFirst: index == 0,
                  claimAutofocus: isTv ? _claimAutofocus : null,
                );
              },
            )
          : Container(),
    );
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }
}
