import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/assyrian_theme.dart';
import '../../../../core/widgets/generic_quick_actions_settings_page.dart';

/// صفحة إعدادات الإجراءات السريعة - اختيار الإجراءات المعروضة
class InvoiceQuickActionsSettingsPage extends StatelessWidget {
  const InvoiceQuickActionsSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GenericQuickActionsSettingsPage(
      title: 'إعدادات الإجراءات السريعة',
      prefsKey: 'invoice_quick_actions',
      sectionName: 'الفواتير',
      showPermissionCheck: true,
      actions: [
        GenericQuickActionSetting(
          id: 'add_invoice',
          title: 'إضافة فاتورة',
          subtitle: 'فاتورة جديدة',
          icon: Icons.receipt_long_outlined,
          color: AssyrianTheme.primaryGold,
          permission: 'invoices_sales_manage',
          alternativePermissions: [
            'invoices_purchase_manage',
            'invoices_cash_manage',
            'invoices_subscription_manage',
            'invoices_sales_return_manage',
          ],
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'invoices_list',
          title: 'قائمة الفواتير',
          subtitle: 'عرض جميع الفواتير',
          icon: Icons.list_alt_outlined,
          color: Colors.teal,
          permission: 'invoices_sales_manage',
          alternativePermissions: [
            'invoices_purchase_manage',
            'invoices_cash_manage',
            'invoices_subscription_manage',
            'invoices_sales_return_manage',
          ],
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'archived_invoices',
          title: 'الفواتير المؤرشفة',
          subtitle: 'الفواتير القديمة',
          icon: Icons.archive_outlined,
          color: Colors.brown,
          permission: 'invoices_sales_manage',
          alternativePermissions: [
            'invoices_purchase_manage',
            'invoices_cash_manage',
            'invoices_subscription_manage',
            'invoices_sales_return_manage',
          ],
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'templates',
          title: 'قوالب الفواتير',
          subtitle: 'تخصيص القوالب',
          icon: Icons.description_outlined,
          color: Colors.purple,
          permission: 'invoices_settings_manage',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'settings',
          title: 'الإعدادات',
          subtitle: 'إعدادات الفواتير',
          icon: Icons.settings_outlined,
          color: Colors.orange,
          permission: 'invoices_settings_manage',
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
