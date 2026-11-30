import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/assyrian_theme.dart';
import '../../../../core/widgets/generic_quick_actions_settings_page.dart';

/// صفحة إعدادات الإجراءات السريعة - اختيار الإجراءات المعروضة
class RentalQuickActionsSettingsPage extends StatelessWidget {
  const RentalQuickActionsSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GenericQuickActionsSettingsPage(
      title: 'إعدادات الإجراءات السريعة',
      prefsKey: 'rental_quick_actions',
      sectionName: 'الإيجارات',
      actions: [
        GenericQuickActionSetting(
          id: 'add_rental',
          title: 'إضافة عقد',
          subtitle: 'عقد إيجار جديد',
          icon: Icons.home_work_outlined,
          color: AssyrianTheme.primaryGold,
          permission: 'rentals_create',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'rentals_list',
          title: 'قائمة الإيجارات',
          subtitle: 'عرض جميع العقود',
          icon: Icons.list_alt_outlined,
          color: Colors.teal,
          permission: 'rentals_view',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'rental_units',
          title: 'الوحدات الإيجارية',
          subtitle: 'إدارة الوحدات',
          icon: Icons.apartment_outlined,
          color: Colors.indigo,
          permission: 'rentals_view',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'settings',
          title: 'الإعدادات',
          subtitle: 'إعدادات الإيجارات',
          icon: Icons.settings_outlined,
          color: Colors.orange,
          permission: 'rentals_settings_manage',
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
