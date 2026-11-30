import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_grid.dart';
import '../../domain/entities/report_entity.dart';
import 'report_card.dart';

class ReportsGrid extends StatelessWidget {
  const ReportsGrid({
    required this.reports,
    required this.onReportTap,
    super.key,
    this.isGridView = false,
  });
  final List<ReportEntity> reports;
  final Function(ReportEntity) onReportTap;
  final bool isGridView;

  @override
  Widget build(BuildContext context) {
    return GenericGrid<ReportEntity>(
      items: reports,
      onItemTap: onReportTap,
      isGridView: isGridView,
      emptyIcon: Icons.analytics_outlined,
      emptyTitle: 'لا توجد تقارير',
      emptyMessage: 'لا توجد تقارير متاحة حالياً',
      itemBuilder: (context, report) {
        if (isGridView) {
          return ReportCard(
            report: report,
            onTap: () => onReportTap(report),
            isListView: false,
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: ReportCard(
            report: report,
            onTap: () => onReportTap(report),
          ),
        );
      },
    );
  }
}

