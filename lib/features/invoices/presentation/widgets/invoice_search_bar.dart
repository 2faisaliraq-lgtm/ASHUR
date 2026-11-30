import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_search_bar.dart';

class InvoiceSearchBar extends GenericSearchBar {
  const InvoiceSearchBar({
    required super.onSearch,
    super.key,
    super.controller,
  }) : super(hintText: 'بحث في الفواتير...');
}

