import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

import 'package:mangayomi/modules/player/widgets/settings/settings_home.dart';
import 'package:mangayomi/modules/player/widgets/settings/settings_rows.dart';

typedef SettingsSectionBuilder = Widget Function(BuildContext context);

/// What an entry is set to, handed to [show] again whenever it changes.
typedef SettingsValue = Widget Function(
  BuildContext context,
  Widget Function(String value) show,
);

/// [featured] entries are the home's boxes, [more] ones are behind
/// "More settings".
class DrilldownSection {
  /// What [SettingsDrilldown.opened] names it by.
  final Object? id;
  final String label;

  /// In a box's place for [label].
  final String? shortLabel;
  final IconData icon;

  /// In a box's place for [icon].
  final Widget? glyph;
  final SettingsValue? value;
  final SettingsSectionBuilder? contentBuilder;
  final ValueChanged<BuildContext>? onTap;

  /// Whether [onTap] opens something, which an arrow says.
  final bool leads;
  final ValueListenable<bool>? toggle;
  final ValueChanged<bool>? onToggle;
  final bool featured;
  final bool more;

  const DrilldownSection({
    this.id,
    required this.label,
    required this.icon,
    this.shortLabel,
    this.glyph,
    this.contentBuilder,
    this.onTap,
    this.leads = false,
    this.value,
    this.toggle,
    this.onToggle,
    this.featured = false,
    this.more = false,
  }) : assert(
         (contentBuilder != null ? 1 : 0) +
                 (onTap != null ? 1 : 0) +
                 (toggle != null ? 1 : 0) ==
             1,
         'Provide one of contentBuilder, onTap or toggle',
       ),
       assert(toggle == null || onToggle != null, 'A toggle needs onToggle');
}

/// Fast exit curve: old page fades out cleanly between t = 1.0 and 0.45.
class _FastExitFadeCurve extends Curve {
  const _FastExitFadeCurve();

  @override
  double transformInternal(double t) {
    if (t <= 0.45) return 0.0;
    final p = (t - 0.45) / 0.55;
    return Curves.easeInQuad.transform(p);
  }
}

/// Smooth entrance curve: new page begins fading in at t = 0.15 with easeOutCubic.
class _SmoothEnterFadeCurve extends Curve {
  const _SmoothEnterFadeCurve();

  @override
  double transformInternal(double t) {
    if (t <= 0.15) return 0.0;
    final p = (t - 0.15) / 0.85;
    return Curves.easeOutCubic.transform(p);
  }
}

class _DrilldownHeader extends StatelessWidget {
  final String title;
  final bool showBack;
  final bool forward;
  final VoidCallback onBack;
  final VoidCallback onClose;

  const _DrilldownHeader({
    required this.title,
    required this.showBack,
    required this.forward,
    required this.onBack,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final onSurface = context.shiori.color.fg;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        ShioriSpace.s4,
        ShioriSpace.s4,
        ShioriSpace.s8,
        ShioriSpace.s4,
      ),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            AnimatedSwitcher(
              duration: ShioriMotion.enter,
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeOutCubic,
              transitionBuilder: (child, animation) {
                return SizeTransition(
                  axis: Axis.horizontal,
                  alignment: AlignmentDirectional.centerStart,
                  sizeFactor: animation,
                  child: FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(
                        begin: 0.8,
                        end: 1.0,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                );
              },
              child: showBack
                  ? IconButton(
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      key: const ValueKey('back-button'),
                      onPressed: onBack,
                      color: onSurface,
                      iconSize: 20,
                      icon: const BackButtonIcon(),
                      splashRadius: 20,
                      padding: const EdgeInsets.all(ShioriSpace.s12),
                      constraints: BoxConstraints(
                        minWidth: context.shiori.density.minTarget,
                        minHeight: context.shiori.density.minTarget,
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('no-back')),
            ),
            SizedBox(width: showBack ? ShioriSpace.s4 : ShioriSpace.s12),
            Expanded(
              child: AnimatedSwitcher(
                duration: ShioriMotion.standard,
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeOutCubic,
                layoutBuilder: (currentChild, previousChildren) {
                  return Stack(
                    alignment: AlignmentDirectional.centerStart,
                    children: [...previousChildren, ?currentChild],
                  );
                },
                transitionBuilder: (child, animation) {
                  final isIncoming = child.key == ValueKey(title);
                  final offsetTween = isIncoming
                      ? (forward
                            ? Tween<Offset>(
                                begin: const Offset(0.16, 0.0),
                                end: Offset.zero,
                              )
                            : Tween<Offset>(
                                begin: const Offset(-0.16, 0.0),
                                end: Offset.zero,
                              ))
                      : (forward
                            ? Tween<Offset>(
                                begin: const Offset(-0.16, 0.0),
                                end: Offset.zero,
                              )
                            : Tween<Offset>(
                                begin: const Offset(0.16, 0.0),
                                end: Offset.zero,
                              ));

                  final opacity = isIncoming
                      ? CurvedAnimation(
                          parent: animation,
                          curve: const _SmoothEnterFadeCurve(),
                        )
                      : CurvedAnimation(
                          parent: animation,
                          curve: const _FastExitFadeCurve(),
                          reverseCurve: const _FastExitFadeCurve(),
                        );

                  return SlideTransition(
                    position: offsetTween.animate(animation),
                    textDirection: Directionality.of(context),
                    child: FadeTransition(opacity: opacity, child: child),
                  );
                },
                child: FittedBox(
                  key: ValueKey(title),
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    style: context.shiori.text.section.copyWith(
                      fontWeight: FontWeight.w700,
                      color: onSurface,
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: onClose,
              icon: Icon(
                Symbols.close_rounded,
                fill: 1,
                color: onSurface,
                size: 20,
              ),
              splashRadius: 20,
              padding: const EdgeInsets.all(ShioriSpace.s12),
              constraints: BoxConstraints(
                minWidth: context.shiori.density.minTarget,
                minHeight: context.shiori.density.minTarget,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gives a section of the active [SettingsDrilldown] what it does once an
/// option is picked in it: back to the settings list, or closing.
class SettingsDrilldownScope extends InheritedWidget {
  final VoidCallback done;

  const SettingsDrilldownScope({
    super.key,
    required this.done,
    required super.child,
  });

  static SettingsDrilldownScope? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<SettingsDrilldownScope>();
  }

  @override
  bool updateShouldNotify(covariant SettingsDrilldownScope oldWidget) =>
      oldWidget.done != done;
}

/// Settings as a single browsable list with animated drilldown navigation.
class SettingsDrilldown extends StatefulWidget {
  final String title;
  final List<DrilldownSection> entries;

  /// The section shown at once, by its id; the list without one.
  final Object? opened;
  final VoidCallback onClose;

  /// A panel beside the video stays open to show the change.
  final bool pickReturnsHome;

  /// The most the body may take before it scrolls; most of the screen's
  /// height when null.
  final double? maxBodyHeight;

  /// Whether the home stands without its title and close button, under a
  /// sheet's handle.
  final bool headlessHome;

  const SettingsDrilldown({
    super.key,
    required this.title,
    required this.entries,
    required this.onClose,
    this.opened,
    this.pickReturnsHome = false,
    this.maxBodyHeight,
    this.headlessHome = false,
  });

  @override
  State<SettingsDrilldown> createState() => _SettingsDrilldownState();
}

class _SettingsDrilldownState extends State<SettingsDrilldown> {
  late int? _active = _indexOf(widget.opened);
  bool _forward = true;

  /// Whether "More settings" is open, or the section opened from it.
  bool _all = false;

  int? _indexOf(Object? id) {
    if (id == null) return null;
    final at = widget.entries.indexWhere(
      (entry) => entry.id == id && entry.contentBuilder != null,
    );
    return at < 0 ? null : at;
  }

  @override
  void didUpdateWidget(SettingsDrilldown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.opened != oldWidget.opened) {
      final next = _indexOf(widget.opened);
      if (next != _active) {
        _forward = next != null;
        _active = next;
      }
    }
  }

  /// Back to the list the open section came from, and from "More settings"
  /// to the first one.
  void _goBack() => setState(() {
    _forward = false;
    if (_active == null) _all = false;
    _active = null;
  });

  void _open(int index) {
    if (_active != index) {
      setState(() {
        _forward = true;
        _active = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = _active;
    final isDirectShortcut = widget.opened != null;
    final currentKey = active != null
        ? ValueKey('section-$active')
        : ValueKey(_all ? 'all' : 'home');
    final home = active == null && !_all;

    final media = MediaQuery.of(context);
    // What is left above the keyboard, under the sheet's handle and header.
    final room =
        media.size.height -
        media.viewInsets.bottom -
        media.padding.top -
        (ShioriSpace.s24 + ShioriSpace.s48 + ShioriSpace.s16);
    final maxBodyHeight =
        widget.maxBodyHeight ?? math.min(media.size.height * 0.72, room);

    return SettingsDrilldownScope(
      done: widget.pickReturnsHome && !isDirectShortcut
          ? _goBack
          : widget.onClose,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!home || !widget.headlessHome) ...[
            _DrilldownHeader(
              title: active != null
                  ? widget.entries[active].label
                  : _all
                  ? context.l10n.more_settings
                  : widget.title,
              showBack: !isDirectShortcut && !home,
              forward: _forward,
              onBack: _goBack,
              onClose: widget.onClose,
            ),
            Divider(
              height: 1,
              color: context.shiori.color.hairline.withValues(alpha: 0.15),
            ),
          ],
          ClipRect(
            child: AnimatedSize(
              duration: ShioriMotion.standard,
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: ShioriMotion.standard,
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeOutCubic,
                layoutBuilder: (currentChild, previousChildren) {
                  return Stack(
                    alignment: Alignment.topCenter,
                    clipBehavior: Clip.hardEdge,
                    children: <Widget>[
                      ...previousChildren.map(
                        (child) =>
                            Positioned(top: 0, left: 0, right: 0, child: child),
                      ),
                      ?currentChild,
                    ],
                  );
                },
                transitionBuilder: (child, animation) {
                  final isIncoming = child.key == currentKey;
                  final offsetTween = isIncoming
                      ? (_forward
                            ? Tween<Offset>(
                                begin: const Offset(0.20, 0.0),
                                end: Offset.zero,
                              )
                            : Tween<Offset>(
                                begin: const Offset(-0.20, 0.0),
                                end: Offset.zero,
                              ))
                      : (_forward
                            ? Tween<Offset>(
                                begin: const Offset(-0.20, 0.0),
                                end: Offset.zero,
                              )
                            : Tween<Offset>(
                                begin: const Offset(0.20, 0.0),
                                end: Offset.zero,
                              ));

                  final opacity = isIncoming
                      ? CurvedAnimation(
                          parent: animation,
                          curve: const _SmoothEnterFadeCurve(),
                        )
                      : CurvedAnimation(
                          parent: animation,
                          curve: const _FastExitFadeCurve(),
                          reverseCurve: const _FastExitFadeCurve(),
                        );

                  return SlideTransition(
                    position: offsetTween.animate(animation),
                    textDirection: Directionality.of(context),
                    child: FadeTransition(opacity: opacity, child: child),
                  );
                },
                child: ConstrainedBox(
                  key: currentKey,
                  constraints: BoxConstraints(maxHeight: maxBodyHeight),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(
                      bottom: ShioriSpace.s12 + media.padding.bottom,
                    ),
                    child: active == null
                        ? SettingsHome(
                            entries: widget.entries,
                            all: _all,
                            onAll: () => setState(() {
                              _forward = true;
                              _all = true;
                            }),
                            onOpen: (i) {
                              final entry = widget.entries[i];
                              if (entry.onTap != null) {
                                entry.onTap!(context);
                              } else if (entry.contentBuilder != null) {
                                _open(i);
                              }
                            },
                          )
                        : Padding(
                            padding: const EdgeInsets.only(
                              bottom: ShioriSpace.s8,
                            ),
                            child: _Section(
                              widget.entries[active].contentBuilder!,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// An open section, below the scope so that its options can find it. A long
/// one, of subtitles or chapters, starts with its chosen row in view.
class _Section extends StatefulWidget {
  const _Section(this.builder);

  final WidgetBuilder builder;

  @override
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showChosen());
  }

  void _showChosen() {
    if (!mounted) return;
    Element? chosen;
    void visit(Element element) {
      if (chosen != null) return;
      if (element.widget case SettingsOptionRow(selected: true)) {
        chosen = element;
      } else {
        element.visitChildren(visit);
      }
    }

    context.visitChildElements(visit);
    final row = chosen?.renderObject;
    if (row == null) return;
    // Nothing to do for a row that shows without scrolling.
    final end = RenderAbstractViewport.of(row).getOffsetToReveal(row, 1).offset;
    if (end > 0) Scrollable.ensureVisible(chosen!, alignment: 0.5);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
