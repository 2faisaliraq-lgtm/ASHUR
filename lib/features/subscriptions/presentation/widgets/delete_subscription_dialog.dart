import 'package:dartz/dartz.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_delete_dialog.dart';
import '../../domain/entities/subscription_entity.dart';
import '../bloc/subscription_bloc.dart';

class DeleteSubscriptionDialog {
  static Future<void> show(
    BuildContext context,
    SubscriptionEntity subscriptionEntity,
    SubscriptionBloc subscriptionBloc, {
    VoidCallback? onDeleted,
  }) async {
    return GenericDeleteDialog.show(
      context: context,
      title: 'حذف الاشتراك',
      itemName: subscriptionEntity.name,
      description: 'هل أنت متأكد من حذف هذا الاشتراك؟',
      warningMessage: 'تحذير: لا يمكن التراجع عن هذا الإجراء',
      icon: Icons.subscriptions,
      iconColor: Colors.orange,
      deletePermission: 'subscriptions_delete',
      onDelete: () async {
        final repository = subscriptionBloc.repository;
        return repository.deleteSubscription(subscriptionEntity.id);
      },
      successMessage: 'تم حذف الاشتراك بنجاح',
      errorPrefix: 'حدث خطأ',
      onDeleted: onDeleted,
    );
  }
}

