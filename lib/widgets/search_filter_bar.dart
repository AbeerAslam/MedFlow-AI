import 'package:flutter/material.dart';

class SearchFilterBar extends StatelessWidget {
  final String searchHint;
  final TextEditingController searchController;
  final String selectedFilter;
  final List<String> filterOptions;
  final ValueChanged<String> onFilterChange;

  const SearchFilterBar({
    required this.searchHint,
    required this.searchController,
    required this.selectedFilter,
    required this.filterOptions,
    required this.onFilterChange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF001437),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: TextField(
              controller: searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: searchHint,
                hintStyle: const TextStyle(color: Colors.grey),
                border: InputBorder.none,
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF132C4C),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  dropdownColor: const Color(0xFF1E293B),
                  value: selectedFilter,
                  style: const TextStyle(color: Colors.white),
                  items: filterOptions.map((item) {
                    return DropdownMenuItem(
                      value: item,
                      child: Text(item, overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) onFilterChange(val);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
