import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/services/formatting_service.dart';
import '../../../../core/widgets/generic_stats_section.dart';
import '../../domain/entities/customer_stats_entity.dart';

class CustomerStatsSection extends StatelessWidget {
  CustomerStatsSection({
    required this.stats,
    required this.onFilterSelected,
    super.key,
  });
  final CustomerStatsEntity? stats;
  final ValueChanged<String> onFilterSelected;

  final FormattingService _formattingService =
      GetIt.instance<FormattingService>();

  @override
  Widget build(BuildContext context) {
    final displayStats =
        stats ??
        const CustomerStatsEntity(
          totalCustomers: 0,
          activeCustomers: 0,
          inactiveCustomers: 0,
          netBalance: 0,
          totalDebtAmount: 0,
          totalCreditAmount: 0,
        );

    final items = <GenericStatItem>[
      GenericStatItem(
        title: 'إجمالي العملاء',
        value: _formattingService.formatInteger(displayStats.totalCustomers),
        icon: Icons.people_outline,
        color: const Color(0xFF1B365D),
        onTap: () => onFilterSelected('all'),
      ),
      GenericStatItem(
        title: 'عملاء نشطون',
        value: _formattingService.formatInteger(displayStats.activeCustomers),
        icon: Icons.check_circle_outline,
        color: Colors.green,
        onTap: () => onFilterSelected('active'),
      ),
      GenericStatItem(
        title: 'لديهم مجموعة',
        value: _formattingService.formatInteger(displayStats.customersWithGroups),
        icon: Icons.group_outlined,
        color: Colors.blue,
        onTap: () => onFilterSelected('with_group'),
      ),
      GenericStatItem(
        title: 'بدون مجموعة',
        value: _formattingService.formatInteger(
          displayStats.customersWithoutGroups,
        ),
        icon: Icons.person_outline,
        color: Colors.purple,
        onTap: () => onFilterSelected('without_group'),
      ),
    ];

    return GenericStatsSection(
      title: 'نظرة عامة على العملاء',
      items: items,
    );
  }
}


