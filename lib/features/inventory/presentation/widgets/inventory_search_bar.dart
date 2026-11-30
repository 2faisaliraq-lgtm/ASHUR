import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_search_bar.dart';

/// شريط البحث في المخزون
class InventorySearchBar extends GenericSearchBar {
  const InventorySearchBar({
    required super.onSearch,
    super.key,
    super.controller,
  }) : super(hintText: 'بحث في المنتجات...');
}
