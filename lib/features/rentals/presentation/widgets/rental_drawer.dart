import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/generic_drawer.dart';
import '../bloc/rental_bloc.dart';
import '../pages/rentals_log_page.dart';
import 'package:get_it/get_it.dart';

class RentalDrawer extends StatelessWidget {
  const RentalDrawer({
    super.key,
    this.currentRoute,
    this.onAddRental,
    this.onViewContracts,
    this.onViewReports,
    this.onViewPayments,
    this.onSettings,
  });
  final String? currentRoute;
  final VoidCallback? onAddRental;
  final VoidCallback? onViewContracts;
  final VoidCallback? onViewReports;
  final VoidCallback? onViewPayments;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    return GenericDrawer(
      currentRoute: currentRoute,
      headerTitle: 'إدارة الإيجارات',
      headerSubtitle: 'نظام إدارة المتاجر',
      sections: [
        GenericDrawerSection(
          title: 'الإيجارات الرئيسية',
          items: [
            GenericDrawerItem(
              icon: Icons.dashboard_outlined,
              title: 'لوحة التحكم',
              isSelected: currentRoute == 'dashboard',
              onTap: () => Navigator.of(context).pop(),
            ),
            GenericDrawerItem(
              icon: Icons.description_outlined,
              title: 'جميع العقود',
              isSelected: currentRoute == 'contracts',
              permission: 'rentals_view',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.pushNamed(context, AppRoutes.rentalsList);
              },
            ),
            GenericDrawerItem(
              icon: Icons.add_box_outlined,
              title: 'عقد جديد',
              isSelected: currentRoute == 'add_rental',
              permission: 'rentals_create',
              onTap: () {
                Navigator.of(context).pop();
                if (onAddRental != null) {
                  onAddRental!();
                } else {
                  Navigator.pushNamed(context, AppRoutes.createRental);
                }
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'الوحدات المؤجرة',
          permission: 'rentals_units_view',
          items: [
            GenericDrawerItem(
              icon: Icons.category,
              title: 'الأشياء القابلة للإيجار',
              isSelected: currentRoute == 'rental_units',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.pushNamed(context, AppRoutes.rentalUnits);
              },
            ),
            GenericDrawerItem(
              icon: Icons.people_outline,
              title: 'المستأجرين',
              isSelected: currentRoute == 'tenants',
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
            GenericDrawerItem(
              icon: Icons.apartment_outlined,
              title: 'الوحدات المؤجرة',
              isSelected: currentRoute == 'units',
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'التقارير والتحليل',
          permission: 'rentals_reports_view',
          items: [
            GenericDrawerItem(
              icon: Icons.analytics_outlined,
              title: 'التقارير',
              isSelected: currentRoute == '/rentals/reports',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.rentalsReports);
              },
            ),
            GenericDrawerItem(
              icon: Icons.payment_outlined,
              title: 'سجل الدفعات',
              isSelected: currentRoute == 'payments',
              permission: 'rentals_payments_view',
              onTap: () {
                Navigator.of(context).pop();
                if (onViewPayments != null) {
                  onViewPayments!();
                }
              },
            ),
            GenericDrawerItem(
              icon: Icons.history_outlined,
              title: 'سجل الإيجارات',
              isSelected: currentRoute == 'rentals_log',
              permission: 'rentals_logs_view',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => BlocProvider(
                      create: (context) => GetIt.instance<RentalBloc>(),
                      child: const RentalsLogPage(),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'الإعدادات',
          permission: 'rentals_settings_view',
          items: [
            GenericDrawerItem(
              icon: Icons.settings_outlined,
              title: 'إعدادات الإيجارات',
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


