import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_update_usecase.dart';
import '../entities/invoice_entity.dart';
import '../repositories/invoice_repository.dart';

/// حالة استخدام تحديث فاتورة - تمتد من BaseUpdateUseCase
class UpdateInvoice extends BaseUpdateUseCase<InvoiceEntity> {
  UpdateInvoice(super.repository);

  @override
  Future<Either<Failure, void>> call(
    InvoiceEntity invoice,
  ) async =>
      repository.updateInvoice(invoice);
}
