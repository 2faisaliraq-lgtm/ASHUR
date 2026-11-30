import 'package:material_ui/material_ui.dart';

import '../../../core/theme/assyrian_theme.dart';

class GenericFilterChipItem {
  final String label;
  final String? value;
  final IconData? icon;

  const GenericFilterChipItem({
    required this.label,
    this.value,
    this.icon,
  });
}

class GenericFilterChips extends StatefulWidget {
  const GenericFilterChips({
    required this.items,
    required this.onFilterChanged,
    super.key,
    this.selectedFilter,
  });
  final List<GenericFilterChipItem> items;
  final String? selectedFilter;
  final Function(String?) onFilterChanged;

  @override
  State<GenericFilterChips> createState() => _GenericFilterChipsState();
}

class _GenericFilterChipsState extends State<GenericFilterChips> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: widget.items.map((item) {
          final isSelected = widget.selectedFilter == item.value;
          return Padding(
            padding: const EdgeInsets.only(left: 8),
            child: FilterChip(
              key: ValueKey('filter_${item.label}'),
              label: Text(item.label, style: const TextStyle(fontSize: 14)),
              selected: isSelected,
              onSelected: (selected) =>
                  widget.onFilterChanged(selected ? item.value : null),
              backgroundColor: Colors.white,
              selectedColor: const Color(0x33FFD700),
              checkmarkColor: AssyrianTheme.primaryGold,
              labelStyle: TextStyle(
                color: isSelected ? AssyrianTheme.primaryGold : Colors.grey[600],
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                height: 1,
              ),
              side: BorderSide(
                color: isSelected
                    ? AssyrianTheme.primaryGold
                    : const Color(0x4DCCCCCC),
                width: 1.5,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
