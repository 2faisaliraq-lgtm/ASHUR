import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/generic_drawer.dart';
import '../../injection_container.dart';
import '../bloc/inventory_bloc.dart';
import '../pages/inventory_log_page.dart';

/// الشريط الجانبي الموحد لقسم المخزون
class InventoryDrawer extends StatelessWidget {
  const InventoryDrawer({
    super.key,
    this.currentRoute,
    this.onAddProduct,
    this.onManageCategories,
    this.onManageShelves,
    this.onViewReports,
    this.onViewMovements,
    this.onScanBarcode,
    this.onSettings,
  });
  final String? currentRoute;
  final VoidCallback? onAddProduct;
  final VoidCallback? onManageCategories;
  final VoidCallback? onManageShelves;
  final VoidCallback? onViewReports;
  final VoidCallback? onViewMovements;
  final VoidCallback? onScanBarcode;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    return GenericDrawer(
      currentRoute: currentRoute,
      headerTitle: 'إدارة المخزون',
      headerSubtitle: 'نظام إدارة المتاجر',
      sections: [
        GenericDrawerSection(
          title: 'المخزون الرئيسي',
          items: [
            GenericDrawerItem(
              icon: Icons.dashboard_outlined,
              title: 'لوحة التحكم',
              isSelected: currentRoute == 'dashboard',
              onTap: () => Navigator.of(context).pop(),
            ),
            GenericDrawerItem(
              icon: Icons.inventory_2_outlined,
              title: 'جميع المنتجات',
              isSelected: currentRoute == 'products',
              permission: 'inventory_view',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.productsList);
              },
            ),
            GenericDrawerItem(
              icon: Icons.add_box_outlined,
              title: 'إضافة منتج',
              isSelected: currentRoute == 'add_product',
              permission: 'inventory_create',
              onTap: () {
                Navigator.of(context).pop();
                if (onAddProduct != null) {
                  onAddProduct!();
                } else {
                  Navigator.of(context).pushNamed(AppRoutes.createProduct);
                }
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'التصنيف والتنظيم',
          permission: 'inventory_categories_view',
          items: [
            GenericDrawerItem(
              icon: Icons.category_outlined,
              title: 'الفئات',
              isSelected: currentRoute == 'categories',
              permission: 'inventory_categories_view',
              onTap: () {
                Navigator.of(context).pop();
                if (onManageCategories != null) {
                  onManageCategories!();
                } else {
                  Navigator.of(context).pushNamed(AppRoutes.categoriesList);
                }
              },
            ),
            GenericDrawerItem(
              icon: Icons.shelves,
              title: 'الرفوف',
              isSelected: currentRoute == 'shelves',
              permission: 'inventory_shelves_view',
              onTap: () {
                Navigator.of(context).pop();
                if (onManageShelves != null) {
                  onManageShelves!();
                } else {
                  Navigator.of(context).pushNamed(AppRoutes.shelvesList);
                }
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'التقارير والتحليل',
          permission: 'inventory_reports_view',
          items: [
            GenericDrawerItem(
              icon: Icons.analytics_outlined,
              title: 'التقارير',
              isSelected: currentRoute == '/inventory/reports',
              permission: 'inventory_reports_view',
              onTap: () {
                Navigator.of(context).pop();
                if (onViewReports != null) {
                  onViewReports!();
                } else {
                  Navigator.of(context).pushNamed(AppRoutes.inventoryReports);
                }
              },
            ),
            GenericDrawerItem(
              icon: Icons.history_outlined,
              title: 'سجل الحركات',
              isSelected: currentRoute == 'movements',
              permission: 'inventory_logs_view',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      value: context.read<InventoryBloc>(),
                      child: const InventoryLogPage(),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        GenericDrawerSection(
          title: 'الأدوات',
          permission: 'inventory_tools_view',
          items: [
            GenericDrawerItem(
              icon: Icons.qr_code_scanner_outlined,
              title: 'مسح الباركود',
              isSelected: currentRoute == 'barcode',
              permission: 'inventory_barcode_scan',
              onTap: () {
                Navigator.of(context).pop();
                if (onScanBarcode != null) {
                  onScanBarcode!();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('ميزة مسح الباركود قيد التطوير'),
                    ),
                  );
                }
              },
            ),
            GenericDrawerItem(
              icon: Icons.settings_outlined,
              title: 'إعدادات المخزون',
              isSelected: currentRoute == 'settings',
              permission: 'inventory_settings_view',
              onTap: () {
                Navigator.of(context).pop();
                if (onSettings != null) {
                  onSettings!();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('صفحة الإعدادات قيد التطوير'),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ],
    );
  }
}
