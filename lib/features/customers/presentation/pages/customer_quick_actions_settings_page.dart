import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/assyrian_theme.dart';
import '../../../../core/widgets/generic_quick_actions_settings_page.dart';

/// صفحة إعدادات الإجراءات السريعة - اختيار الإجراءات المعروضة
class CustomerQuickActionsSettingsPage extends StatelessWidget {
  const CustomerQuickActionsSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GenericQuickActionsSettingsPage(
      title: 'إعدادات الإجراءات السريعة',
      prefsKey: 'customer_quick_actions',
      sectionName: 'العملاء',
      actions: [
        GenericQuickActionSetting(
          id: 'add_customer',
          title: 'إضافة عميل',
          subtitle: 'عميل جديد',
          icon: Icons.person_add_outlined,
          color: AssyrianTheme.primaryGold,
          permission: 'customers_create',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'customers_list',
          title: 'العملاء',
          subtitle: 'قائمة العملاء',
          icon: Icons.list_alt_outlined,
          color: Colors.teal,
          permission: 'customers_view',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'customer_groups',
          title: 'مجموعات العملاء',
          subtitle: 'إدارة المجموعات',
          icon: Icons.groups_outlined,
          color: Colors.purple,
          permission: 'customers_settings_manage',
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
          subtitle: 'إعدادات العملاء',
          icon: Icons.settings_outlined,
          color: Colors.orange,
          permission: 'customers_settings_manage',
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




