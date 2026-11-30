import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_get_all_usecase.dart';
import '../entities/invoice_entity.dart';
import '../repositories/invoice_repository.dart';

/// حالة استخدام جلب الفواتير - تمتد من BaseGetAllUseCase
class GetInvoices extends BaseGetAllUseCase<InvoiceEntity> {
  GetInvoices(super.repository);

  @override
  Future<Either<Failure, List<InvoiceEntity>>> call(
    String organizationEmail,
  ) async =>
      repository.getInvoices(organizationEmail);
}
