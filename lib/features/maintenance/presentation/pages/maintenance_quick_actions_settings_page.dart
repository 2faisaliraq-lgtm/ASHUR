import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/assyrian_theme.dart';
import '../../../../core/widgets/generic_quick_actions_settings_page.dart';

/// صفحة إعدادات الإجراءات السريعة - اختيار الإجراءات المعروضة
class MaintenanceQuickActionsSettingsPage extends StatelessWidget {
  const MaintenanceQuickActionsSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GenericQuickActionsSettingsPage(
      title: 'إعدادات الإجراءات السريعة',
      prefsKey: 'maintenance_quick_actions',
      sectionName: 'الصيانة',
      actions: [
        GenericQuickActionSetting(
          id: 'add_maintenance',
          title: 'إضافة طلب',
          subtitle: 'طلب صيانة جديد',
          icon: Icons.build_circle_outlined,
          color: AssyrianTheme.primaryGold,
          permission: 'maintenance_create',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'maintenance_list',
          title: 'قائمة الصيانة',
          subtitle: 'عرض جميع الطلبات',
          icon: Icons.list_alt_outlined,
          color: Colors.teal,
          permission: 'maintenance_view',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'settings',
          title: 'الإعدادات',
          subtitle: 'إعدادات الصيانة',
          icon: Icons.settings_outlined,
          color: Colors.orange,
          permission: 'maintenance_settings_manage',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'reports',
          title: 'التقارير',
          subtitle: 'إحصائيات مفصلة',
          icon: Icons.analytics_outlined,
          color: Colors.blue,
          permission: 'maintenance_reports_view',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'log',
          title: 'سجل الصيانة',
          subtitle: 'تتبع العمليات',
          icon: Icons.history_outlined,
          color: Colors.purple,
          permission: 'maintenance_view',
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
