import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/services/formatting_service.dart';
import '../../../../core/widgets/generic_stats_section.dart';
import '../../domain/entities/expense_stats_entity.dart';

class ExpenseStatsSection extends StatelessWidget {
  ExpenseStatsSection({
    required this.stats,
    required this.onFilterSelected,
    super.key,
  });
  final ExpenseStatsEntity? stats;
  final ValueChanged<String> onFilterSelected;

  final FormattingService _formattingService =
      GetIt.instance<FormattingService>();

  @override
  Widget build(BuildContext context) {
    final displayStats =
        stats ??
        const ExpenseStatsEntity(
          totalExpenses: 0,
          totalAmount: 0,
          paidAmount: 0,
          remainingAmount: 0,
        );

    final items = <GenericStatItem>[
      GenericStatItem(
        title: 'إجمالي المصاريف',
        value: _formattingService.formatInteger(displayStats.totalExpenses),
        icon: Icons.receipt_long_outlined,
        color: const Color(0xFF1B365D),
        onTap: () => onFilterSelected('all'),
      ),
      GenericStatItem(
        title: 'قيد الانتظار',
        value: _formattingService.formatInteger(displayStats.pendingExpenses),
        icon: Icons.pending_outlined,
        color: Colors.orange,
        onTap: () => onFilterSelected('pending'),
      ),
      GenericStatItem(
        title: 'معتمدة',
        value: _formattingService.formatInteger(displayStats.approvedExpenses),
        icon: Icons.check_circle_outline,
        color: Colors.green,
        onTap: () => onFilterSelected('approved'),
      ),
      GenericStatItem(
        title: 'مرفوضة',
        value: _formattingService.formatInteger(displayStats.rejectedExpenses),
        icon: Icons.cancel_outlined,
        color: Colors.red,
        onTap: () => onFilterSelected('rejected'),
      ),
    ];

    return GenericStatsSection(
      title: 'نظرة عامة على المصاريف',
      items: items,
    );
  }
}


