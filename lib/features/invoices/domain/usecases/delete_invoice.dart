import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_delete_usecase.dart';
import '../repositories/invoice_repository.dart';

/// حالة استخدام حذف فاتورة - تمتد من BaseDeleteUseCase
class DeleteInvoice extends BaseDeleteUseCase {
  DeleteInvoice(super.repository);

  @override
  Future<Either<Failure, void>> call(
    String id,
    String organizationEmail,
  ) async =>
      repository.deleteInvoice(id, organizationEmail);
}
