import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_filter_chips.dart';

class SubscriptionFilterChips extends StatelessWidget {
  const SubscriptionFilterChips({
    required this.selectedStatus,
    required this.selectedType,
    required this.subscriptionTypes,
    required this.onStatusChanged,
    required this.onTypeChanged,
    super.key,
  });
  final String? selectedStatus;
  final String? selectedType;
  final List<String> subscriptionTypes;
  final Function(String?) onStatusChanged;
  final Function(String?) onTypeChanged;

  static final _statusItems = <GenericFilterChipItem>[
    GenericFilterChipItem(label: 'الكل', value: null),
    GenericFilterChipItem(label: 'نشطة', value: 'active'),
    GenericFilterChipItem(label: 'منتهية', value: 'expired'),
    GenericFilterChipItem(label: 'على وشك الانتهاء', value: 'expiring_soon'),
    GenericFilterChipItem(label: 'ملغية', value: 'cancelled'),
    GenericFilterChipItem(label: 'معلقة', value: 'suspended'),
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
          if (subscriptionTypes.isNotEmpty) const SizedBox(width: 16),
          GenericFilterChips(
            items: subscriptionTypes
                .map(
                  (type) => GenericFilterChipItem(
                    label: type,
                    value: type,
                  ),
                )
                .toList(),
            selectedFilter: selectedType,
            onFilterChanged: onTypeChanged,
          ),
        ],
      ),
    );
  }
}

