import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/services/formatting_service.dart';
import '../../../../core/widgets/generic_stats_section.dart';
import '../../domain/entities/report_stats_entity.dart';

class ReportStatsSection extends StatelessWidget {
  ReportStatsSection({
    required this.stats,
    required this.onFilterSelected,
    super.key,
  });
  final ReportStatsEntity? stats;
  final ValueChanged<String> onFilterSelected;

  final FormattingService _formattingService =
      GetIt.instance<FormattingService>();

  @override
  Widget build(BuildContext context) {
    final displayStats =
        stats ??
        const ReportStatsEntity(
          totalReports: 0,
          pendingReports: 0,
          completedReports: 0,
          failedReports: 0,
          financialReports: 0,
          inventoryReports: 0,
          salesReports: 0,
          monthlyReports: 0,
        );

    final items = <GenericStatItem>[
      GenericStatItem(
        title: 'إجمالي التقارير',
        value: _formattingService.formatInteger(displayStats.totalReports),
        icon: Icons.analytics_outlined,
        color: const Color(0xFF1B365D),
        onTap: () => onFilterSelected('all'),
      ),
      GenericStatItem(
        title: 'قيد الإنشاء',
        value: _formattingService.formatInteger(displayStats.pendingReports),
        icon: Icons.pending_outlined,
        color: Colors.orange,
        onTap: () => onFilterSelected('pending'),
      ),
      GenericStatItem(
        title: 'مكتملة',
        value: _formattingService.formatInteger(displayStats.completedReports),
        icon: Icons.check_circle_outline,
        color: Colors.green,
        onTap: () => onFilterSelected('completed'),
      ),
      GenericStatItem(
        title: 'فاشلة',
        value: _formattingService.formatInteger(displayStats.failedReports),
        icon: Icons.error_outline,
        color: Colors.red,
        onTap: () => onFilterSelected('failed'),
      ),
      GenericStatItem(
        title: 'مالية',
        value: _formattingService.formatInteger(displayStats.financialReports),
        icon: Icons.attach_money,
        color: Colors.green,
        onTap: () => onFilterSelected('financial'),
      ),
      GenericStatItem(
        title: 'مخزون',
        value: _formattingService.formatInteger(displayStats.inventoryReports),
        icon: Icons.inventory,
        color: Colors.blue,
        onTap: () => onFilterSelected('inventory'),
      ),
      GenericStatItem(
        title: 'مبيعات',
        value: _formattingService.formatInteger(displayStats.salesReports),
        icon: Icons.trending_up,
        color: Colors.orange,
        onTap: () => onFilterSelected('sales'),
      ),
      GenericStatItem(
        title: 'هذا الشهر',
        value: _formattingService.formatInteger(displayStats.monthlyReports),
        icon: Icons.calendar_today,
        color: Colors.purple,
        onTap: () => onFilterSelected('this_month'),
      ),
    ];

    return GenericStatsSection(
      title: 'نظرة عامة على التقارير',
      items: items,
    );
  }
}


