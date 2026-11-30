import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_filter_chips.dart';

class MaintenanceFilterChips extends StatelessWidget {
  const MaintenanceFilterChips({
    required this.onStatusChanged,
    required this.onPriorityChanged,
    super.key,
    this.selectedStatus,
    this.selectedPriority,
  });
  final String? selectedStatus;
  final String? selectedPriority;
  final Function(String?) onStatusChanged;
  final Function(String?) onPriorityChanged;

  static final _statusItems = <GenericFilterChipItem>[
    GenericFilterChipItem(label: 'الكل', value: null),
    GenericFilterChipItem(label: 'قيد الانتظار', value: 'pending'),
    GenericFilterChipItem(label: 'قيد التنفيذ', value: 'in_progress'),
    GenericFilterChipItem(label: 'مكتملة', value: 'completed'),
  ];

  static final _priorityItems = <GenericFilterChipItem>[
    GenericFilterChipItem(label: 'عادي', value: 'medium'),
    GenericFilterChipItem(label: 'عاجل', value: 'urgent'),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          GenericFilterChips(
            items: _statusItems,
            selectedFilter: selectedStatus,
            onFilterChanged: onStatusChanged,
          ),
          const SizedBox(width: 16),
          GenericFilterChips(
            items: _priorityItems,
            selectedFilter: selectedPriority,
            onFilterChanged: onPriorityChanged,
          ),
        ],
      ),
    );
  }
}

