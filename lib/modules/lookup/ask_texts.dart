import 'package:intl/intl.dart' show NumberFormat;
import 'package:mangayomi/modules/lookup/ask_services.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// [short] where room is tight.
String askServiceName(BuildContext context, String id, {bool short = false}) =>
    switch (id) {
      '' => context.l10n.ask_ai,
      deviceService => context.l10n.ask_this_iphone,
      'computer' => context.l10n.ask_my_computer,
      'custom' => context.l10n.ask_other_address,
      'gemini' when short => 'Gemini',
      _ => aiService(id)?.name ?? id,
    };

/// Null where there is no such model to speak of.
String? askDeviceReason(BuildContext context, String state) {
  final l10n = context.l10n;
  return switch (state) {
    'off' => l10n.ask_device_off,
    'downloading' => l10n.ask_device_downloading,
    'device' => l10n.ask_device_ineligible,
    'unsupported' when isIOS => l10n.ask_device_old,
    _ => null,
  };
}

String askFailureText(
  BuildContext context,
  AiFailure f, {
  required String service,
  String model = '',
}) {
  final l10n = context.l10n;
  final name = askServiceName(context, service);
  if (service == deviceService) {
    if (askDeviceReason(context, f.kind) case final reason?) return reason;
    if (f.kind == 'language') return l10n.ask_device_language;
  }
  return switch (f.kind) {
    'noKey' => l10n.ask_fail_no_key(name),
    'incomplete' => l10n.ask_fail_incomplete(name),
    'key' => l10n.ask_fail_key(name),
    'credit' => l10n.ask_fail_credit(name),
    'plan' => l10n.ask_fail_plan(name, model),
    'access' => l10n.ask_fail_access(name, model),
    'limit' => '${askLimitText(context, f, name)} ${askLimitFrees(context, f)}',
    'network' => l10n.ask_fail_network(name),
    'timeout' => l10n.ask_fail_timeout(name),
    'blocked' => l10n.ask_fail_blocked(name),
    'model' => l10n.ask_fail_model(name, model),
    'tooLong' => l10n.ask_fail_too_long(name),
    'server' => l10n.ask_fail_server(name),
    'empty' => l10n.ask_fail_empty(name),
    'cut' => l10n.ask_fail_cut,
    'stopped' => l10n.ask_stopped,
    _ when f.detail.isEmpty => l10n.ask_fail_empty(name),
    _ => l10n.ask_fail_error(name, f.detail),
  };
}

/// Which limit it is, where the service [name] says.
String askLimitText(BuildContext context, AiFailure f, String name) {
  final l10n = context.l10n;
  final limit = f.limit;
  if (limit == null) return l10n.ask_limit_reached(name);
  return l10n.ask_limit_of(
    name,
    '${limit.tokens ? 'tokens' : 'requests'}_${limit.daily ? 'day' : 'minute'}',
    NumberFormat.decimalPattern(Localizations.localeOf(context).toLanguageTag())
        .format(limit.count),
  );
}

String askLimitFrees(BuildContext context, AiFailure f) {
  final l10n = context.l10n;
  return switch (f.retryAfter) {
    0 => l10n.ask_limit_try_later,
    final s when s < 90 => l10n.ask_limit_try_in(l10n.ask_model_seconds('$s')),
    final s when s < 3600 => l10n.ask_limit_try_in(
      l10n.duration_minutes((s / 60).ceil()),
    ),
    final s => l10n.ask_limit_try_in(l10n.duration_hours((s / 3600).ceil())),
  };
}

/// Said once on the card and always in Settings.
String askSentNote(BuildContext context, String service) {
  final l10n = context.l10n;
  return switch (service) {
    deviceService => l10n.ask_sent_device,
    'gemini' => l10n.ask_sent_gemini,
    'openrouter' => l10n.ask_sent_openrouter,
    'ovh' => l10n.ask_sent_ovh,
    'computer' || 'custom' => l10n.ask_sent_own,
    _ => l10n.ask_sent(askServiceName(context, service)),
  };
}
