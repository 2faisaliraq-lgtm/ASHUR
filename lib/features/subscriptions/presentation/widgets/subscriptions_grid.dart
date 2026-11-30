import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_grid.dart';
import '../../domain/entities/subscription_entity.dart';
import 'subscription_card.dart';

class SubscriptionsGrid extends StatelessWidget {
  const SubscriptionsGrid({
    required this.subscriptions,
    required this.onSubscriptionTap,
    super.key,
    this.isGridView = false,
  });
  final List<SubscriptionEntity> subscriptions;
  final Function(SubscriptionEntity) onSubscriptionTap;
  final bool isGridView;

  @override
  Widget build(BuildContext context) {
    return GenericGrid<SubscriptionEntity>(
      items: subscriptions,
      onItemTap: onSubscriptionTap,
      isGridView: isGridView,
      emptyIcon: Icons.subscriptions_outlined,
      emptyTitle: 'لا توجد اشتراكات',
      emptyMessage: 'ابدأ بإضافة اشتراك جديد',
      itemBuilder: (context, subscription) {
        if (isGridView) {
          return SubscriptionCard(
            subscription: subscription,
            onTap: () => onSubscriptionTap(subscription),
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: SubscriptionCard(
            subscription: subscription,
            onTap: () => onSubscriptionTap(subscription),
            isListView: true,
          ),
        );
      },
    );
  }
}

