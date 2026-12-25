import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/services/enabled_modules_service.dart';
import '../../../../core/theme/assyrian_theme.dart';
import '../../../../core/widgets/generic_drawer.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class DashboardDrawer extends StatelessWidget {
  const DashboardDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return GenericDrawer(
      headerTitle: 'آشور',
      headerSubtitle: 'نظام إدارة المستخدمين',
      sections: [
        GenericDrawerSection(
          title: 'الرئيسية',
          items: [
            GenericDrawerItem(
              icon: Icons.dashboard,
              title: 'الصفحة الرئيسية',
              isSelected: true,
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'إدارة المستخدمين',
          permission: 'users_view',
          items: [
            GenericDrawerItem(
              icon: Icons.people,
              title: 'إدارة المستخدمين',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/users/list');
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'إدارة العملاء',
          permission: 'customers_view',
          items: [
            GenericDrawerItem(
              icon: Icons.people_outline,
              title: 'إدارة العملاء',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/customers/list');
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'إدارة المخزون',
          permission: 'inventory_view',
          items: [
            GenericDrawerItem(
              icon: Icons.inventory_2,
              title: 'إدارة المخزون',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/inventory/list');
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'إدارة الاشتراكات',
          permission: 'subscriptions_view',
          items: [
            GenericDrawerItem(
              icon: Icons.subscriptions,
              title: 'إدارة الاشتراكات',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/subscriptions/list');
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'إدارة الفواتير',
          permission: null,
          items: [
            GenericDrawerItem(
              icon: Icons.receipt_long,
              title: 'إدارة الفواتير',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/invoices/list');
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'إدارة الإيجارات',
          permission: 'rentals_view',
          items: [
            GenericDrawerItem(
              icon: Icons.home_work,
              title: 'إدارة الإيجارات',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/rentals/list');
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'إدارة الصيانة',
          permission: 'maintenance_view',
          items: [
            GenericDrawerItem(
              icon: Icons.build,
              title: 'إدارة الصيانة',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/maintenance/list');
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'إدارة المصروفات',
          permission: 'expenses_view',
          items: [
            GenericDrawerItem(
              icon: Icons.money_off,
              title: 'إدارة المصروفات',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/expenses/list');
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'التقارير',
          permission: 'reports_view',
          items: [
            GenericDrawerItem(
              icon: Icons.analytics,
              title: 'التقارير والإحصائيات',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/reports/list');
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'الإعدادات',
          permission: 'settings_view',
          items: [
            GenericDrawerItem(
              icon: Icons.settings,
              title: 'الإعدادات',
              onTap: () {
                final navigator = Navigator.of(context);
                navigator.pop();
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (navigator.mounted) {
                    navigator.pushNamed('/settings/list');
                  }
                });
              },
            ),
          ],
        ),
      ],
    );
  }
}
