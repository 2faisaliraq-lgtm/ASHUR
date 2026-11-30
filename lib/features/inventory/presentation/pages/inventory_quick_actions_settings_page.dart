import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/assyrian_theme.dart';
import '../../../../core/widgets/generic_quick_actions_settings_page.dart';

/// صفحة إعدادات الإجراءات السريعة - اختيار الإجراءات المعروضة
class InventoryQuickActionsSettingsPage extends StatelessWidget {
  const InventoryQuickActionsSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GenericQuickActionsSettingsPage(
      title: 'إعدادات الإجراءات السريعة',
      prefsKey: 'inventory_quick_actions',
      sectionName: 'المخزون',
      actions: [
        GenericQuickActionSetting(
          id: 'add_product',
          title: 'إضافة منتج',
          subtitle: 'منتج جديد',
          icon: Icons.add_shopping_cart_outlined,
          color: AssyrianTheme.primaryGold,
          permission: 'inventory_create',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'products_list',
          title: 'المنتجات',
          subtitle: 'قائمة المنتجات',
          icon: Icons.inventory_2_outlined,
          color: Colors.teal,
          permission: 'inventory_view',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'categories',
          title: 'الفئات',
          subtitle: 'إدارة الفئات',
          icon: Icons.category_outlined,
          color: Colors.indigo,
          permission: 'inventory_categories_manage',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'shelves',
          title: 'الأرفف',
          subtitle: 'إدارة الأرفف',
          icon: Icons.storage_outlined,
          color: Colors.brown,
          permission: 'inventory_view',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'reports',
          title: 'التقارير',
          subtitle: 'إحصائيات مفصلة',
          icon: Icons.analytics_outlined,
          color: Colors.blue,
          permission: 'reports_view',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'settings',
          title: 'الإعدادات',
          subtitle: 'إعدادات المخزون',
          icon: Icons.settings_outlined,
          color: Colors.orange,
          permission: 'inventory_settings_manage',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'refresh',
          title: 'تحديث',
          subtitle: 'تحديث البيانات',
          icon: Icons.refresh_outlined,
          color: Colors.green,
          permission: null,
          defaultEnabled: false,
        ),
      ],
    );
  }
}
