import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_filter_chips.dart';

class ExpenseFilterChips extends StatelessWidget {
  const ExpenseFilterChips({
    required this.selectedFilter,
    required this.onFilterChanged,
    super.key,
  });
  final String? selectedFilter;
  final Function(String?) onFilterChanged;

  static final _items = <GenericFilterChipItem>[
    GenericFilterChipItem(label: 'الكل', value: null),
    GenericFilterChipItem(label: 'قيد الانتظار', value: 'pending'),
    GenericFilterChipItem(label: 'معتمدة', value: 'approved'),
    GenericFilterChipItem(label: 'مرفوضة', value: 'rejected'),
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

