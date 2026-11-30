import 'package:material_ui/material_ui.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/navigation/navigation_service.dart';
import '../../../../core/permissions/permission_checker.dart';
import '../../../../core/widgets/generic_quick_actions.dart';
import '../../../../core/widgets/generic_quick_actions_settings_page.dart';

class QuickActionsCard extends StatefulWidget {
  const QuickActionsCard({super.key});

  @override
  State<QuickActionsCard> createState() => _QuickActionsCardState();
}

class _QuickActionsCardState extends State<QuickActionsCard> {
  final PermissionChecker _permissionChecker = PermissionChecker();
  Map<String, bool> _userPermissions = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    final syncPermissions = _permissionChecker.getCurrentPermissionsSync();
    _userPermissions = {};
    for (final p in syncPermissions) {
      _userPermissions[p] = true;
    }
    _loadUserPermissions();
  }

  Future<void> _loadUserPermissions() async {
    final permissions = await _permissionChecker.getUserPermissions();
    final permissionsMap = <String, bool>{};

    for (final permission in permissions) {
      permissionsMap[permission] = true;
    }

    if (mounted) {
      setState(() {
        _userPermissions = permissionsMap;
        _isLoading = false;
      });
    }
  }

  bool _hasPermission(String permission) {
    return _userPermissions[permission] ?? false;
  }

  bool _hasAnyInvoicePermission() {
    return _hasPermission('invoices_sales_manage') ||
        _hasPermission('invoices_purchase_manage') ||
        _hasPermission('invoices_cash_manage') ||
        _hasPermission('invoices_subscription_manage') ||
        _hasPermission('invoices_sales_return_manage');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
      );
    }

    return GenericQuickActions(
      prefsKey: 'dashboard_quick_actions',
      configs: [
        if (_hasPermission('customers_create'))
          GenericQuickActionConfig(
            id: 'add_customer',
            title: 'إضافة عميل',
            subtitle: 'عميل جديد',
            icon: Icons.person_add_outlined,
            color: Colors.blue,
            permission: 'customers_create',
            defaultEnabled: false,
          ),
        if (_hasPermission('customers_view'))
          GenericQuickActionConfig(
            id: 'customers_list',
            title: 'العملاء',
            subtitle: 'قائمة العملاء',
            icon: Icons.list_alt_outlined,
            color: Colors.blue,
            permission: 'customers_view',
            defaultEnabled: false,
          ),
        if (_hasPermission('customers_settings_manage'))
          GenericQuickActionConfig(
            id: 'customer_groups',
            title: 'مجموعات العملاء',
            subtitle: 'إدارة المجموعات',
            icon: Icons.groups_outlined,
            color: Colors.blue,
            permission: 'customers_settings_manage',
            defaultEnabled: false,
          ),
        if (_hasPermission('inventory_create'))
          GenericQuickActionConfig(
            id: 'add_product',
            title: 'إضافة منتج',
            subtitle: 'منتج جديد',
            icon: Icons.add_shopping_cart_outlined,
            color: Colors.orange,
            permission: 'inventory_create',
            defaultEnabled: false,
          ),
        if (_hasPermission('inventory_view'))
          GenericQuickActionConfig(
            id: 'products_list',
            title: 'المنتجات',
            subtitle: 'قائمة المنتجات',
            icon: Icons.inventory_2_outlined,
            color: Colors.orange,
            permission: 'inventory_view',
            defaultEnabled: false,
          ),
        if (_hasPermission('inventory_categories_manage'))
          GenericQuickActionConfig(
            id: 'categories',
            title: 'الفئات',
            subtitle: 'إدارة الفئات',
            icon: Icons.category_outlined,
            color: Colors.orange,
            permission: 'inventory_categories_manage',
            defaultEnabled: false,
          ),
        if (_hasPermission('inventory_view'))
          GenericQuickActionConfig(
            id: 'shelves',
            title: 'الأرفف',
            subtitle: 'إدارة الأرفف',
            icon: Icons.storage_outlined,
            color: Colors.orange,
            permission: 'inventory_view',
            defaultEnabled: false,
          ),
        if (_hasPermission('subscriptions_create'))
          GenericQuickActionConfig(
            id: 'add_subscription',
            title: 'إضافة اشتراك',
            subtitle: 'اشتراك جديد',
            icon: Icons.subscriptions_outlined,
            color: Colors.purple,
            permission: 'subscriptions_create',
            defaultEnabled: false,
          ),
        if (_hasPermission('subscriptions_view'))
          GenericQuickActionConfig(
            id: 'subscriptions_list',
            title: 'الاشتراكات',
            subtitle: 'قائمة الاشتراكات',
            icon: Icons.list_alt_outlined,
            color: Colors.purple,
            permission: 'subscriptions_view',
            defaultEnabled: false,
          ),
        if (_hasPermission('subscriptions_settings_manage'))
          GenericQuickActionConfig(
            id: 'subscription_types',
            title: 'أنواع الاشتراكات',
            subtitle: 'إدارة الأنواع',
            icon: Icons.category_outlined,
            color: Colors.purple,
            permission: 'subscriptions_settings_manage',
            defaultEnabled: false,
          ),
        if (_hasPermission('maintenance_create'))
          GenericQuickActionConfig(
            id: 'add_maintenance',
            title: 'إضافة صيانة',
            subtitle: 'طلب جديد',
            icon: Icons.build_circle_outlined,
            color: Colors.teal,
            permission: 'maintenance_create',
            defaultEnabled: false,
          ),
        if (_hasPermission('maintenance_view'))
          GenericQuickActionConfig(
            id: 'maintenance_list',
            title: 'الصيانة',
            subtitle: 'قائمة الصيانة',
            icon: Icons.list_alt_outlined,
            color: Colors.teal,
            permission: 'maintenance_view',
            defaultEnabled: false,
          ),
        if (_hasPermission('rentals_create'))
          GenericQuickActionConfig(
            id: 'add_rental',
            title: 'إضافة إيجار',
            subtitle: 'عقد جديد',
            icon: Icons.home_work_outlined,
            color: Colors.green,
            permission: 'rentals_create',
            defaultEnabled: false,
          ),
        if (_hasPermission('rentals_view'))
          GenericQuickActionConfig(
            id: 'rentals_list',
            title: 'الإيجارات',
            subtitle: 'قائمة الإيجارات',
            icon: Icons.list_alt_outlined,
            color: Colors.green,
            permission: 'rentals_view',
            defaultEnabled: false,
          ),
        if (_hasPermission('rentals_view'))
          GenericQuickActionConfig(
            id: 'rental_units',
            title: 'الوحدات',
            subtitle: 'الوحدات الإيجارية',
            icon: Icons.apartment_outlined,
            color: Colors.green,
            permission: 'rentals_view',
            defaultEnabled: false,
          ),
        if (_hasAnyInvoicePermission())
          GenericQuickActionConfig(
            id: 'add_invoice',
            title: 'إضافة فاتورة',
            subtitle: 'فاتورة جديدة',
            icon: Icons.receipt_long_outlined,
            color: Colors.indigo,
            permission: null,
            defaultEnabled: false,
          ),
        if (_hasAnyInvoicePermission())
          GenericQuickActionConfig(
            id: 'invoices_list',
            title: 'الفواتير',
            subtitle: 'قائمة الفواتير',
            icon: Icons.list_alt_outlined,
            color: Colors.indigo,
            permission: null,
            defaultEnabled: false,
          ),
        if (_hasAnyInvoicePermission())
          GenericQuickActionConfig(
            id: 'archived_invoices',
            title: 'الأرشيف',
            subtitle: 'الفواتير المؤرشفة',
            icon: Icons.archive_outlined,
            color: Colors.indigo,
            permission: null,
            defaultEnabled: false,
          ),
        if (_hasPermission('expenses_create'))
          GenericQuickActionConfig(
            id: 'add_expense',
            title: 'إضافة مصروف',
            subtitle: 'مصروف جديد',
            icon: Icons.add_circle_outline,
            color: Colors.red,
            permission: 'expenses_create',
            defaultEnabled: false,
          ),
        if (_hasPermission('expenses_view'))
          GenericQuickActionConfig(
            id: 'expenses_list',
            title: 'المصاريف',
            subtitle: 'قائمة المصاريف',
            icon: Icons.list_alt_outlined,
            color: Colors.red,
            permission: 'expenses_view',
            defaultEnabled: false,
          ),
        if (_hasPermission('reports_view'))
          GenericQuickActionConfig(
            id: 'reports',
            title: 'التقارير',
            subtitle: 'عرض التقارير',
            icon: Icons.analytics_outlined,
            color: Colors.brown,
            permission: 'reports_view',
            defaultEnabled: false,
          ),
        if (_hasPermission('reports_create'))
          GenericQuickActionConfig(
            id: 'create_report',
            title: 'إنشاء تقرير',
            subtitle: 'تقرير جديد',
            icon: Icons.add_chart_outlined,
            color: Colors.brown,
            permission: 'reports_create',
            defaultEnabled: false,
          ),
        if (_hasPermission('cashbox_view'))
          GenericQuickActionConfig(
            id: 'cashbox',
            title: 'الصندوق',
            subtitle: 'تقرير الصندوق',
            icon: Icons.payments_outlined,
            color: Color(0xFFD4AF37),
            permission: 'cashbox_view',
            defaultEnabled: false,
          ),
        if (_hasPermission('users_create'))
          GenericQuickActionConfig(
            id: 'add_user',
            title: 'إضافة مستخدم',
            subtitle: 'مستخدم جديد',
            icon: Icons.person_add_outlined,
            color: Color(0xFFD4AF37),
            permission: 'users_create',
            defaultEnabled: false,
          ),
        if (_hasPermission('users_view'))
          GenericQuickActionConfig(
            id: 'users_list',
            title: 'المستخدمين',
            subtitle: 'قائمة المستخدمين',
            icon: Icons.list_alt_outlined,
            color: Color(0xFFD4AF37),
            permission: 'users_view',
            defaultEnabled: false,
          ),
        if (_hasPermission('roles_manage'))
          GenericQuickActionConfig(
            id: 'roles_management',
            title: 'الأدوار',
            subtitle: 'إدارة الأدوار',
            icon: Icons.security_outlined,
            color: Color(0xFFD4AF37),
            permission: 'roles_manage',
            defaultEnabled: false,
          ),
      ],
      onRefresh: () {},
      onSettings: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => GenericQuickActionsSettingsPage(
              title: 'إعدادات الإجراءات السريعة',
              prefsKey: 'dashboard_quick_actions',
              sectionName: 'الرئيسية',
              actions: const [
                GenericQuickActionSetting(
                  id: 'add_customer',
                  title: 'إضافة عميل',
                  subtitle: 'عميل جديد',
                  icon: Icons.person_add_outlined,
                  color: Colors.blue,
                  permission: 'customers_create',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'customers_list',
                  title: 'العملاء',
                  subtitle: 'قائمة العملاء',
                  icon: Icons.list_alt_outlined,
                  color: Colors.blue,
                  permission: 'customers_view',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'customer_groups',
                  title: 'مجموعات العملاء',
                  subtitle: 'إدارة المجموعات',
                  icon: Icons.groups_outlined,
                  color: Colors.blue,
                  permission: 'customers_settings_manage',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'add_product',
                  title: 'إضافة منتج',
                  subtitle: 'منتج جديد',
                  icon: Icons.add_shopping_cart_outlined,
                  color: Colors.orange,
                  permission: 'inventory_create',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'products_list',
                  title: 'المنتجات',
                  subtitle: 'قائمة المنتجات',
                  icon: Icons.inventory_2_outlined,
                  color: Colors.orange,
                  permission: 'inventory_view',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'categories',
                  title: 'الفئات',
                  subtitle: 'إدارة الفئات',
                  icon: Icons.category_outlined,
                  color: Colors.orange,
                  permission: 'inventory_categories_manage',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'shelves',
                  title: 'الأرفف',
                  subtitle: 'إدارة الأرفف',
                  icon: Icons.storage_outlined,
                  color: Colors.orange,
                  permission: 'inventory_view',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'add_subscription',
                  title: 'إضافة اشتراك',
                  subtitle: 'اشتراك جديد',
                  icon: Icons.subscriptions_outlined,
                  color: Colors.purple,
                  permission: 'subscriptions_create',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'subscriptions_list',
                  title: 'الاشتراكات',
                  subtitle: 'قائمة الاشتراكات',
                  icon: Icons.list_alt_outlined,
                  color: Colors.purple,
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
                  id: 'add_maintenance',
                  title: 'إضافة صيانة',
                  subtitle: 'طلب جديد',
                  icon: Icons.build_circle_outlined,
                  color: Colors.teal,
                  permission: 'maintenance_create',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'maintenance_list',
                  title: 'الصيانة',
                  subtitle: 'قائمة الصيانة',
                  icon: Icons.list_alt_outlined,
                  color: Colors.teal,
                  permission: 'maintenance_view',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'add_rental',
                  title: 'إضافة إيجار',
                  subtitle: 'عقد جديد',
                  icon: Icons.home_work_outlined,
                  color: Colors.green,
                  permission: 'rentals_create',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'rentals_list',
                  title: 'الإيجارات',
                  subtitle: 'قائمة الإيجارات',
                  icon: Icons.list_alt_outlined,
                  color: Colors.green,
                  permission: 'rentals_view',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'rental_units',
                  title: 'الوحدات',
                  subtitle: 'الوحدات الإيجارية',
                  icon: Icons.apartment_outlined,
                  color: Colors.green,
                  permission: 'rentals_view',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'add_invoice',
                  title: 'إضافة فاتورة',
                  subtitle: 'فاتورة جديدة',
                  icon: Icons.receipt_long_outlined,
                  color: Colors.indigo,
                  permission: null,
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'invoices_list',
                  title: 'الفواتير',
                  subtitle: 'قائمة الفواتير',
                  icon: Icons.list_alt_outlined,
                  color: Colors.indigo,
                  permission: null,
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'archived_invoices',
                  title: 'الأرشيف',
                  subtitle: 'الفواتير المؤرشفة',
                  icon: Icons.archive_outlined,
                  color: Colors.indigo,
                  permission: null,
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'add_expense',
                  title: 'إضافة مصروف',
                  subtitle: 'مصروف جديد',
                  icon: Icons.add_circle_outline,
                  color: Colors.red,
                  permission: 'expenses_create',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'expenses_list',
                  title: 'المصاريف',
                  subtitle: 'قائمة المصاريف',
                  icon: Icons.list_alt_outlined,
                  color: Colors.red,
                  permission: 'expenses_view',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'reports',
                  title: 'التقارير',
                  subtitle: 'عرض التقارير',
                  icon: Icons.analytics_outlined,
                  color: Colors.brown,
                  permission: 'reports_view',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'create_report',
                  title: 'إنشاء تقرير',
                  subtitle: 'تقرير جديد',
                  icon: Icons.add_chart_outlined,
                  color: Colors.brown,
                  permission: 'reports_create',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'cashbox',
                  title: 'الصندوق',
                  subtitle: 'تقرير الصندوق',
                  icon: Icons.payments_outlined,
                  color: Color(0xFFD4AF37),
                  permission: 'cashbox_view',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'add_user',
                  title: 'إضافة مستخدم',
                  subtitle: 'مستخدم جديد',
                  icon: Icons.person_add_outlined,
                  color: Color(0xFFD4AF37),
                  permission: 'users_create',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'users_list',
                  title: 'المستخدمين',
                  subtitle: 'قائمة المستخدمين',
                  icon: Icons.list_alt_outlined,
                  color: Color(0xFFD4AF37),
                  permission: 'users_view',
                  defaultEnabled: false,
                ),
                GenericQuickActionSetting(
                  id: 'roles_management',
                  title: 'الأدوار',
                  subtitle: 'إدارة الأدوار',
                  icon: Icons.security_outlined,
                  color: Color(0xFFD4AF37),
                  permission: 'roles_manage',
                  defaultEnabled: false,
                ),
              ],
            ),
          ),
        );
      },
      onAdd: () {},
    );
  }
}
