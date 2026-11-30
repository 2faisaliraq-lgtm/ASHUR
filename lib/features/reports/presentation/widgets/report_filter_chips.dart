import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_filter_chips.dart';

class ReportFilterChips extends StatelessWidget {
  const ReportFilterChips({
    required this.selectedFilter,
    required this.onFilterChanged,
    super.key,
  });
  final String? selectedFilter;
  final Function(String?) onFilterChanged;

  static final _items = <GenericFilterChipItem>[
    GenericFilterChipItem(label: 'الكل', value: null),
    GenericFilterChipItem(label: 'قيد الانتظار', value: 'pending'),
    GenericFilterChipItem(label: 'مكتملة', value: 'completed'),
    GenericFilterChipItem(label: 'فاشلة', value: 'failed'),
    GenericFilterChipItem(label: 'مالية', value: 'financial'),
    GenericFilterChipItem(label: 'مخزون', value: 'inventory'),
    GenericFilterChipItem(label: 'مبيعات', value: 'sales'),
    GenericFilterChipItem(label: 'مصاريف', value: 'expenses'),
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

