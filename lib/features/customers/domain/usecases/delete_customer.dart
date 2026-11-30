import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_delete_usecase.dart';
import '../repositories/customer_repository.dart';

/// حالة استخدام حذف عميل - تمتد من BaseDeleteUseCase
class DeleteCustomer extends BaseDeleteUseCase {
  DeleteCustomer(super.repository);

  @override
  Future<Either<Failure, void>> call(
    String id,
    String organizationEmail,
  ) async =>
      repository.deleteCustomer(id, organizationEmail);
}
