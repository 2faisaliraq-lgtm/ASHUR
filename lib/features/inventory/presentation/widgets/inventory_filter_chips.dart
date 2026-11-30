import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_filter_chips.dart';
import '../../domain/entities/category_entity.dart';
import '../bloc/inventory_bloc.dart';

/// رقائق فلترة المخزون
class InventoryFilterChips extends StatelessWidget {
  const InventoryFilterChips({
    required this.categories,
    required this.onCategoryChanged,
    required this.onStockFilterChanged,
    super.key,
    this.selectedCategoryId,
    this.stockFilter,
  });
  final List<CategoryEntity> categories;
  final String? selectedCategoryId;
  final StockFilter? stockFilter;
  final Function(String?) onCategoryChanged;
  final Function(StockFilter?) onStockFilterChanged;

  @override
  Widget build(BuildContext context) {
    final items = <GenericFilterChipItem>[
      GenericFilterChipItem(label: 'الكل', value: null),
      ...categories.map(
        (category) => GenericFilterChipItem(
          label: category.name,
          value: category.id,
        ),
      ),
    ];

    final stockItems = <GenericFilterChipItem>[
      GenericFilterChipItem(label: 'متوفر', value: StockFilter.inStock.toString()),
      GenericFilterChipItem(label: 'مخزون منخفض', value: StockFilter.lowStock.toString()),
      GenericFilterChipItem(label: 'نافد', value: StockFilter.outOfStock.toString()),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          GenericFilterChips(
            items: items,
            selectedFilter: selectedCategoryId,
            onFilterChanged: onCategoryChanged,
          ),
          const SizedBox(width: 16),
          GenericFilterChips(
            items: stockItems,
            selectedFilter: stockFilter?.toString(),
            onFilterChanged: (val) => onStockFilterChanged(StockFilter.values.firstWhere((e) => e.toString() == val, orElse: () => StockFilter.inStock)),
          ),
        ],
      ),
    );
  }
}
