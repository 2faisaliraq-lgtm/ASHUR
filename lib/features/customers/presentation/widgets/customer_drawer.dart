import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/generic_drawer.dart';
import '../bloc/customer_bloc.dart';
import '../pages/customers_log_page.dart';

class CustomerDrawer extends StatelessWidget {
  const CustomerDrawer({
    super.key,
    this.currentRoute,
    this.onAddCustomer,
    this.onViewCustomers,
    this.onViewReports,
    this.onSettings,
  });
  final String? currentRoute;
  final VoidCallback? onAddCustomer;
  final VoidCallback? onViewCustomers;
  final VoidCallback? onViewReports;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    return GenericDrawer(
      currentRoute: currentRoute,
      headerTitle: 'إدارة العملاء',
      headerSubtitle: 'نظام إدارة المتاجر',
      sections: [
        GenericDrawerSection(
          title: 'العملاء الرئيسية',
          items: [
            GenericDrawerItem(
              icon: Icons.dashboard_outlined,
              title: 'لوحة التحكم',
              isSelected: currentRoute == 'dashboard',
              onTap: () => Navigator.of(context).pop(),
            ),
            GenericDrawerItem(
              icon: Icons.people_outline,
              title: 'جميع العملاء',
              isSelected: currentRoute == AppRoutes.customersList,
              permission: 'customers_view',
              onTap: () {
                Navigator.of(context).pop();
                if (onViewCustomers != null) {
                  onViewCustomers!();
                } else {
                  Navigator.of(context).pushNamed(AppRoutes.customersList);
                }
              },
            ),
            GenericDrawerItem(
              icon: Icons.person_add_outlined,
              title: 'إضافة عميل',
              isSelected: currentRoute == AppRoutes.createCustomer,
              permission: 'customers_create',
              onTap: () {
                Navigator.of(context).pop();
                if (onAddCustomer != null) {
                  onAddCustomer!();
                } else {
                  Navigator.of(context).pushNamed(AppRoutes.createCustomer);
                }
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'إدارة المجموعات',
          permission: 'customers_groups_view',
          items: [
            GenericDrawerItem(
              icon: Icons.group_outlined,
              title: 'مجموعات العملاء',
              isSelected: currentRoute == 'customer_groups',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.customerGroupsList);
              },
            ),
            GenericDrawerItem(
              icon: Icons.group_add_outlined,
              title: 'إضافة مجموعة',
              isSelected: currentRoute == 'create_customer_group',
              permission: 'customers_groups_create',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.createCustomerGroup);
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'التقارير والتحليل',
          permission: 'customers_reports_view',
          items: [
            GenericDrawerItem(
              icon: Icons.analytics_outlined,
              title: 'تقارير العملاء',
              isSelected: currentRoute == AppRoutes.customersReports,
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.customersReports);
              },
            ),
            GenericDrawerItem(
              icon: Icons.history_outlined,
              title: 'سجل العملاء',
              permission: 'customers_logs_view',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => BlocProvider(
                      create: (context) => GetIt.instance<CustomerBloc>(),
                      child: const CustomersLogPage(),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'الإعدادات',
          permission: 'customers_settings_view',
          items: [
            GenericDrawerItem(
              icon: Icons.settings_outlined,
              title: 'إعدادات العملاء',
              isSelected: currentRoute == 'settings',
              onTap: () {
                Navigator.of(context).pop();
                if (onSettings != null) onSettings!();
              },
            ),
          ],
        ),
      ],
    );
  }
}


