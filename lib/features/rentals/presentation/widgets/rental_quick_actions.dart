import 'package:material_ui/material_ui.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/generic_quick_actions.dart';

class RentalQuickActions extends StatelessWidget {
  const RentalQuickActions({
    super.key,
    this.onAddRental,
    this.onRefresh,
    this.onSettings,
  });

  final VoidCallback? onAddRental;
  final VoidCallback? onRefresh;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    return GenericQuickActions(
      prefsKey: 'rental_quick_actions',
      configs: const [
        GenericQuickActionConfig(
          id: 'add_rental',
          title: 'إضافة عقد',
          subtitle: 'عقد إيجار جديد',
          icon: Icons.home_work_outlined,
          color: Color(0xFFD4AF37),
          permission: 'rentals_create',
          defaultEnabled: true,
        ),
        GenericQuickActionConfig(
          id: 'rentals_list',
          title: 'قائمة الإيجارات',
          subtitle: 'عرض جميع العقود',
          icon: Icons.list_alt_outlined,
          color: Colors.teal,
          permission: 'rentals_view',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'rental_units',
          title: 'الوحدات الإيجارية',
          subtitle: 'إدارة الوحدات',
          icon: Icons.apartment_outlined,
          color: Colors.indigo,
          permission: 'rentals_view',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'settings',
          title: 'الإعدادات',
          subtitle: 'إعدادات الإيجارات',
          icon: Icons.settings_outlined,
          color: Colors.orange,
          permission: 'rentals_settings_manage',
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
      onAdd: onAddRental,
    );
  }
}


