import 'package:dartz/dartz.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_delete_dialog.dart';
import '../../domain/entities/user_management_entity.dart';
import '../bloc/users_bloc.dart';

class DeleteUserDialog {
  static Future<void> show(
    BuildContext context,
    UserManagementEntity user,
    UsersBloc usersBloc, {
    VoidCallback? onDeleted,
  }) async {
    return GenericDeleteDialog.show(
      context: context,
      title: 'حذف المستخدم',
      itemName: user.name ?? user.email ?? 'مستخدم غير معروف',
      description: 'هل أنت متأكد من حذف هذا المستخدم؟',
      warningMessage: 'تحذير: لا يمكن التراجع عن هذا الإجراء',
      icon: Icons.person,
      deletePermission: 'users_delete',
      onDelete: () async {
        final repository = usersBloc.repository;
        return repository.deleteUser(user.id);
      },
      successMessage: 'تم حذف المستخدم بنجاح',
      errorPrefix: 'حدث خطأ',
      onDeleted: onDeleted,
    );
  }
}

