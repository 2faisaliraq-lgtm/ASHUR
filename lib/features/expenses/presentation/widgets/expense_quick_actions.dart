import 'package:material_ui/material_ui.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/generic_quick_actions.dart';

class ExpenseQuickActions extends StatelessWidget {
  const ExpenseQuickActions({
    super.key,
    this.onAddExpense,
    this.onRefresh,
    this.onSettings,
  });

  final VoidCallback? onAddExpense;
  final VoidCallback? onRefresh;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    return GenericQuickActions(
      prefsKey: 'expense_quick_actions',
      configs: const [
        GenericQuickActionConfig(
          id: 'add_expense',
          title: 'إضافة مصروف',
          subtitle: 'مصروف جديد',
          icon: Icons.add_circle_outline,
          color: Color(0xFFD4AF37),
          permission: 'expenses_create',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'expenses_list',
          title: 'قائمة المصاريف',
          subtitle: 'عرض جميع المصاريف',
          icon: Icons.list_alt_outlined,
          color: Colors.teal,
          permission: 'expenses_view',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'expenses_log',
          title: 'سجل المصاريف',
          subtitle: 'تتبع العمليات',
          icon: Icons.history_outlined,
          color: Colors.purple,
          permission: 'expenses_view',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'settings',
          title: 'الإعدادات',
          subtitle: 'إعدادات المصاريف',
          icon: Icons.settings_outlined,
          color: Colors.orange,
          permission: 'expenses_settings_manage',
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
          defaultEnabled: false,
        ),
      ],
      onRefresh: onRefresh,
      onSettings: onSettings,
      onAdd: onAddExpense,
    );
  }
}


