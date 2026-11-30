import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/services/formatting_service.dart';
import '../../../../core/widgets/generic_stats_section.dart';

class SubscriptionStatsSection extends StatelessWidget {
  SubscriptionStatsSection({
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
        title: 'إجمالي الاشتراكات',
        value: _formattingService.formatInteger(stats['total'] ?? 0),
        icon: Icons.subscriptions_outlined,
        color: const Color(0xFF1B365D),
        onTap: () => onFilterSelected('all'),
      ),
      GenericStatItem(
        title: 'الاشتراكات النشطة',
        value: _formattingService.formatInteger(stats['active'] ?? 0),
        icon: Icons.check_circle_outline,
        color: Colors.green,
        onTap: () => onFilterSelected('active'),
      ),
      GenericStatItem(
        title: 'اشتراكات منتهية',
        value: _formattingService.formatInteger(stats['expired'] ?? 0),
        icon: Icons.warning_amber_outlined,
        color: Colors.orange,
        onTap: () => onFilterSelected('expired'),
      ),
      GenericStatItem(
        title: 'على وشك الانتهاء',
        value: _formattingService.formatInteger(stats['expiringSoon'] ?? 0),
        icon: Icons.access_time_outlined,
        color: Colors.deepOrange,
        onTap: () => onFilterSelected('expiring_soon'),
      ),
    ];

    return GenericStatsSection(
      title: 'نظرة عامة على الاشتراكات',
      items: items,
    );
  }
}


