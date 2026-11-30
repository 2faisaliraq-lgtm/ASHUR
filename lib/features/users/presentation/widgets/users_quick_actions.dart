import 'package:material_ui/material_ui.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/generic_quick_actions.dart';

class UsersQuickActions extends StatelessWidget {
  const UsersQuickActions({
    super.key,
    this.onAddUser,
    this.onManageRoles,
    this.onRefresh,
    this.onSettings,
  });

  final VoidCallback? onAddUser;
  final VoidCallback? onManageRoles;
  final VoidCallback? onRefresh;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    return GenericQuickActions(
      prefsKey: 'users_quick_actions',
      configs: const [
        GenericQuickActionConfig(
          id: 'add_user',
          title: 'إضافة مستخدم',
          subtitle: 'مستخدم جديد',
          icon: Icons.person_add_outlined,
          color: Color(0xFFD4AF37),
          permission: 'users_create',
          defaultEnabled: true,
        ),
        GenericQuickActionConfig(
          id: 'users_list',
          title: 'قائمة المستخدمين',
          subtitle: 'عرض جميع المستخدمين',
          icon: Icons.list_alt_outlined,
          color: Colors.teal,
          permission: 'users_view',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'roles_management',
          title: 'إدارة الأدوار',
          subtitle: 'الصلاحيات والأدوار',
          icon: Icons.security_outlined,
          color: Colors.indigo,
          permission: 'roles_manage',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'users_log',
          title: 'سجل المستخدمين',
          subtitle: 'تتبع العمليات',
          icon: Icons.history_outlined,
          color: Colors.purple,
          permission: 'users_view',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'reports',
          title: 'التقارير',
          subtitle: 'إحصائيات مفصلة',
          icon: Icons.analytics_outlined,
          color: Colors.blue,
          permission: 'users_reports_view',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'settings',
          title: 'الإعدادات',
          subtitle: 'إعدادات المستخدمين',
          icon: Icons.settings_outlined,
          color: Colors.orange,
          permission: 'users_settings_manage',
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
      onAdd: onAddUser,
    );
  }
}


