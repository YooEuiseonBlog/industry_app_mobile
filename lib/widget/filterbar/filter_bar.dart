import 'package:flutter/material.dart';

class FilterBar extends StatelessWidget {
  final List<String> selectedFilters;
  final VoidCallback onFilterPressed;
  final void Function(String) onRemoveFilter;

  const FilterBar({
    super.key,
    required this.selectedFilters,
    required this.onFilterPressed,
    required this.onRemoveFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: selectedFilters
                    .map(
                      (filter) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Chip(
                          label: Text(filter),
                          onDeleted: () => onRemoveFilter(filter),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          IconButton(
            onPressed: onFilterPressed,
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
    );
  }
}
