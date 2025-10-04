List<T> applySearchAndFilter<T>({
  required List<T> data,
  required String searchText,
  required String filterValue,
  required bool Function(T item, String text) searchMatch,
  required bool Function(T item, String filter) filterMatch,
}) {
  return data.where((item) {
    final matchesSearch = searchMatch(item, searchText);
    final matchesFilter = filterValue == 'All' || filterMatch(item, filterValue);
    return matchesSearch && matchesFilter;
  }).toList();
}
