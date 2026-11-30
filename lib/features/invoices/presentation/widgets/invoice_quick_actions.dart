import 'package:material_ui/material_ui.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/generic_quick_actions.dart';

class InvoiceQuickActions extends StatelessWidget {
  const InvoiceQuickActions({
    super.key,
    this.onAddInvoice,
    this.onRefresh,
    this.onSettings,
  });

  final VoidCallback? onAddInvoice;
  final VoidCallback? onRefresh;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    return GenericQuickActions(
      prefsKey: 'invoice_quick_actions',
      configs: const [
        GenericQuickActionConfig(
          id: 'add_invoice',
          title: 'إضافة فاتورة',
          subtitle: 'فاتورة جديدة',
          icon: Icons.receipt_long_outlined,
          color: Color(0xFFD4AF37),
          createPermission: 'invoices_sales_manage',
          defaultEnabled: true,
        ),
        GenericQuickActionConfig(
          id: 'invoices_list',
          title: 'قائمة الفواتير',
          subtitle: 'عرض جميع الفواتير',
          icon: Icons.list_alt_outlined,
          color: Colors.teal,
          viewPermission: 'invoices_sales_manage',
          defaultEnabled: true,
        ),
        GenericQuickActionConfig(
          id: 'archived_invoices',
          title: 'الفواتير المؤرشفة',
          subtitle: 'الفواتير القديمة',
          icon: Icons.archive_outlined,
          color: Colors.brown,
          viewPermission: 'invoices_sales_manage',
          defaultEnabled: true,
        ),
        GenericQuickActionConfig(
          id: 'templates',
          title: 'قوالب الفواتير',
          subtitle: 'تخصيص القوالب',
          icon: Icons.description_outlined,
          color: Colors.purple,
          permission: 'invoices_settings_manage',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'settings',
          title: 'الإعدادات',
          subtitle: 'إعدادات الفواتير',
          icon: Icons.settings_outlined,
          color: Colors.orange,
          permission: 'invoices_settings_manage',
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
      onAdd: onAddInvoice,
    );
  }
}


