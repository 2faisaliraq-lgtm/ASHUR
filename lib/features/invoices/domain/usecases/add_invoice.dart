import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_create_usecase.dart';
import '../entities/invoice_entity.dart';
import '../repositories/invoice_repository.dart';

/// حالة استخدام إنشاء فاتورة - تمتد من BaseCreateUseCase
class AddInvoice extends BaseCreateUseCase<InvoiceEntity, void> {
  AddInvoice(super.repository);

  @override
  Future<Either<Failure, void>> call(
    InvoiceEntity invoice,
  ) async =>
      repository.addInvoice(invoice);
}
