import 'package:dartz/dartz.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_delete_dialog.dart';
import '../../domain/entities/maintenance_request_entity.dart';
import '../bloc/maintenance_bloc.dart';

class DeleteMaintenanceDialog {
  static Future<void> show(
    BuildContext context,
    MaintenanceRequestEntity maintenanceRequest,
    MaintenanceBloc maintenanceBloc, {
    VoidCallback? onDeleted,
  }) {
    return GenericDeleteDialog.show(
      context: context,
      title: 'حذف طلب الصيانة',
      itemName: maintenanceRequest.title,
      description: maintenanceRequest.description.isNotEmpty
          ? maintenanceRequest.description
          : '',
      warningMessage: 'تحذير: لا يمكن التراجع عن هذا الإجراء',
      icon: Icons.build,
      deletePermission: 'maintenance_delete',
      onDelete: () async {
        final repository = maintenanceBloc.repository;
        return repository.deleteMaintenanceRequest(
          maintenanceRequest.id,
          '',
        );
      },
      successMessage: 'تم حذف طلب الصيانة بنجاح',
      errorPrefix: 'حدث خطأ',
      onDeleted: onDeleted,
    );
  }
}

