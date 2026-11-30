import 'package:dartz/dartz.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_delete_dialog.dart';
import '../../domain/entities/expense_entity.dart';
import '../bloc/expense_bloc.dart';

class DeleteExpenseDialog {
  static Future<void> show(
    BuildContext context,
    ExpenseEntity expense,
    ExpenseBloc expenseBloc, {
    VoidCallback? onDeleted,
  }) async {
    return GenericDeleteDialog.show(
      context: context,
      title: 'حذف المصروف',
      itemName: expense.title,
      description: 'هل أنت متأكد من حذف هذا المصروف؟',
      warningMessage: 'تحذير: لا يمكن التراجع عن هذا الإجراء',
      icon: Icons.money_off,
      iconColor: Colors.orange,
      deletePermission: 'expenses_delete',
      onDelete: () async {
        final repository = expenseBloc.repository;
        return repository.deleteExpense(
          expense.id,
          expense.organizationEmail,
        );
      },
      successMessage: 'تم حذف المصروف بنجاح',
      errorPrefix: 'حدث خطأ',
      onDeleted: onDeleted,
    );
  }
}

