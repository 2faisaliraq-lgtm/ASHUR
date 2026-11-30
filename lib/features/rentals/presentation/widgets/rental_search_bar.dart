import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_search_bar.dart';

class RentalSearchBar extends GenericSearchBar {
  const RentalSearchBar({
    required super.onSearch,
    super.key,
  }) : super(hintText: 'بحث في عقود الإيجار...');
}

