import 'package:material_ui/material_ui.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/generic_quick_actions.dart';

class CustomerQuickActions extends StatelessWidget {
  const CustomerQuickActions({
    super.key,
    this.onAddCustomer,
    this.onRefresh,
    this.onSettings,
  });

  final VoidCallback? onAddCustomer;
  final VoidCallback? onRefresh;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    return GenericQuickActions(
      prefsKey: 'customer_quick_actions',
      configs: const [
        GenericQuickActionConfig(
          id: 'add_customer',
          title: 'إضافة عميل',
          subtitle: 'عميل جديد',
          icon: Icons.person_add_outlined,
          color: Color(0xFFD4AF37),
          permission: 'customers_create',
          defaultEnabled: true,
        ),
        GenericQuickActionConfig(
          id: 'customers_list',
          title: 'العملاء',
          subtitle: 'قائمة العملاء',
          icon: Icons.list_alt_outlined,
          color: Colors.teal,
          permission: 'customers_view',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'customer_groups',
          title: 'مجموعات العملاء',
          subtitle: 'إدارة المجموعات',
          icon: Icons.groups_outlined,
          color: Colors.purple,
          permission: 'customers_settings_manage',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'reports',
          title: 'التقارير',
          subtitle: 'إحصائيات مفصلة',
          icon: Icons.analytics_outlined,
          color: Colors.blue,
          permission: 'reports_view',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'settings',
          title: 'الإعدادات',
          subtitle: 'إعدادات العملاء',
          icon: Icons.settings_outlined,
          color: Colors.orange,
          permission: 'customers_settings_manage',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'refresh',
          title: 'تحديث',
          subtitle: 'تحديث البيانات',
          icon: Icons.refresh_outlined,
          color: Colors.green,
          defaultEnabled: false,
        ),
      ],
      onRefresh: onRefresh,
      onSettings: onSettings,
      onAdd: onAddCustomer,
    );
  }
}


