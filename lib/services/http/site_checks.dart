import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:mangayomi/core/navigation/app_navigator.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The site of [url] as people name it: its host without "www.".
String siteOf(String url) =>
    Uri.parse(url).host.replaceFirst(RegExp(r'^www\.'), '');

final siteChecks = SiteChecks();

/// What asks the site again. [page] is null but for one that says itself that
/// the site wants a person: whether it is on show.
typedef _Waiting = ({VoidCallback again, bool? page});

class _Check {
  _Check(this.url);

  /// What was asked when the site wanted a person.
  final String url;

  /// By the id of a title in the library, or by whatever else waits.
  final waiting = <Object, _Waiting>{};

  /// Whether no page said it yet.
  var untold = false;

  /// Whether the app may try once more to pass it by itself.
  var mayTry = false;

  int get titles => waiting.keys.whereType<int>().length;
  bool get onPage => waiting.values.any((w) => w.page ?? false);
  bool get wantsMessage =>
      !onPage && (untold || waiting.values.any((w) => w.page == null));
}

/// The sites that want to know that a person is asking, where the app could
/// not pass by itself. A page with nothing else to show says so; else a message
/// stands until it is tapped. What waits asks again once the check is passed.
class SiteChecks {
  final _checks = <String, _Check>{};

  /// Those whose message was turned down, which no picture brings back.
  final _turnedDown = <String>{};

  final _told = ValueNotifier<({String site, int titles})?>(null);
  VoidCallback? _close;
  Timer? _soon;

  _Check _of(String url) => _checks[siteOf(url)] ??= _Check(url);

  /// [url] was answered with a check that the app could not pass by itself.
  void met(String url) {
    _of(url)
      ..untold = true
      ..mayTry = false;
    // A page that says it itself comes a moment later.
    _soon ??= Timer(ShioriMotion.exitSlow, _tell);
  }

  /// [met] by a picture, of which one page may ask for many.
  void metByPicture(String url, VoidCallback again) {
    if (_turnedDown.contains(siteOf(url))) return;
    met(url);
    _of(url).waiting[url] = (again: again, page: null);
  }

  /// Whether a person is asked to pass the check of [url]'s site, so that
  /// trying it by itself is in vain.
  bool waitsForPerson(String url) => !(_checks[siteOf(url)]?.mayTry ?? true);

  /// Lets the app try once more to pass [url]'s check by itself.
  void tryAgain(String url) => _checks[siteOf(url)]?.mayTry = true;

  /// Runs [again] once [url]'s site lets the app in, unless what this returns is
  /// called first. The message counts the titles of the library among those who
  /// wait, by their id. [page] is for a page that says it itself: whether it is
  /// on show.
  VoidCallback waitFor(
    String url,
    VoidCallback again, {
    Object? who,
    bool? page,
  }) {
    final check = _of(url);
    final key = who ?? Object();
    final waiting = (again: again, page: page);
    check.waiting[key] = waiting;
    // Never while a page is being built.
    scheduleMicrotask(_tell);
    return () {
      if (check.waiting[key] != waiting) return;
      check.waiting.remove(key);
      scheduleMicrotask(_tell);
    };
  }

  /// Shows [url]'s check in the web view, which closes once it is passed; true
  /// when it was.
  Future<bool> open(String url) async {
    final context = navigatorKey.currentContext;
    if (context == null) return false;
    final pages = [
      for (final (:again, :page) in [...?_checks[siteOf(url)]?.waiting.values])
        if (page ?? false) again,
    ];
    _hide();
    final passed = await context.push<bool>(
      '/mangawebview',
      extra: {'url': url, 'title': '', 'check': true},
    );
    if (passed ?? false) {
      pass(url);
      return true;
    }
    // Passed in a way the app can't see, maybe: the page it was opened from tries.
    tryAgain(url);
    for (final again in pages) {
      again();
    }
    _tell();
    return false;
  }

  /// [url]'s site lets the app in, and with its cookies those above and below
  /// it.
  @visibleForTesting
  void pass(String url) {
    final site = siteOf(url);
    final sites = [
      for (final other in _checks.keys)
        if (other == site ||
            other.endsWith('.$site') ||
            site.endsWith('.$other'))
          other,
    ];
    final waiting = [
      for (final site in sites) ..._checks.remove(site)!.waiting.values,
    ];
    _turnedDown.removeAll(sites);
    for (final (:again, page: _) in waiting) {
      again();
    }
    _tell();
  }

  void _turnDown(String site) {
    _turnedDown.add(site);
    _checks[site]
      ?..untold = false
      ..waiting.removeWhere((_, waiting) => waiting.page == null);
    _tell();
  }

  void _hide() {
    _soon?.cancel();
    _soon = null;
    _close?.call();
    _close = null;
  }

  /// The message for the first site that wants one, or none.
  void _tell() {
    for (final check in _checks.values) {
      if (check.onPage) check.untold = false;
    }
    _checks.removeWhere((_, check) => !check.untold && check.waiting.isEmpty);
    final next = _checks.entries
        .where((check) => check.value.wantsMessage)
        .firstOrNull;
    if (next == null) return _hide();
    _soon?.cancel();
    _soon = null;
    _told.value = (site: next.key, titles: next.value.titles);
    _close ??= standingCard(
      (_) => ValueListenableBuilder(
        valueListenable: _told,
        builder: (_, told, _) {
          final (:site, :titles) = told!;
          return ShioriAskToast(
            icon: Symbols.shield_person_rounded,
            title: localizedMessage((l10n) => l10n.site_check_title(site)),
            message: titles == 0
                ? null
                : localizedMessage((l10n) => l10n.site_check_waiting(titles)),
            action: ShioriToastAction(
              localizedMessage((l10n) => l10n.open),
              () => unawaited(open(_checks[site]!.url)),
              semanticLabel: localizedMessage((l10n) => l10n.site_check_open),
            ),
            closeLabel: localizedMessage((l10n) => l10n.dismiss),
            onClose: () => _turnDown(site),
          );
        },
      ),
    );
  }

  @visibleForTesting
  void forget() {
    _checks.clear();
    _turnedDown.clear();
    _hide();
  }
}

/// Asks [again] once the site of [url] lets the app in, as long as this is
/// there. One that [says] so itself spares the message while it is on show.
class AfterSiteCheck extends StatefulWidget {
  const AfterSiteCheck({
    super.key,
    required this.url,
    required this.again,
    this.says = false,
    required this.child,
  });

  /// Null while nothing waits for a check.
  final String? url;
  final VoidCallback again;
  final bool says;
  final Widget child;

  @override
  State<AfterSiteCheck> createState() => _AfterSiteCheckState();
}

class _AfterSiteCheckState extends State<AfterSiteCheck> {
  VoidCallback? _leave;

  void _wait() {
    _leave?.call();
    _leave = switch (widget.url) {
      null => null,
      final url => siteChecks.waitFor(url, () {
        if (mounted) widget.again();
      }, page: widget.says ? TickerMode.valuesOf(context).enabled : null),
    };
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _wait();
  }

  @override
  void didUpdateWidget(AfterSiteCheck old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url || old.says != widget.says) _wait();
  }

  @override
  void dispose() {
    _leave?.call();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
