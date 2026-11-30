import 'package:material_ui/material_ui.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/generic_quick_actions.dart';

class MaintenanceQuickActions extends StatelessWidget {
  const MaintenanceQuickActions({
    super.key,
    this.onAddRequest,
    this.onRefresh,
    this.onSettings,
  });

  final VoidCallback? onAddRequest;
  final VoidCallback? onRefresh;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    return GenericQuickActions(
      prefsKey: 'maintenance_quick_actions',
      configs: const [
        GenericQuickActionConfig(
          id: 'add_maintenance',
          title: 'إضافة طلب',
          subtitle: 'طلب صيانة جديد',
          icon: Icons.build_circle_outlined,
          color: Color(0xFFD4AF37),
          permission: 'maintenance_create',
          defaultEnabled: true,
        ),
        GenericQuickActionConfig(
          id: 'maintenance_list',
          title: 'قائمة الصيانة',
          subtitle: 'عرض جميع الطلبات',
          icon: Icons.list_alt_outlined,
          color: Colors.teal,
          permission: 'maintenance_view',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'settings',
          title: 'الإعدادات',
          subtitle: 'إعدادات الصيانة',
          icon: Icons.settings_outlined,
          color: Colors.orange,
          permission: 'maintenance_settings_manage',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'reports',
          title: 'التقارير',
          subtitle: 'إحصائيات مفصلة',
          icon: Icons.analytics_outlined,
          color: Colors.blue,
          permission: 'maintenance_reports_view',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'log',
          title: 'سجل الصيانة',
          subtitle: 'تتبع العمليات',
          icon: Icons.history_outlined,
          color: Colors.purple,
          permission: 'maintenance_view',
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
      onAdd: onAddRequest,
    );
  }
}


