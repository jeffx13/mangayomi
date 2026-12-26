/// As onReorderItem reports them: [to] allows for the item being lifted out.
List<T> moveItem<T>(Iterable<T> items, int from, int to) {
  final list = items.toList();
  list.insert(to, list.removeAt(from));
  return list;
}
