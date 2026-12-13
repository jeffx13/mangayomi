/// [items] with the one at [from] dropped at [to], as a
/// ReorderableListView.onReorderItem reports them: [to] already allows for
/// the item having been lifted out.
List<T> moveItem<T>(Iterable<T> items, int from, int to) {
  final list = items.toList();
  list.insert(to, list.removeAt(from));
  return list;
}
