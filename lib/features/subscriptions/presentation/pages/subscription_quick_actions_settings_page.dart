import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/assyrian_theme.dart';
import '../../../../core/widgets/generic_quick_actions_settings_page.dart';

/// صفحة إعدادات الإجراءات السريعة - اختيار الإجراءات المعروضة
class SubscriptionQuickActionsSettingsPage extends StatelessWidget {
  const SubscriptionQuickActionsSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GenericQuickActionsSettingsPage(
      title: 'إعدادات الإجراءات السريعة',
      prefsKey: 'subscription_quick_actions',
      sectionName: 'الاشتراكات',
      actions: [
        GenericQuickActionSetting(
          id: 'add_subscription',
          title: 'إضافة اشتراك',
          subtitle: 'اشتراك جديد',
          icon: Icons.subscriptions_outlined,
          color: AssyrianTheme.primaryGold,
          permission: 'subscriptions_create',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'subscriptions_list',
          title: 'الاشتراكات',
          subtitle: 'قائمة الاشتراكات',
          icon: Icons.list_alt_outlined,
          color: Colors.teal,
          permission: 'subscriptions_view',
          defaultEnabled: false,
        ),
        GenericQuickActionSetting(
          id: 'subscription_types',
          title: 'أنواع الاشتراكات',
          subtitle: 'إدارة الأنواع',
          icon: Icons.category_outlined,
          color: Colors.purple,
          permission: 'subscriptions_settings_manage',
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
          id: 'settings',
          title: 'الإعدادات',
          subtitle: 'إعدادات الاشتراكات',
          icon: Icons.settings_outlined,
          color: Colors.orange,
          permission: 'subscriptions_settings_manage',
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
