import 'package:material_ui/material_ui.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/generic_quick_actions.dart';

class SubscriptionQuickActions extends StatelessWidget {
  const SubscriptionQuickActions({
    super.key,
    this.onAddSubscription,
    this.onRefresh,
    this.onSettings,
  });

  final VoidCallback? onAddSubscription;
  final VoidCallback? onRefresh;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    return GenericQuickActions(
      prefsKey: 'subscription_quick_actions',
      configs: const [
        GenericQuickActionConfig(
          id: 'add_subscription',
          title: 'إضافة اشتراك',
          subtitle: 'اشتراك جديد',
          icon: Icons.subscriptions_outlined,
          color: Color(0xFFD4AF37),
          permission: 'subscriptions_create',
          defaultEnabled: true,
        ),
        GenericQuickActionConfig(
          id: 'subscriptions_list',
          title: 'الاشتراكات',
          subtitle: 'قائمة الاشتراكات',
          icon: Icons.list_alt_outlined,
          color: Colors.teal,
          permission: 'subscriptions_view',
          defaultEnabled: false,
        ),
        GenericQuickActionConfig(
          id: 'subscription_types',
          title: 'أنواع الاشتراكات',
          subtitle: 'إدارة الأنواع',
          icon: Icons.category_outlined,
          color: Colors.purple,
          permission: 'subscriptions_settings_manage',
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
          id: 'settings',
          title: 'الإعدادات',
          subtitle: 'إعدادات الاشتراكات',
          icon: Icons.settings_outlined,
          color: Colors.orange,
          permission: 'subscriptions_settings_manage',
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
      onAdd: onAddSubscription,
    );
  }
}


