import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/lookup/ask_answerers.dart';
import 'package:mangayomi/modules/lookup/ask_conversation.dart';
import 'package:mangayomi/modules/lookup/ask_models_sheet.dart';
import 'package:mangayomi/modules/lookup/ask_services.dart';
import 'package:mangayomi/modules/lookup/ask_settings.dart';
import 'package:mangayomi/modules/lookup/ask_texts.dart';
import 'package:mangayomi/modules/lookup/lookup_field.dart';
import 'package:mangayomi/modules/lookup/lookup_keys.dart';
import 'package:mangayomi/modules/lookup/model_ratings_file.dart';
import 'package:mangayomi/modules/lookup/translate_language.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mangayomi/utils/platform_utils.dart';

class AskAddService extends ConsumerStatefulWidget {
  const AskAddService({super.key});

  @override
  ConsumerState<AskAddService> createState() => _AskAddServiceState();
}

class _AskAddServiceState extends ConsumerState<AskAddService>
    with AskDeviceWatch {
  @override
  Widget build(BuildContext context) {
    final o = ref.watch(bookReaderOptionsProvider);
    final l10n = context.l10n;
    final ready = askServicesReady(o, device ?? '');
    final reason = isIOS ? askDeviceReason(context, device ?? '') : null;
    Widget row(String id, [String? about]) => ShioriSettingRow(
      title: askServiceName(context, id),
      subtitle: about,
      value: ready.contains(id) ? l10n.ask_ready : null,
      arrow: true,
      onTap: () => openAskPage(context, service: id),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShioriSettingsGroup(
          title: l10n.ask_group_free_all,
          children: [
            if (reason != null)
              ShioriSettingRow(
                title: l10n.ask_this_iphone,
                subtitle: reason,
                enabled: false,
              ),
            row('ovh', l10n.ask_no_key_about),
            for (final id in ['gemini', 'groq', 'openrouter'])
              row(id, l10n.ask_with_free_key),
          ],
        ),
        ShioriSettingsGroup(
          title: l10n.ask_group_paid,
          children: [
            row('openai', 'ChatGPT'),
            row('anthropic', 'Claude'),
            row('deepseek'),
            row('zai'),
          ],
        ),
        ShioriSettingsGroup(
          title: l10n.ask_group_own,
          children: [row('computer', 'Ollama, LM Studio'), row('custom')],
        ),
      ],
    );
  }
}

class AskServicePage extends ConsumerStatefulWidget {
  const AskServicePage(this.id, {super.key});
  final String id;

  @override
  ConsumerState<AskServicePage> createState() => _AskServicePageState();
}

class _AskServicePageState extends ConsumerState<AskServicePage>
    with AskDeviceWatch {
  /// Only the latest test's outcome is shown.
  int _run = 0;
  bool _testing = false;
  ({AiFailure? failure, String seconds, String model})? _result;

  /// A key typed here and yet to work may be for an address still being typed.
  /// Any other is its server's alone.
  bool _newKey = false;

  String get _id => widget.id;

  /// Not `ref`: a field hands on what was typed while the page is torn down.
  late ProviderContainer _container;
  late String _keyFailed, _language;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _container = ProviderScope.containerOf(context);
    _keyFailed = context.l10n.book_translator_key_failed;
    _language = languageCodeOf(Localizations.localeOf(context));
  }

  List<Map<String, String>> _question() => askCheckQuestion(
    language: _language,
    long: _container.read(bookReaderOptionsProvider).askLong,
  );

  Future<void> _test() async {
    final run = ++_run;
    final id = _id;
    final options = _container.read(bookReaderOptionsProvider.notifier);
    final config = askConfig(_container.read(bookReaderOptionsProvider), id)!;
    if (mounted) {
      setState(() {
        _testing = true;
        _result = null;
      });
    }
    AiFailure? failure;
    var took = Duration.zero;
    if (!config.ready) {
      failure = AiFailure(
        config.service.needsKey && config.key.isEmpty ? 'noKey' : 'incomplete',
      );
    } else {
      await loadModelRatings();
      (:failure, :took) = await aiAnswers(config, _question());
      keepTried(_container, config, failure, took);
    }
    final seconds = (took.inMilliseconds / 1000).toStringAsFixed(1);
    if (run != _run) return;
    if (failure == null) _newKey = false;
    if (failure == null && await deviceModelState() != 'available') {
      options.set((x) {
        if (askServiceId(x).isEmpty) useAskService(x, id);
      });
    }
    if (!mounted || run != _run) return;
    setState(() {
      _testing = false;
      _result = (failure: failure, seconds: seconds, model: config.model);
    });
  }

  Future<void> _storeKey(String value) async {
    _newKey = true;
    if (!await LookupKeys.set(LookupKeys.ask(_id), value)) {
      botToast(_keyFailed);
    }
    await _test();
  }

  void _storeAddress(String value) {
    final id = _id;
    final options = _container.read(bookReaderOptionsProvider.notifier);
    String host(String url) =>
        Uri.tryParse(AiConfig(aiService(id)!, url: url).url)?.host ?? '';
    // A provider refuses changes while the tree is torn down.
    unawaited(
      Future(() {
        final o = _container.read(bookReaderOptionsProvider);
        final was = host(id == 'computer' ? o.askComputerUrl : o.aiUrl);
        // Gone before whoever would send it there hears of the address.
        if (!_newKey && was.isNotEmpty && was != host(value)) {
          unawaited(LookupKeys.set(LookupKeys.ask(id), ''));
        }
        options.set(
          (x) => id == 'computer'
              ? x.askComputerUrl = value.trim()
              : x.aiUrl = value.trim(),
        );
        return _test();
      }),
    );
  }

  Future<void> _pickModel() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (await changeAskModel(context, _id) && mounted) await _test();
  }

  Future<void> _remove() async {
    final l10n = context.l10n;
    final name = askServiceName(context, _id);
    final options = ref.read(bookReaderOptionsProvider.notifier);
    FocusManager.instance.primaryFocus?.unfocus();
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final id = _id;
    final o = ref.read(bookReaderOptionsProvider);
    final key = LookupKeys.get(LookupKeys.ask(id));
    final used = askServiceId(o) == id;
    final (computer, url, model) = (o.askComputerUrl, o.aiUrl, o.aiModel);
    final picked = o.askModels[id];
    final (chosen, added) = (o.askService, o.askAdded.contains(id));
    setState(() {
      _run++;
      _testing = false;
      _result = null;
    });
    options.set((x) {
      if (id == 'computer') x.askComputerUrl = '';
      if (id == 'custom') {
        x
          ..aiUrl = ''
          ..aiModel = '';
      }
      x
        ..askModels = ({...x.askModels}..remove(id))
        ..askAdded = [...x.askAdded.where((a) => a != id)];
      if (used) x.askService = '';
    });
    await LookupKeys.set(LookupKeys.ask(id), '');
    botToast(
      l10n.ask_removed(name),
      second: 10,
      actions: [
        ShioriToastAction(l10n.undo, () {
          options.set((x) {
            if (id == 'computer') x.askComputerUrl = computer;
            if (id == 'custom') {
              x
                ..aiUrl = url
                ..aiModel = model;
            }
            if (picked != null) x.askModels = {...x.askModels, id: picked};
            if (added) x.askAdded = {...x.askAdded, id}.toList();
            if (used) x.askService = chosen;
          });
          unawaited(LookupKeys.set(LookupKeys.ask(id), key));
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final o = ref.watch(bookReaderOptionsProvider);
    final l10n = context.l10n;
    final c = context.shiori.color;
    final id = _id;
    final service = aiService(id)!;
    final config = askConfig(o, id)!;
    final name = askServiceName(context, id);
    final used = serviceInUse(o) == id;
    final key = LookupKeys.get(LookupKeys.ask(id));
    final address = id == 'computer' ? o.askComputerUrl : o.aiUrl;
    final removable =
        key.isNotEmpty ||
        service.ownAddress && address.isNotEmpty ||
        o.askModels.containsKey(id) ||
        id == 'custom' && o.aiModel.isNotEmpty ||
        o.askAdded.contains(id) ||
        o.askService == id;
    Widget padded(Widget child) => Padding(
      padding: const EdgeInsets.fromLTRB(
        ShioriSpace.s16,
        ShioriSpace.s8,
        ShioriSpace.s16,
        0,
      ),
      child: child,
    );
    final note = context.shiori.text.meta.copyWith(color: c.fgMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (service.ownAddress)
          ShioriSettingsGroup(
            title: l10n.book_translator_url,
            children: [
              LookupField(
                key: ValueKey('$id-url-$address'),
                label: l10n.book_translator_url,
                hint: id == 'computer'
                    ? 'http://192.168.1.10:11434/v1'
                    : 'https://api.openai.com/v1',
                keyboard: TextInputType.url,
                initial: address,
                onChanged: _storeAddress,
              ),
            ],
          ),
        if (service.takesKey)
          ShioriSettingsGroup(
            title: service.needsKey
                ? l10n.book_translator_key
                : l10n.ask_key_optional,
            children: [
              LookupField(
                key: ValueKey('$id-key-$keysRead-$key'),
                label: l10n.book_translator_key,
                secret: true,
                paste: true,
                initial: key,
                onChanged: _storeKey,
              ),
            ],
          ),
        if (_testing || _result != null) padded(_outcome(context)),
        if (service.keyPage.isNotEmpty)
          padded(
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ShioriButton.secondary(
                label: service.group == AiGroup.free
                    ? l10n.ask_get_free_key
                    : l10n.ask_get_key,
                icon: Symbols.open_in_new_rounded,
                maxLines: 2,
                onPressed: () => launchUrl(
                  Uri.parse(service.keyPage),
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ),
          ),
        ShioriSettingsGroup(
          title: l10n.book_translator_model,
          children: [
            ShioriSettingRow(
              title: config.model.isEmpty
                  ? l10n.ask_choose_model
                  : config.model,
              value: config.model.isNotEmpty && config.model == service.model
                  ? l10n.ask_suggested
                  : null,
              arrow: true,
              onTap: () => _pickModel(),
            ),
          ],
        ),
        if (!used)
          padded(
            ShioriButton(
              label: l10n.ask_use_service(name),
              expand: true,
              maxLines: 2,
              onPressed: config.ready
                  ? () {
                      FocusManager.instance.primaryFocus?.unfocus();
                      ref
                          .read(bookReaderOptionsProvider.notifier)
                          .set((x) => useAskService(x, id));
                    }
                  : null,
            ),
          ),
        padded(Text(askSentNote(context, id), style: note)),
        if (service.takesKey)
          padded(Text(l10n.book_translator_keys_stay, style: note)),
        if (removable)
          padded(
            ShioriButton.secondary(
              label: l10n.ask_remove_service(name),
              icon: Symbols.delete_rounded,
              expand: true,
              maxLines: 2,
              onPressed: _remove,
            ),
          ),
      ],
    );
  }

  Widget _outcome(BuildContext context) {
    final l10n = context.l10n;
    final c = context.shiori.color;
    final result = _result;
    final failure = result?.failure;
    final text = result == null
        ? l10n.ask_testing
        : failure == null
        ? l10n.ask_works(askServiceName(context, _id), result.seconds)
        : askFailureText(context, failure, service: _id, model: result.model);
    final detail = failure == null || failure.kind == 'error'
        ? ''
        : failure.detail;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: ShioriSpace.s8,
        children: [
          SizedBox.square(
            dimension: 20,
            child: result == null
                ? const CircularProgressIndicator(strokeWidth: 2)
                : Icon(
                    failure == null
                        ? Symbols.check_circle_rounded
                        : Symbols.error_rounded,
                    size: 20,
                    fill: 1,
                    color: failure == null
                        ? c.accentInk
                        : Theme.of(context).colorScheme.error,
                  ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: context.shiori.text.body),
                if (detail.isNotEmpty)
                  SelectableText(
                    detail,
                    style: context.shiori.text.meta.copyWith(color: c.fgMuted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
