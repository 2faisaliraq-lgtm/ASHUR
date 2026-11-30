import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_filter_chips.dart';

class InvoiceFilterChips extends StatelessWidget {
  const InvoiceFilterChips({
    required this.selectedFilter,
    required this.onFilterChanged,
    super.key,
  });
  final String? selectedFilter;
  final Function(String?) onFilterChanged;

  static final _items = <GenericFilterChipItem>[
    GenericFilterChipItem(label: 'الكل', value: null),
    GenericFilterChipItem(label: 'مدفوعة', value: 'paid'),
    GenericFilterChipItem(label: 'جزئية', value: 'partial'),
    GenericFilterChipItem(label: 'غير مدفوعة', value: 'unpaid'),
    GenericFilterChipItem(label: 'ملغية', value: 'cancelled'),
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

