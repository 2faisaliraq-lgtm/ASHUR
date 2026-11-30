import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_filter_chips.dart';

class CustomerFilterChips extends StatelessWidget {
  const CustomerFilterChips({
    required this.onFilterChanged,
    super.key,
    this.selectedFilter,
  });
  final String? selectedFilter;
  final Function(String?) onFilterChanged;

  static final _items = <GenericFilterChipItem>[
    GenericFilterChipItem(label: 'الكل', value: null),
    GenericFilterChipItem(label: 'نشط', value: 'active'),
    GenericFilterChipItem(label: 'غير نشط', value: 'inactive'),
    GenericFilterChipItem(label: 'محظور', value: 'blocked'),
    GenericFilterChipItem(label: 'أفراد', value: 'individual'),
    GenericFilterChipItem(label: 'شركات', value: 'company'),
  ];

  @override
  Widget build(BuildContext context) {
    return GenericFilterChips(
      items: _items,
      selectedFilter: selectedFilter,
      onFilterChanged: onFilterChanged,
    );
  }
}

