import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_search_bar.dart';

class ReportSearchBar extends GenericSearchBar {
  const ReportSearchBar({
    required super.onSearch,
    super.key,
    super.controller,
  }) : super(hintText: 'بحث في التقارير...');
}

