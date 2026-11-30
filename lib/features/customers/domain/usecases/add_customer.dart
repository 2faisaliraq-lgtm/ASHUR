import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_create_usecase.dart';
import '../entities/customer_entity.dart';
import '../repositories/customer_repository.dart';

/// حالة استخدام إنشاء عميل - تمتد من BaseCreateUseCase
class AddCustomer extends BaseCreateUseCase<CustomerEntity, CustomerEntity> {
  AddCustomer(super.repository);

  @override
  Future<Either<Failure, CustomerEntity>> call(
    CustomerEntity customer,
  ) async =>
      repository.addCustomer(customer);
}
