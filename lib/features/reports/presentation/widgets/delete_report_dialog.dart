import 'package:dartz/dartz.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_delete_dialog.dart';
import '../../domain/entities/report_entity.dart';
import '../bloc/report_bloc.dart';

class DeleteReportDialog {
  static Future<void> show(
    BuildContext context,
    ReportEntity report,
    ReportBloc reportBloc, {
    VoidCallback? onDeleted,
  }) {
    return GenericDeleteDialog.show(
      context: context,
      title: 'حذف التقرير',
      itemName: report.title,
      description: report.description.isNotEmpty
          ? report.description
          : 'النوع: ${report.type}',
      warningMessage: 'تحذير: لا يمكن التراجع عن هذا الإجراء',
      icon: Icons.assessment,
      iconColor: Colors.brown,
      deletePermission: 'reports_delete',
      onDelete: () async {
        final repository = reportBloc.repository;
        return repository.deleteReport(report.id, '');
      },
      successMessage: 'تم حذف التقرير بنجاح',
      errorPrefix: 'حدث خطأ',
      onDeleted: onDeleted,
    );
  }
}

