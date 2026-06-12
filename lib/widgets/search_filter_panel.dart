import 'package:flutter/material.dart';

import '../utils/category_formatter.dart';

class SearchFilterPanel extends StatelessWidget {
  const SearchFilterPanel({
    super.key,
    required this.searchController,
    required this.categories,
    required this.selectedCategory,
    required this.priceRange,
    required this.onSearchChanged,
    required this.onCategoryChanged,
    required this.onPriceChanged,
  });

  final TextEditingController searchController;
  final List<String> categories;
  final String selectedCategory;
  final RangeValues priceRange;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<RangeValues> onPriceChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: searchController,
          onChanged: onSearchChanged,
          decoration: InputDecoration(
            hintText: 'Search by title',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value: selectedCategory,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Category',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(formatCategory(category)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) onCategoryChanged(value);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'Price: \$${priceRange.start.round()} - \$${priceRange.end.round()}',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        RangeSlider(
          values: priceRange,
          min: 0,
          max: 2000,
          divisions: 40,
          labels: RangeLabels(
            '\$${priceRange.start.round()}',
            '\$${priceRange.end.round()}',
          ),
          onChanged: onPriceChanged,
        ),
      ],
    );
  }
}
