import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_filter_chips.dart';

class UsersFilterChips extends StatelessWidget {
  const UsersFilterChips({
    required this.selectedFilter,
    required this.onFilterChanged,
    super.key,
  });
  final String? selectedFilter;
  final Function(String?) onFilterChanged;

  static final _items = <GenericFilterChipItem>[
    GenericFilterChipItem(label: 'الكل', value: null),
    GenericFilterChipItem(label: 'نشط', value: 'active'),
    GenericFilterChipItem(label: 'غير نشط', value: 'inactive'),
    GenericFilterChipItem(label: 'المدراء', value: 'admin'),
    GenericFilterChipItem(label: 'المحررين', value: 'editor'),
    GenericFilterChipItem(label: 'المشاهدين', value: 'viewer'),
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

