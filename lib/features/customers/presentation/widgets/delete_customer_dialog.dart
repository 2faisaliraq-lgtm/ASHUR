import 'package:dartz/dartz.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_delete_dialog.dart';
import '../../domain/entities/customer_entity.dart';
import '../bloc/customer_bloc.dart';

class DeleteCustomerDialog {
  static Future<void> show(
    BuildContext context,
    CustomerEntity customer,
    CustomerBloc customerBloc, {
    VoidCallback? onDeleted,
  }) async {
    return GenericDeleteDialog.show(
      context: context,
      title: 'حذف العميل',
      itemName: customer.name,
      description: 'هل أنت متأكد من حذف هذا العميل؟',
      warningMessage: 'تحذير: لا يمكن التراجع عن هذا الإجراء',
      icon: Icons.person,
      iconColor: Colors.blue,
      deletePermission: 'customers_delete',
      onDelete: () async {
        final repository = customerBloc.repository;
        return repository.deleteCustomer(
          customer.id,
          customer.organizationEmail,
        );
      },
      successMessage: 'تم حذف العميل بنجاح',
      errorPrefix: 'حدث خطأ',
      onDeleted: onDeleted,
    );
  }
}

