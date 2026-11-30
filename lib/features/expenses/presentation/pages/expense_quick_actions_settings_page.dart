import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/assyrian_theme.dart';
import '../../../../core/widgets/generic_quick_actions_settings_page.dart';

/// صفحة إعدادات الإجراءات السريعة - اختيار الإجراءات المعروضة
class ExpenseQuickActionsSettingsPage extends StatelessWidget {
  const ExpenseQuickActionsSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GenericQuickActionsSettingsPage(
      title: 'إعدادات الإجراءات السريعة',
      prefsKey: 'expense_quick_actions',
      sectionName: 'المصاريف',
      actions: [
        GenericQuickActionSetting(
          id: 'add_expense',
          title: 'إضافة مصروف',
          subtitle: 'مصروف جديد',
          icon: Icons.add_circle_outline,
          color: AssyrianTheme.primaryGold,
          permission: 'expenses_create',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'expenses_list',
          title: 'قائمة المصاريف',
          subtitle: 'عرض جميع المصاريف',
          icon: Icons.list_alt_outlined,
          color: Colors.teal,
          permission: 'expenses_view',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'expenses_log',
          title: 'سجل المصاريف',
          subtitle: 'تتبع العمليات',
          icon: Icons.history_outlined,
          color: Colors.purple,
          permission: 'expenses_view',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'settings',
          title: 'الإعدادات',
          subtitle: 'إعدادات المصاريف',
          icon: Icons.settings_outlined,
          color: Colors.orange,
          permission: 'expenses_settings_manage',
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
