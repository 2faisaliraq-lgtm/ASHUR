import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_search_bar.dart';

class MaintenanceSearchBar extends GenericSearchBar {
  const MaintenanceSearchBar({
    required super.onSearch,
    super.key,
  }) : super(hintText: 'بحث في طلبات الصيانة...');
}

