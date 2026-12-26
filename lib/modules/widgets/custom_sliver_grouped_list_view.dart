import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:super_sliver_list/super_sliver_list.dart';

/// The order of the groups and of what is in them.
// ignore: constant_identifier_names
enum GroupedListOrder { ASC, DESC }

/// [elements] sorted and grouped, each group under its separator.
@immutable
class CustomSliverGroupedListView<T, E> extends StatefulWidget {
  final List<T> elements;
  final E Function(T element) groupBy;

  /// The natural order of the groups, or of what is in them, where null.
  final int Function(E value1, E value2)? groupComparator;
  final int Function(T element1, T element2)? itemComparator;

  final Widget Function(E value) groupSeparatorBuilder;
  final Widget Function(BuildContext context, T element) itemBuilder;
  final GroupedListOrder order;

  const CustomSliverGroupedListView({
    super.key,
    required this.elements,
    required this.groupBy,
    this.groupComparator,
    required this.groupSeparatorBuilder,
    required this.itemBuilder,
    this.itemComparator,
    this.order = GroupedListOrder.ASC,
  });

  @override
  State<StatefulWidget> createState() =>
      _CustomSliverGroupedListViewState<T, E>();
}

class _CustomSliverGroupedListViewState<T, E>
    extends State<CustomSliverGroupedListView<T, E>> {
  List<T> _sortedElements = [];
  List<E> _groupKeys = [];
  bool _needsPrepare = true;

  @override
  void didUpdateWidget(covariant CustomSliverGroupedListView<T, E> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // By contents: callers build a new list each time.
    if (!listEquals(oldWidget.elements, widget.elements) ||
        oldWidget.order != widget.order) {
      _needsPrepare = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Not in initState: groupBy may look up inherited widgets.
    if (_needsPrepare) {
      _needsPrepare = false;
      _prepareElements();
    }
    return SuperSliverList(
      delegate: SliverChildBuilderDelegate(
        childCount: _sortedElements.length * 2,
        (context, index) {
          final i = index ~/ 2;
          if (index.isOdd) {
            return widget.itemBuilder(context, _sortedElements[i]);
          }
          return i == 0 || _groupKeys[i] != _groupKeys[i - 1]
              ? widget.groupSeparatorBuilder(_groupKeys[i])
              : const SizedBox.shrink();
        },
      ),
    );
  }

  /// Computes the group key once per element (groupBy may be expensive, e.g.
  /// date formatting), then sorts on the cached keys.
  void _prepareElements() {
    var decorated = [
      for (final element in widget.elements) (element, widget.groupBy(element)),
    ];
    if (decorated.isNotEmpty) {
      decorated.sort((a, b) {
        int? compareResult;
        // compare groups
        if (widget.groupComparator != null) {
          compareResult = widget.groupComparator!(a.$2, b.$2);
        } else if (a.$2 is Comparable) {
          compareResult = (a.$2 as Comparable).compareTo(b.$2 as Comparable);
        }
        // compare elements inside group
        if (compareResult == null || compareResult == 0) {
          if (widget.itemComparator != null) {
            compareResult = widget.itemComparator!(a.$1, b.$1);
          } else if (a.$1 is Comparable) {
            compareResult = (a.$1 as Comparable).compareTo(b.$1);
          }
        }
        return compareResult!;
      });
      if (widget.order == GroupedListOrder.DESC) {
        decorated = decorated.reversed.toList();
      }
    }
    _sortedElements = [for (final d in decorated) d.$1];
    _groupKeys = [for (final d in decorated) d.$2];
  }
}
