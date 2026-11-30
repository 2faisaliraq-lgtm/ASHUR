import 'package:material_ui/material_ui.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/generic_drawer.dart';

class SubscriptionDrawer extends StatelessWidget {
  const SubscriptionDrawer({
    super.key,
    this.currentRoute,
    this.onAddSubscription,
    this.onViewReports,
    this.onViewHistory,
    this.onSettings,
  });
  final String? currentRoute;
  final VoidCallback? onAddSubscription;
  final VoidCallback? onViewReports;
  final VoidCallback? onViewHistory;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    return GenericDrawer(
      currentRoute: currentRoute,
      headerTitle: 'إدارة الاشتراكات',
      headerSubtitle: 'نظام إدارة المتاجر',
      sections: [
        GenericDrawerSection(
          title: 'الاشتراكات الرئيسية',
          items: [
            GenericDrawerItem(
              icon: Icons.dashboard_outlined,
              title: 'لوحة التحكم',
              isSelected: currentRoute == 'dashboard',
              onTap: () => Navigator.of(context).pop(),
            ),
            GenericDrawerItem(
              icon: Icons.subscriptions_outlined,
              title: 'جميع الاشتراكات',
              isSelected: currentRoute == 'subscriptions',
              permission: 'subscriptions_view',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.subscriptionsList);
              },
            ),
            GenericDrawerItem(
              icon: Icons.add_box_outlined,
              title: 'إضافة اشتراك',
              isSelected: currentRoute == 'add_subscription',
              permission: 'subscriptions_create',
              onTap: () {
                Navigator.of(context).pop();
                if (onAddSubscription != null) {
                  onAddSubscription!();
                }
              },
            ),
            GenericDrawerItem(
              icon: Icons.category_outlined,
              title: 'أنواع الاشتراكات',
              isSelected: currentRoute == 'subscription_types',
              permission: 'subscription_types_view',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.subscriptionTypesList);
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'التقارير والتحليل',
          permission: 'subscriptions_reports_view',
          items: [
            GenericDrawerItem(
              icon: Icons.analytics_outlined,
              title: 'تقارير الاشتراكات',
              isSelected: currentRoute == 'reports',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.subscriptionsReports);
              },
            ),
            GenericDrawerItem(
              icon: Icons.history_outlined,
              title: 'سجل الاشتراكات',
              isSelected: currentRoute == 'history',
              permission: 'subscriptions_logs_view',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.subscriptionsLog);
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'الأدوات',
          permission: 'subscriptions_settings_view',
          items: [
            GenericDrawerItem(
              icon: Icons.settings_outlined,
              title: 'إعدادات الاشتراكات',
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


