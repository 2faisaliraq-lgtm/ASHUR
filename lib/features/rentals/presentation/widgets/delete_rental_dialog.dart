import 'package:dartz/dartz.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_delete_dialog.dart';
import '../../domain/entities/rental_entity.dart';
import '../bloc/rental_bloc.dart';

class DeleteRentalDialog {
  static Future<void> show(
    BuildContext context,
    RentalEntity rental,
    RentalBloc rentalBloc, {
    VoidCallback? onDeleted,
  }) {
    return GenericDeleteDialog.show(
      context: context,
      title: 'حذف عقد الإيجار',
      itemName: rental.itemName,
      description:
          'المستأجر: ${rental.renterName}\nسعر الإيجار: ${rental.rentalPrice}',
      warningMessage: 'تحذير: لا يمكن التراجع عن هذا الإجراء',
      icon: Icons.home,
      iconColor: Colors.teal,
      deletePermission: 'rentals_delete',
      onDelete: () async {
        final repository = rentalBloc.repository;
        final currentUser = const String.fromEnvironment('CURRENT_USER_EMAIL');
        return repository.deleteRental(rental.id, currentUser);
      },
      successMessage: 'تم حذف عقد الإيجار بنجاح',
      errorPrefix: 'حدث خطأ',
      onDeleted: onDeleted,
    );
  }
}

