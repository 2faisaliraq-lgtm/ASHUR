import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_filter_chips.dart';

class RentalFilterChips extends StatelessWidget {
  const RentalFilterChips({
    required this.onStatusChanged,
    super.key,
    this.selectedStatus,
  });
  final String? selectedStatus;
  final Function(String?) onStatusChanged;

  static final _items = <GenericFilterChipItem>[
    GenericFilterChipItem(label: 'الكل', value: null),
    GenericFilterChipItem(label: 'نشطة', value: 'active'),
    GenericFilterChipItem(label: 'منتهية', value: 'expired'),
    GenericFilterChipItem(label: 'ملغية', value: 'terminated'),
    GenericFilterChipItem(label: 'قيد الانتظار', value: 'pending'),
  ];

  @override
  Widget build(BuildContext context) {
    return GenericFilterChips(
      items: _items,
      selectedFilter: selectedStatus,
      onFilterChanged: onStatusChanged,
    );
  }
}

