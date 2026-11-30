import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_grid.dart';
import '../../domain/entities/inventory_movement_entity.dart';
import '../../domain/entities/product_entity.dart';
import 'product_card.dart';

/// شبكة المنتجات
class ProductsGrid extends StatelessWidget {
  const ProductsGrid({
    required this.products,
    required this.onProductTap,
    required this.onQuantityUpdate,
    super.key,
    this.isGridView = false,
  });
  final List<ProductEntity> products;
  final Function(ProductEntity) onProductTap;
  final Function(String, double, MovementType, String?) onQuantityUpdate;
  final bool isGridView;

  @override
  Widget build(BuildContext context) {
    return GenericGrid<ProductEntity>(
      items: products,
      onItemTap: onProductTap,
      isGridView: isGridView,
      emptyIcon: Icons.inventory_2_outlined,
      emptyTitle: 'لا توجد منتجات',
      emptyMessage: 'ابدأ بإضافة منتج جديد',
      itemBuilder: (context, product) {
        return ProductCard(
          product: product,
          onTap: () => onProductTap(product),
          onQuantityUpdate: (newQuantity, movementType, reason) {
            onQuantityUpdate(product.id, newQuantity, movementType, reason);
          },
          isListView: !isGridView,
        );
      },
    );
  }
}
