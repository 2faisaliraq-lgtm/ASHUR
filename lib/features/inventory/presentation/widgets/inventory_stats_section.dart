import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/services/formatting_service.dart';
import '../../../../core/widgets/generic_stats_section.dart';

/// قسم النظرة العامة على المخزون
class InventoryStatsSection extends StatelessWidget {
  InventoryStatsSection({
    this.stats = const {},
    required this.onFilterSelected,
    super.key,
  });
  final Map<String, dynamic>? stats;
  final ValueChanged<String> onFilterSelected;
  final FormattingService _formattingService =
      GetIt.instance<FormattingService>();

  @override
  Widget build(BuildContext context) {
    final productsStats =
        (stats ?? const {})['products'] as Map<String, dynamic>? ?? {};

    final items = <GenericStatItem>[
      GenericStatItem(
        title: 'إجمالي المنتجات',
        value: _formattingService.formatInteger(
          productsStats['totalProducts'] ?? 0,
        ),
        icon: Icons.inventory_2_outlined,
        color: const Color(0xFF1B365D),
        onTap: () => onFilterSelected('all'),
      ),
      GenericStatItem(
        title: 'المنتجات النشطة',
        value: _formattingService.formatInteger(
          productsStats['activeProducts'] ?? 0,
        ),
        icon: Icons.check_circle_outline,
        color: Colors.green,
        onTap: () => onFilterSelected('active'),
      ),
      GenericStatItem(
        title: 'مخزون منخفض',
        value: _formattingService.formatInteger(
          productsStats['lowStockProducts'] ?? 0,
        ),
        icon: Icons.warning_amber_outlined,
        color: Colors.orange,
        onTap: () => onFilterSelected('low_stock'),
      ),
      GenericStatItem(
        title: 'مخزون نافد',
        value: _formattingService.formatInteger(
          productsStats['outOfStockProducts'] ?? 0,
        ),
        icon: Icons.error_outline,
        color: Colors.red,
        onTap: () => onFilterSelected('out_of_stock'),
      ),
    ];

    return GenericStatsSection(
      title: 'نظرة عامة على المخزون',
      items: items,
    );
  }
}
