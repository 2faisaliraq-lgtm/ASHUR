import 'package:material_ui/material_ui.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/generic_drawer.dart';

class ExpenseDrawer extends StatelessWidget {
  const ExpenseDrawer({
    super.key,
    this.currentRoute,
    this.onAddExpense,
    this.onViewExpenses,
    this.onViewReports,
    this.onViewHistory,
    this.onSettings,
  });
  final String? currentRoute;
  final VoidCallback? onAddExpense;
  final VoidCallback? onViewExpenses;
  final VoidCallback? onViewReports;
  final VoidCallback? onViewHistory;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    return GenericDrawer(
      currentRoute: currentRoute,
      headerTitle: 'إدارة المصاريف',
      headerSubtitle: 'نظام إدارة المتاجر',
      sections: [
        GenericDrawerSection(
          title: 'المصاريف الرئيسية',
          items: [
            GenericDrawerItem(
              icon: Icons.dashboard_outlined,
              title: 'لوحة التحكم',
              isSelected: currentRoute == 'dashboard',
              onTap: () => Navigator.of(context).pop(),
            ),
            GenericDrawerItem(
              icon: Icons.receipt_long_outlined,
              title: 'جميع المصاريف',
              isSelected: currentRoute == 'expenses',
              permission: 'expenses_view',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.pushNamed(context, '/expenses/list');
              },
            ),
            GenericDrawerItem(
              icon: Icons.add_box_outlined,
              title: 'إضافة مصروف',
              isSelected: currentRoute == 'add_expense',
              permission: 'expenses_create',
              onTap: () {
                Navigator.of(context).pop();
                if (onAddExpense != null) {
                  onAddExpense!();
                } else {
                  Navigator.pushNamed(context, AppRoutes.createExpense);
                }
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'أنواع المصاريف',
          permission: 'expenses_types_view',
          items: [
            GenericDrawerItem(
              icon: Icons.business_outlined,
              title: 'مصاريف تشغيلية',
              isSelected: currentRoute == 'operational',
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
            GenericDrawerItem(
              icon: Icons.build_outlined,
              title: 'مصاريف صيانة',
              isSelected: currentRoute == 'maintenance',
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
            GenericDrawerItem(
              icon: Icons.people_outlined,
              title: 'مصاريف الموظفين',
              isSelected: currentRoute == 'employees',
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
            GenericDrawerItem(
              icon: Icons.more_horiz_outlined,
              title: 'مصاريف أخرى',
              isSelected: currentRoute == 'other',
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'التقارير والتحليل',
          permission: 'expenses_reports_view',
          items: [
            GenericDrawerItem(
              icon: Icons.analytics_outlined,
              title: 'التقارير',
              isSelected: currentRoute == '/expenses/reports',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.expensesReports);
              },
            ),
            GenericDrawerItem(
              icon: Icons.history_outlined,
              title: 'سجل المصاريف',
              isSelected: currentRoute == '/expenses/log',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.pushNamed(context, '/expenses/log');
              },
            ),
            GenericDrawerItem(
              icon: Icons.pie_chart_outline,
              title: 'تحليل المصاريف',
              isSelected: currentRoute == 'analysis',
              permission: 'expenses_analysis_view',
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'الإعدادات',
          permission: 'expenses_settings_view',
          items: [
            GenericDrawerItem(
              icon: Icons.category_outlined,
              title: 'فئات المصاريف',
              isSelected: currentRoute == 'categories',
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
            GenericDrawerItem(
              icon: Icons.settings_outlined,
              title: 'إعدادات المصاريف',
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


