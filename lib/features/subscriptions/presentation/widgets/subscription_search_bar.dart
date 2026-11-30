import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_search_bar.dart';

class SubscriptionSearchBar extends GenericSearchBar {
  const SubscriptionSearchBar({
    required super.onSearch,
    super.key,
    super.controller,
  }) : super(hintText: 'بحث في الاشتراكات...');
}

