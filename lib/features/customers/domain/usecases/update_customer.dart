import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_update_usecase.dart';
import '../entities/customer_entity.dart';
import '../repositories/customer_repository.dart';

/// حالة استخدام تحديث عميل - تمتد من BaseUpdateUseCase
class UpdateCustomer extends BaseUpdateUseCase<CustomerEntity> {
  UpdateCustomer(super.repository);

  @override
  Future<Either<Failure, void>> call(
    CustomerEntity customer,
  ) async =>
      repository.updateCustomer(customer);
}
