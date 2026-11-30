import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/assyrian_theme.dart';
import '../../../../core/widgets/generic_quick_actions_settings_page.dart';

/// صفحة إعدادات الإجراءات السريعة - اختيار الإجراءات المعروضة
class UsersQuickActionsSettingsPage extends StatelessWidget {
  const UsersQuickActionsSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GenericQuickActionsSettingsPage(
      title: 'إعدادات الإجراءات السريعة',
      prefsKey: 'users_quick_actions',
      sectionName: 'المستخدمين',
      actions: [
        GenericQuickActionSetting(
          id: 'add_user',
          title: 'إضافة مستخدم',
          subtitle: 'مستخدم جديد',
          icon: Icons.person_add_outlined,
          color: AssyrianTheme.primaryGold,
          permission: 'users_create',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'users_list',
          title: 'قائمة المستخدمين',
          subtitle: 'عرض جميع المستخدمين',
          icon: Icons.list_alt_outlined,
          color: Colors.teal,
          permission: 'users_view',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'roles_management',
          title: 'إدارة الأدوار',
          subtitle: 'الصلاحيات والأدوار',
          icon: Icons.security_outlined,
          color: Colors.indigo,
          permission: 'roles_manage',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'users_log',
          title: 'سجل المستخدمين',
          subtitle: 'تتبع العمليات',
          icon: Icons.history_outlined,
          color: Colors.purple,
          permission: 'users_view',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'reports',
          title: 'التقارير',
          subtitle: 'إحصائيات مفصلة',
          icon: Icons.analytics_outlined,
          color: Colors.blue,
          permission: 'users_reports_view',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'settings',
          title: 'الإعدادات',
          subtitle: 'إعدادات المستخدمين',
          icon: Icons.settings_outlined,
          color: Colors.orange,
          permission: 'users_settings_manage',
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
