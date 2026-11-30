import 'package:dartz/dartz.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_delete_dialog.dart';
import '../../domain/entities/invoice_entity.dart';
import '../bloc/invoice_bloc.dart';

class DeleteInvoiceDialog {
  static Future<void> show(
    BuildContext context,
    InvoiceEntity invoice,
    InvoiceBloc invoiceBloc, {
    VoidCallback? onDeleted,
  }) async {
    return GenericDeleteDialog.show(
      context: context,
      title: 'حذف الفاتورة',
      itemName: 'فاتورة رقم ${invoice.invoiceNumber}',
      description: 'هل أنت متأكد من حذف هذه الفاتورة؟',
      warningMessage: 'تحذير: لا يمكن التراجع عن هذا الإجراء',
      icon: Icons.receipt,
      iconColor: Colors.purple,
      deletePermission: 'invoices_delete',
      onDelete: () async {
        final repository = invoiceBloc.repository;
        return repository.deleteInvoice(
          invoice.id,
          invoice.organizationEmail,
        );
      },
      successMessage: 'تم حذف الفاتورة بنجاح',
      errorPrefix: 'حدث خطأ',
      onDeleted: onDeleted,
    );
  }
}

