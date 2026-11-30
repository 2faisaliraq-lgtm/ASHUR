import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/generic_drawer.dart';
import '../bloc/users_bloc.dart';
import '../pages/users_log_page.dart';
import 'package:get_it/get_it.dart';

class UsersDrawer extends StatelessWidget {
  const UsersDrawer({super.key, this.currentRoute});
  final String? currentRoute;

  @override
  Widget build(BuildContext context) {
    return GenericDrawer(
      currentRoute: currentRoute,
      headerTitle: 'إدارة المستخدمين',
      headerSubtitle: 'نظام إدارة المتاجر',
      sections: [
        GenericDrawerSection(
          title: 'قسم المستخدمين',
          items: [
            GenericDrawerItem(
              icon: Icons.dashboard_outlined,
              title: 'لوحة التحكم',
              isSelected: currentRoute == AppRoutes.dashboard,
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.dashboard);
              },
            ),
            GenericDrawerItem(
              icon: Icons.people_outline,
              title: 'جميع المستخدمين',
              isSelected: currentRoute == AppRoutes.users,
              permission: 'users_view',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.users);
              },
            ),
            GenericDrawerItem(
              icon: Icons.person_add_outlined,
              title: 'إضافة مستخدم',
              isSelected: currentRoute == AppRoutes.createUser,
              permission: 'users_create',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.createUser);
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'الإدارة',
          items: [
            GenericDrawerItem(
              icon: Icons.admin_panel_settings_outlined,
              title: 'إدارة الأدوار',
              isSelected: currentRoute == AppRoutes.rolesManagement,
              permission: 'roles_manage',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.rolesManagement);
              },
            ),
            GenericDrawerItem(
              icon: Icons.add_moderator_outlined,
              title: 'إضافة دور',
              isSelected: currentRoute == AppRoutes.createRole,
              permission: 'roles_create',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.createRole);
              },
            ),
            GenericDrawerItem(
              icon: Icons.security_outlined,
              title: 'الصلاحيات',
              permission: 'permissions_view',
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'التقارير والتحليل',
          permission: 'users_reports_view',
          items: [
            GenericDrawerItem(
              icon: Icons.analytics_outlined,
              title: 'تقارير المستخدمين',
              isSelected: currentRoute == AppRoutes.usersReports,
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.usersReports);
              },
            ),
            GenericDrawerItem(
              icon: Icons.history_outlined,
              title: 'سجل النشاطات',
              isSelected: currentRoute == AppRoutes.usersLog,
              permission: 'users_logs_view',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => BlocProvider<UsersBloc>.value(
                      value: GetIt.instance<UsersBloc>(),
                      child: const UsersLogPage(),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'الإعدادات',
          permission: 'users_settings_view',
          items: [
            GenericDrawerItem(
              icon: Icons.settings_outlined,
              title: 'إعدادات المستخدمين',
              isSelected: currentRoute == AppRoutes.usersSettings,
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.usersSettings);
              },
            ),
          ],
        ),
      ],
    );
  }
}


