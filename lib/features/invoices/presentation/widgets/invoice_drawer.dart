import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/generic_drawer.dart';
import '../bloc/invoice_bloc.dart';
import '../pages/invoices_log_page.dart';
import '../../injection_container.dart';

class InvoiceDrawer extends StatelessWidget {
  const InvoiceDrawer({
    super.key,
    this.currentRoute,
    this.onAddInvoice,
    this.onViewInvoices,
    this.onViewReports,
    this.onViewPayments,
    this.onSettings,
  });
  final String? currentRoute;
  final VoidCallback? onAddInvoice;
  final VoidCallback? onViewInvoices;
  final VoidCallback? onViewReports;
  final VoidCallback? onViewPayments;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    return GenericDrawer(
      currentRoute: currentRoute,
      headerTitle: 'إدارة الفواتير',
      headerSubtitle: 'نظام إدارة المتاجر',
      sections: [
        GenericDrawerSection(
          title: 'الفواتير الرئيسية',
          items: [
            GenericDrawerItem(
              icon: Icons.dashboard_outlined,
              title: 'لوحة التحكم',
              isSelected: currentRoute == 'dashboard',
              onTap: () => Navigator.of(context).pop(),
            ),
            GenericDrawerItem(
              icon: Icons.list_alt_outlined,
              title: 'قائمة الفواتير',
              isSelected: currentRoute == 'invoices',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.pushNamed(context, '/invoices/list');
              },
            ),
            GenericDrawerItem(
              icon: Icons.archive_outlined,
              title: 'الفواتير المؤرشفة',
              isSelected: currentRoute == 'archived_invoices',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.pushNamed(context, AppRoutes.archivedInvoices);
              },
            ),
            GenericDrawerItem(
              icon: Icons.add_box_outlined,
              title: 'إضافة فاتورة',
              isSelected: currentRoute == 'add_invoice',
              onTap: () {
                Navigator.of(context).pop();
                if (onAddInvoice != null) {
                  onAddInvoice!();
                } else {
                  Navigator.pushNamed(context, AppRoutes.createInvoice);
                }
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'أنواع الفواتير',
          permission: 'invoices_types_view',
          items: [
            GenericDrawerItem(
              icon: Icons.shopping_cart_outlined,
              title: 'فواتير المبيعات',
              isSelected: currentRoute == 'sales',
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
            GenericDrawerItem(
              icon: Icons.shopping_bag_outlined,
              title: 'فواتير المشتريات',
              isSelected: currentRoute == 'purchases',
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
            GenericDrawerItem(
              icon: Icons.assignment_return_outlined,
              title: 'فواتير المرتجعات',
              isSelected: currentRoute == 'returns',
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'التقارير والتحليل',
          permission: 'invoices_reports_view',
          items: [
            GenericDrawerItem(
              icon: Icons.analytics_outlined,
              title: 'التقارير',
              isSelected: currentRoute == '/invoices/reports',
              onTap: () {
                Navigator.of(context).pop();
                if (onViewReports != null) {
                  onViewReports!();
                } else {
                  Navigator.of(context).pushNamed(AppRoutes.invoicesReports);
                }
              },
            ),
            GenericDrawerItem(
              icon: Icons.payment_outlined,
              title: 'سجل المدفوعات',
              isSelected: currentRoute == 'payments',
              permission: 'invoices_payments_view',
              onTap: () {
                Navigator.of(context).pop();
                if (onViewPayments != null) {
                  onViewPayments!();
                }
              },
            ),
            GenericDrawerItem(
              icon: Icons.history_outlined,
              title: 'سجل الفواتير',
              isSelected: currentRoute == 'history',
              permission: 'invoices_logs_view',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => BlocProvider(
                      create: (_) => getIt<InvoiceBloc>(),
                      child: const InvoicesLogPage(),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'الإعدادات',
          permission: 'invoices_settings_view',
          items: [
            GenericDrawerItem(
              icon: Icons.settings_outlined,
              title: 'إعدادات الفواتير',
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


