import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/player/find_subtitles/subtitle_providers.dart';
import 'package:mangayomi/modules/player/find_subtitles/trouble_words.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/subtitles/subtitle_keys.dart';
import 'package:mangayomi/services/subtitles/subtitle_options.dart';
import 'package:mangayomi/services/subtitles/subtitle_source.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:url_launcher/url_launcher.dart';

/// Settings > Player's rows for the subtitle search: whether the next episode
/// takes its own, and the keys of the sources that ask for one.
class SubtitleSearchRows extends StatefulWidget {
  const SubtitleSearchRows({super.key});

  @override
  State<SubtitleSearchRows> createState() => _SubtitleSearchRowsState();
}

class _SubtitleSearchRowsState extends State<SubtitleSearchRows> {
  late var _options = SubtitleOptions.read();
  var _kept = <SubtitleSourceId, bool>{};

  @override
  void initState() {
    super.initState();
    unawaited(_read());
  }

  Future<void> _read() async {
    final kept = {
      for (final source in SubtitleKeys.sources)
        source: (await SubtitleKeys.read(source)).isNotEmpty,
    };
    if (mounted) setState(() => _kept = kept);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        ShioriSettingsGroup(
          children: [
            ShioriSwitchRow(
              title: l10n.subtitle_by_itself,
              value: _options.byItself,
              onChanged: (on) {
                setState(() => _options = _options.copyWith(byItself: on));
                unawaited(_options.save());
              },
            ),
          ],
        ),
        ShioriSettingsGroup(
          title: l10n.subtitle_keys,
          children: [
            for (final source in SubtitleKeys.sources)
              ShioriSettingRow(
                title: source.label,
                value: switch (_kept[source]) {
                  true => l10n.subtitle_key_added,
                  false => l10n.subtitle_key_missing,
                  null => null,
                },
                arrow: true,
                onTap: () async {
                  await showSubtitleKeySheet(context, source);
                  await _read();
                },
              ),
          ],
        ),
      ],
    );
  }
}

/// A source's key: typed or pasted, checked at once, and removed again. True
/// once it changed.
Future<bool> showSubtitleKeySheet(
  BuildContext context,
  SubtitleSourceId source,
) async =>
    await showShioriSheet<bool>(
      context,
      title: source.label,
      builder: (_) => _KeySheet(source),
    ) ??
    false;

class _KeySheet extends ConsumerStatefulWidget {
  const _KeySheet(this.source);

  final SubtitleSourceId source;

  @override
  ConsumerState<_KeySheet> createState() => _KeySheetState();
}

class _KeySheetState extends ConsumerState<_KeySheet> {
  final _field = TextEditingController();
  bool _stored = false, _checking = false;
  String? _refused;

  @override
  void initState() {
    super.initState();
    unawaited(
      SubtitleKeys.read(widget.source).then((key) {
        if (!mounted || key.isEmpty || _field.text.isNotEmpty) return;
        setState(() {
          _field.text = key;
          _stored = true;
        });
      }),
    );
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  Future<void> _keep() async {
    final key = _field.text.trim();
    if (key.isEmpty || _checking) return;
    setState(() {
      _checking = true;
      _refused = null;
    });
    final failure = await SubtitleKeys.check(
      widget.source,
      key,
      net: ref.read(subtitleNetProvider),
    );
    if (!mounted) return;
    if (failure?.trouble
        case ServiceTrouble.keyRefused || ServiceTrouble.refused) {
      setState(() {
        _checking = false;
        _refused = troubleWord(context.l10n, failure!.trouble);
      });
      return;
    }
    final written = await SubtitleKeys.write(widget.source, key);
    if (!mounted) return;
    if (!written) {
      setState(() => _checking = false);
      botToast(context.l10n.failed);
      return;
    }
    if (failure != null) botToast(context.l10n.subtitle_key_unchecked);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ShioriSpace.s16,
        0,
        ShioriSpace.s16,
        ShioriSpace.s16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ShioriSpace.s8,
        children: [
          TextField(
            controller: _field,
            autocorrect: false,
            enableSuggestions: false,
            onSubmitted: (_) => _keep(),
            decoration: pasteDecoration(
              InputDecoration(hintText: l10n.subtitle_key, errorText: _refused),
              _field,
              onPasted: (_) => _keep(),
              trailing: _checking
                  ? const Padding(
                      padding: EdgeInsets.all(ShioriSpace.s12),
                      child: ShioriLoading.inline(),
                    )
                  : null,
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ShioriButton.secondary(
              label: l10n.ask_get_key,
              icon: Symbols.open_in_new_rounded,
              onPressed: () => launchUrl(
                Uri.parse(widget.source.key!),
                mode: LaunchMode.externalApplication,
              ),
            ),
          ),
          ShioriButton(label: l10n.save, onPressed: _keep),
          if (_stored)
            ShioriButton.quiet(
              label: l10n.remove,
              destructive: true,
              onPressed: () async {
                await SubtitleKeys.write(widget.source, '');
                if (context.mounted) Navigator.pop(context, true);
              },
            ),
        ],
      ),
    );
  }
}
