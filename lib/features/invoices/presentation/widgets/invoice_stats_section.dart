import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/services/formatting_service.dart';
import '../../../../core/widgets/generic_stats_section.dart';
import '../../domain/entities/invoice_stats_entity.dart';

class InvoiceStatsSection extends StatelessWidget {
  InvoiceStatsSection({
    required this.stats,
    required this.onFilterSelected,
    super.key,
  });
  final InvoiceStatsEntity? stats;
  final ValueChanged<String> onFilterSelected;

  final FormattingService _formattingService =
      GetIt.instance<FormattingService>();

  @override
  Widget build(BuildContext context) {
    final displayStats =
        stats ??
        const InvoiceStatsEntity(
          totalInvoices: 0,
          paidInvoices: 0,
          unpaidInvoices: 0,
          overdueInvoices: 0,
          totalRevenue: 0,
          totalPaid: 0,
          totalRemaining: 0,
        );

    final items = <GenericStatItem>[
      GenericStatItem(
        title: 'إجمالي الفواتير',
        value: _formattingService.formatInteger(displayStats.totalInvoices),
        icon: Icons.receipt_long_outlined,
        color: const Color(0xFF1B365D),
        onTap: () => onFilterSelected('all'),
      ),
      GenericStatItem(
        title: 'الفواتير المدفوعة',
        value: _formattingService.formatInteger(displayStats.paidInvoices),
        icon: Icons.check_circle_outline,
        color: Colors.green,
        onTap: () => onFilterSelected('paid'),
      ),
      GenericStatItem(
        title: 'فواتير غير مدفوعة',
        value: _formattingService.formatInteger(displayStats.unpaidInvoices),
        icon: Icons.warning_amber_outlined,
        color: Colors.orange,
        onTap: () => onFilterSelected('unpaid'),
      ),
      GenericStatItem(
        title: 'فواتير متأخرة',
        value: _formattingService.formatInteger(displayStats.overdueInvoices),
        icon: Icons.error_outline,
        color: Colors.red,
        onTap: () => onFilterSelected('overdue'),
      ),
    ];

    return GenericStatsSection(
      title: 'إحصائيات اليوم',
      items: items,
    );
  }
}


