import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/widgets/empty_state_widget.dart';

class GenericGrid<T> extends StatelessWidget {
  const GenericGrid({
    required this.items,
    required this.onItemTap,
    required this.itemBuilder,
    super.key,
    this.isGridView = false,
    this.emptyIcon = Icons.people_outline,
    this.emptyTitle,
    this.emptyMessage,
    this.crossAxisCount = 2,
    this.childAspectRatio = 0.75,
    this.crossAxisSpacing = 8,
    this.mainAxisSpacing = 8,
  });
  final List<T> items;
  final Function(T) onItemTap;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final bool isGridView;
  final IconData emptyIcon;
  final String? emptyTitle;
  final String? emptyMessage;
  final int crossAxisCount;
  final double childAspectRatio;
  final double crossAxisSpacing;
  final double mainAxisSpacing;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: AppEmptyState(
          icon: Icons.people_outline,
          title: 'لا توجد عناصر',
          message: 'ابدأ بإضافة عنصر جديد',
        ),
      );
    }

    if (isGridView) {
      return _buildGridView(context);
    } else {
      return _buildListView(context);
    }
  }

  Widget _buildGridView(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: childAspectRatio,
          crossAxisSpacing: crossAxisSpacing,
          mainAxisSpacing: mainAxisSpacing,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final item = items[index];
            return itemBuilder(context, item);
          },
          childCount: items.length,
        ),
      ),
    );
  }

  Widget _buildListView(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final item = items[index];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: itemBuilder(context, item),
            );
          },
          childCount: items.length,
        ),
      ),
    );
  }
}
