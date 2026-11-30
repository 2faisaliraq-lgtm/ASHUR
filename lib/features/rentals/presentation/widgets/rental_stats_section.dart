import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/services/formatting_service.dart';
import '../../../../core/widgets/generic_stats_section.dart';

class RentalStatsSection extends StatelessWidget {
  RentalStatsSection({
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
        title: 'إجمالي العقود',
        value: _formattingService.formatInteger(stats['total'] ?? 0),
        icon: Icons.description_outlined,
        color: const Color(0xFF1B365D),
        onTap: () => onFilterSelected('all'),
      ),
      GenericStatItem(
        title: 'عقود نشطة',
        value: _formattingService.formatInteger(stats['active'] ?? 0),
        icon: Icons.check_circle_outline,
        color: Colors.green,
        onTap: () => onFilterSelected('active'),
      ),
      GenericStatItem(
        title: 'منتهية',
        value: _formattingService.formatInteger(stats['expired'] ?? 0),
        icon: Icons.warning_amber_outlined,
        color: Colors.orange,
        onTap: () => onFilterSelected('expired'),
      ),
      GenericStatItem(
        title: 'تنتهي قريباً',
        value: _formattingService.formatInteger(stats['expiringSoon'] ?? 0),
        icon: Icons.error_outline,
        color: Colors.red,
        onTap: () => onFilterSelected('expiring_soon'),
      ),
    ];

    return GenericStatsSection(
      title: 'نظرة عامة على الإيجارات',
      items: items,
    );
  }
}


