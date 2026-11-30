import 'package:material_ui/material_ui.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/generic_drawer.dart';

class ReportDrawer extends StatelessWidget {
  const ReportDrawer({
    super.key,
    this.currentRoute,
    this.onAddReport,
    this.onViewReports,
    this.onViewFinancialReports,
    this.onViewInventoryReports,
    this.onViewSalesReports,
    this.onViewExpenseReports,
    this.onSettings,
  });
  final String? currentRoute;
  final VoidCallback? onAddReport;
  final VoidCallback? onViewReports;
  final VoidCallback? onViewFinancialReports;
  final VoidCallback? onViewInventoryReports;
  final VoidCallback? onViewSalesReports;
  final VoidCallback? onViewExpenseReports;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    return GenericDrawer(
      currentRoute: currentRoute,
      headerTitle: 'إدارة التقارير',
      headerSubtitle: 'نظام إدارة المتاجر',
      sections: [
        GenericDrawerSection(
          title: 'التقارير الرئيسية',
          items: [
            GenericDrawerItem(
              icon: Icons.dashboard_outlined,
              title: 'لوحة التحكم',
              isSelected: currentRoute == 'dashboard',
              onTap: () => Navigator.of(context).pop(),
            ),
            GenericDrawerItem(
              icon: Icons.assessment_outlined,
              title: 'جميع التقارير',
              isSelected: currentRoute == 'reports',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.pushNamed(context, '/reports/list');
              },
            ),
            GenericDrawerItem(
              icon: Icons.add_box_outlined,
              title: 'إنشاء تقرير',
              isSelected: currentRoute == 'add_report',
              onTap: () {
                Navigator.of(context).pop();
                if (onAddReport != null) {
                  onAddReport!();
                }
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'أنواع التقارير',
          items: [
            GenericDrawerItem(
              icon: Icons.attach_money_outlined,
              title: 'التقارير المالية',
              isSelected: currentRoute == 'financial',
              onTap: () {
                Navigator.of(context).pop();
                if (onViewFinancialReports != null) {
                  onViewFinancialReports!();
                }
              },
            ),
            GenericDrawerItem(
              icon: Icons.inventory_outlined,
              title: 'تقارير المخزون',
              isSelected: currentRoute == 'inventory',
              onTap: () {
                Navigator.of(context).pop();
                if (onViewInventoryReports != null) {
                  onViewInventoryReports!();
                }
              },
            ),
            GenericDrawerItem(
              icon: Icons.shopping_cart_outlined,
              title: 'تقارير المبيعات',
              isSelected: currentRoute == 'sales',
              onTap: () {
                Navigator.of(context).pop();
                if (onViewSalesReports != null) {
                  onViewSalesReports!();
                }
              },
            ),
            GenericDrawerItem(
              icon: Icons.receipt_long_outlined,
              title: 'تقارير المصاريف',
              isSelected: currentRoute == 'expenses',
              onTap: () {
                Navigator.of(context).pop();
                if (onViewExpenseReports != null) {
                  onViewExpenseReports!();
                }
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'الإعدادات',
          items: [
            GenericDrawerItem(
              icon: Icons.payments_outlined,
              title: 'الصندوق',
              isSelected: currentRoute == '/reports/cashbox',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.pushNamed(context, '/reports/cashbox');
              },
            ),
            GenericDrawerItem(
              icon: Icons.history_outlined,
              title: 'سجل التقارير',
              isSelected: currentRoute == '/reports/log',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.pushNamed(context, '/reports/log');
              },
            ),
            GenericDrawerItem(
              icon: Icons.settings_outlined,
              title: 'إعدادات التقارير',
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


