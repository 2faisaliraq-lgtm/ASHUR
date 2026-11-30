import 'package:material_ui/material_ui.dart';

import '../../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/generic_quick_actions.dart';

class InventoryQuickActions extends StatelessWidget {
  const InventoryQuickActions({
    super.key,
    this.onAddProduct,
    this.onManageCategories,
    this.onViewReports,
    this.onScanBarcode,
    this.onSettings,
    this.onRefresh,
  });

  final VoidCallback? onAddProduct;
  final VoidCallback? onManageCategories;
  final VoidCallback? onViewReports;
  final VoidCallback? onScanBarcode;
  final VoidCallback? onSettings;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    return GenericQuickActions(
      prefsKey: 'inventory_quick_actions',
      configs: const [
        GenericQuickActionConfig(
          id: 'add_product',
          title: 'إضافة منتج',
          subtitle: 'منتج جديد',
          icon: Icons.add_shopping_cart_outlined,
          color: Color(0xFFD4AF37),
          permission: 'inventory_create',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'products_list',
          title: 'المنتجات',
          subtitle: 'قائمة المنتجات',
          icon: Icons.inventory_2_outlined,
          color: Colors.teal,
          permission: 'inventory_view',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'categories',
          title: 'الفئات',
          subtitle: 'إدارة الفئات',
          icon: Icons.category_outlined,
          color: Colors.indigo,
          permission: 'inventory_categories_manage',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'shelves',
          title: 'الأرفف',
          subtitle: 'إدارة الأرفف',
          icon: Icons.storage_outlined,
          color: Colors.brown,
          permission: 'inventory_view',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'reports',
          title: 'التقارير',
          subtitle: 'إحصائيات مفصلة',
          icon: Icons.analytics_outlined,
          color: Colors.blue,
          permission: 'inventory_reports_view',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'settings',
          title: 'الإعدادات',
          subtitle: 'إعدادات المخزون',
          icon: Icons.settings_outlined,
          color: Colors.orange,
          permission: 'inventory_settings_manage',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'refresh',
          title: 'تحديث',
          subtitle: 'تحديث البيانات',
          icon: Icons.refresh_outlined,
          color: Colors.green,
          defaultEnabled: true,
        ),
      ],
      onRefresh: onRefresh,
      onSettings: onSettings,
      onAdd: onAddProduct,
    );
  }
}
