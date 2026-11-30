import 'package:material_ui/material_ui.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/generic_drawer.dart';
import '../bloc/maintenance_bloc.dart';
import '../pages/maintenance_log_page.dart';
import 'package:get_it/get_it.dart';

class MaintenanceDrawer extends StatelessWidget {
  const MaintenanceDrawer({
    super.key,
    this.currentRoute,
    this.onAddRequest,
    this.onViewReports,
    this.onViewHistory,
    this.onSettings,
  });
  final String? currentRoute;
  final VoidCallback? onAddRequest;
  final VoidCallback? onViewReports;
  final VoidCallback? onViewHistory;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    return GenericDrawer(
      currentRoute: currentRoute,
      headerTitle: 'إدارة الصيانة',
      headerSubtitle: 'نظام إدارة المتاجر',
      sections: [
        GenericDrawerSection(
          title: 'الصيانة الرئيسية',
          items: [
            GenericDrawerItem(
              icon: Icons.dashboard_outlined,
              title: 'لوحة التحكم',
              isSelected: currentRoute == 'dashboard',
              onTap: () => Navigator.of(context).pop(),
            ),
            GenericDrawerItem(
              icon: Icons.build_circle_outlined,
              title: 'جميع طلبات الصيانة',
              isSelected: currentRoute == 'maintenance',
              permission: 'maintenance_view',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.maintenanceList);
              },
            ),
            GenericDrawerItem(
              icon: Icons.add_box_outlined,
              title: 'إضافة طلب صيانة',
              isSelected: currentRoute == 'add_request',
              permission: 'maintenance_create',
              onTap: () {
                Navigator.of(context).pop();
                if (onAddRequest != null) {
                  onAddRequest!();
                }
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'التقارير والتحليل',
          permission: 'maintenance_reports_view',
          items: [
            GenericDrawerItem(
              icon: Icons.analytics_outlined,
              title: 'التقارير',
              isSelected: currentRoute == '/maintenance/reports',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.maintenanceReports);
              },
            ),
            GenericDrawerItem(
              icon: Icons.history_outlined,
              title: 'سجل الصيانة',
              isSelected: currentRoute == 'history',
              permission: 'maintenance_logs_view',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const MaintenanceLogPage(),
                  ),
                );
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'الأدوات',
          permission: 'maintenance_settings_view',
          items: [
            GenericDrawerItem(
              icon: Icons.settings_outlined,
              title: 'إعدادات الصيانة',
              isSelected: currentRoute == 'settings',
              onTap: () {
                Navigator.of(context).pop();
                if (onSettings != null) {
                  onSettings!();
                }
              },
            ),
          ],
        ),
      ],
    );
  }
}


