import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_get_paginated_usecase.dart';
import '../entities/customer_entity.dart';
import '../repositories/customer_repository.dart';

/// حالة استخدام جلب العملاء - تمتد من BaseGetPaginatedUseCase
class GetCustomers extends BaseGetPaginatedUseCase<CustomerEntity> {
  GetCustomers(super.repository);

  @override
  Future<Either<Failure, List<CustomerEntity>>> call(
    String organizationEmail, {
    bool forceRefresh = false,
  }) async =>
      repository.getCustomers(
        organizationEmail,
        forceRefresh: forceRefresh,
      );
}
