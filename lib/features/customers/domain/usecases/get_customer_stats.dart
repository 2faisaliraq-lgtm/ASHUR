import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_get_stats_usecase.dart';
import '../entities/customer_stats_entity.dart';
import '../repositories/customer_repository.dart';

/// حالة استخدام جلب إحصائيات العملاء - تمتد من BaseGetStatsUseCase
class GetCustomerStats extends BaseGetStatsUseCase<CustomerStatsEntity> {
  GetCustomerStats(super.repository);

  @override
  Future<Either<Failure, CustomerStatsEntity>> call(
    String organizationEmail,
  ) async =>
      repository.getCustomerStats(organizationEmail);
}
