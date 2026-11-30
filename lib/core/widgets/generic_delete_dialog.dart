import 'package:dartz/dartz.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/error/failures.dart';
import '../../../core/widgets/delete_confirmation_dialog.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/permissions/permission_checker.dart';

class GenericDeleteDialog {
  static Future<void> show({
    required BuildContext context,
    required String title,
    required String itemName,
    required String description,
    required String warningMessage,
    required IconData icon,
    Color iconColor = Colors.red,
    required String deletePermission,
    required Future<Either<Failure, void>> Function() onDelete,
    required String successMessage,
    required String errorPrefix,
    VoidCallback? onDeleted,
  }) async {
    return DeleteConfirmationDialog.show(
      context,
      title: title,
      itemName: itemName,
      description: description,
      warningMessage: warningMessage,
      icon: icon,
      iconColor: iconColor,
      onConfirm: () => _confirmDelete(
        context: context,
        deletePermission: deletePermission,
        onDelete: onDelete,
        successMessage: successMessage,
        errorPrefix: errorPrefix,
        onDeleted: onDeleted,
      ),
    );
  }

  static Future<void> _confirmDelete({
    required BuildContext context,
    required String deletePermission,
    required Future<Either<Failure, void>> Function() onDelete,
    required String successMessage,
    required String errorPrefix,
    VoidCallback? onDeleted,
  }) async {
    final navigator = Navigator.of(context);

    LoadingWidget.showLoadingDialog(
      context,
      message: 'جاري الحذف',
      subtitle: 'الرجاء الانتظار ولا تغلق هذه النافذة...',
      icon: Icons.delete_forever,
      iconColor: Colors.red,
    );

    try {
      final permissionChecker = PermissionChecker();
      final hasDeletePermission =
          await permissionChecker.hasPermission(deletePermission);
      if (!hasDeletePermission) {
        if (navigator.canPop()) {
          navigator.pop();
        }
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('ليس لديك صلاحية لحذف هذا العنصر'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
        }
        return;
      }

      final result = await onDelete();

      if (navigator.canPop()) {
        navigator.pop();
      }

      await Future.delayed(const Duration(milliseconds: 100));

      result.fold(
        (failure) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(failure.message),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          }
        },
        (_) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(successMessage),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          }

          if (onDeleted != null) {
            Future.delayed(const Duration(milliseconds: 100), () {
              onDeleted();
            });
          }
        },
      );
    } on Exception catch (e) {
      if (navigator.canPop()) {
        navigator.pop();
      }

      await Future.delayed(const Duration(milliseconds: 100));

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$errorPrefix: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }
}
