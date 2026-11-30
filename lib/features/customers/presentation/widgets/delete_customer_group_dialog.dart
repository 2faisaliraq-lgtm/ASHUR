import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/widgets/generic_delete_dialog.dart';
import '../../domain/entities/customer_group_entity.dart';
import '../bloc/customer_bloc.dart';

/// نافذة حوار حذف مجموعة العملاء - تستخدم GenericDeleteDialog الموحد
class DeleteCustomerGroupDialog {
  static Future<void> show(
    BuildContext context,
    CustomerGroupEntity customerGroup,
    CustomerBloc customerBloc, {
    VoidCallback? onDeleted,
  }) async {
    return GenericDeleteDialog.show(
      context: context,
      title: 'حذف مجموعة العملاء',
      itemName: customerGroup.name,
      description: customerGroup.description,
      warningMessage:
          'تحذير: حذف المجموعة سيؤثر على جميع العملاء المرتبطين بها',
      icon: Icons.group,
      iconColor: Colors.cyan,
      deletePermission: 'customers_groups_delete',
      onDelete: () async {
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser == null || currentUser.email == null) {
          return Left(AuthFailure('خطأ في المصادقة'));
        }
        final repository = customerBloc.repository;
        return repository.deleteCustomerGroup(
          customerGroup.id,
          currentUser.email!,
        );
      },
      successMessage: 'تم حذف مجموعة العملاء بنجاح',
      errorPrefix: 'حدث خطأ',
      onDeleted: onDeleted,
    );
  }
}
