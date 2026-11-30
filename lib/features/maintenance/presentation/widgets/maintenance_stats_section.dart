import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/services/formatting_service.dart';
import '../../../../core/widgets/generic_stats_section.dart';

class MaintenanceStatsSection extends StatelessWidget {
  MaintenanceStatsSection({
    required this.stats,
    required this.onFilterSelected,
    super.key,
  });
  final Map<String, dynamic> stats;
  final ValueChanged<String> onFilterSelected;

  final FormattingService _formattingService =
      GetIt.instance<FormattingService>();

  @override
  Widget build(BuildContext context) {
    final items = <GenericStatItem>[
      GenericStatItem(
        title: 'إجمالي الطلبات',
        value: _formattingService.formatInteger(stats['totalRequests'] ?? 0),
        icon: Icons.build_circle_outlined,
        color: const Color(0xFF1B365D),
        onTap: () => onFilterSelected('all'),
      ),
      GenericStatItem(
        title: 'قيد الانتظار',
        value: _formattingService.formatInteger(stats['pendingRequests'] ?? 0),
        icon: Icons.pending_outlined,
        color: Colors.orange,
        onTap: () => onFilterSelected('pending'),
      ),
      GenericStatItem(
        title: 'قيد التنفيذ',
        value: _formattingService.formatInteger(stats['inProgressRequests'] ?? 0),
        icon: Icons.engineering_outlined,
        color: Colors.blue,
        onTap: () => onFilterSelected('in_progress'),
      ),
      GenericStatItem(
        title: 'مكتملة',
        value: _formattingService.formatInteger(stats['completedRequests'] ?? 0),
        icon: Icons.check_circle_outline,
        color: Colors.green,
        onTap: () => onFilterSelected('completed'),
      ),
    ];

    return GenericStatsSection(
      title: 'نظرة عامة على الصيانة',
      items: items,
    );
  }
}


