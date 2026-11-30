import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/assyrian_theme.dart';
import '../../../../core/widgets/generic_quick_actions_settings_page.dart';

/// صفحة إعدادات الإجراءات السريعة - اختيار الإجراءات المعروضة
class ReportQuickActionsSettingsPage extends StatelessWidget {
  const ReportQuickActionsSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GenericQuickActionsSettingsPage(
      title: 'إعدادات الإجراءات السريعة',
      prefsKey: 'report_quick_actions',
      sectionName: 'التقارير',
      actions: [
        GenericQuickActionSetting(
          id: 'add_report',
          title: 'إنشاء تقرير',
          subtitle: 'تقرير جديد',
          icon: Icons.add_chart_outlined,
          color: AssyrianTheme.primaryGold,
          permission: 'reports_create',
          defaultEnabled: true,
        ),
        GenericQuickActionSetting(
          id: 'reports_list',
          title: 'قائمة التقارير',
          subtitle: 'عرض جميع التقارير',
          icon: Icons.list_alt_outlined,
          color: Colors.teal,
          permission: 'reports_view',
          defaultEnabled: true,
        ),
        GenericQuickActionSetting(
          id: 'reports_log',
          title: 'سجل التقارير',
          subtitle: 'تتبع العمليات',
          icon: Icons.history_outlined,
          color: Colors.purple,
          permission: 'reports_view',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'cashbox',
          title: 'الصندوق',
          subtitle: 'تقرير الصندوق',
          icon: Icons.payments_outlined,
          color: const Color(0xFFD4AF37),
          permission: 'cashbox_view',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'export',
          title: 'تصدير',
          subtitle: 'تصدير التقارير',
          icon: Icons.file_download_outlined,
          color: Colors.cyan,
          permission: 'reports_export',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'settings',
          title: 'الإعدادات',
          subtitle: 'إعدادات التقارير',
          icon: Icons.settings_outlined,
          color: Colors.orange,
          permission: 'reports_settings_manage',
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
