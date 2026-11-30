import 'package:material_ui/material_ui.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/generic_quick_actions.dart';

class ReportQuickActions extends StatelessWidget {
  const ReportQuickActions({
    super.key,
    this.onAddReport,
    this.onExportReports,
    this.onRefresh,
    this.onSettings,
  });

  final VoidCallback? onAddReport;
  final VoidCallback? onExportReports;
  final VoidCallback? onRefresh;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    return GenericQuickActions(
      prefsKey: 'report_quick_actions',
      configs: const [
        GenericQuickActionConfig(
          id: 'add_report',
          title: 'إنشاء تقرير',
          subtitle: 'تقرير جديد',
          icon: Icons.add_chart_outlined,
          color: Color(0xFFD4AF37),
          permission: 'reports_create',
          defaultEnabled: true,
        ),
        GenericQuickActionConfig(
          id: 'reports_list',
          title: 'قائمة التقارير',
          subtitle: 'عرض جميع التقارير',
          icon: Icons.list_alt_outlined,
          color: Colors.teal,
          permission: 'reports_view',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'reports_log',
          title: 'سجل التقارير',
          subtitle: 'تتبع العمليات',
          icon: Icons.history_outlined,
          color: Colors.purple,
          permission: 'reports_view',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'cashbox',
          title: 'الصندوق',
          subtitle: 'تقرير الصندوق',
          icon: Icons.payments_outlined,
          color: Color(0xFFD4AF37),
          permission: 'cashbox_view',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'export',
          title: 'تصدير',
          subtitle: 'تصدير التقارير',
          icon: Icons.file_download_outlined,
          color: Colors.cyan,
          permission: 'reports_export',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'settings',
          title: 'الإعدادات',
          subtitle: 'إعدادات التقارير',
          icon: Icons.settings_outlined,
          color: Colors.orange,
          permission: 'reports_settings_manage',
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
      onAdd: onAddReport,
    );
  }
}


