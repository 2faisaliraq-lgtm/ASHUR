import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_get_all_usecase.dart';
import '../entities/subscription_entity.dart';
import '../repositories/subscription_repository.dart';

/// حالة استخدام جلب الاشتراكات - تمتد من BaseGetAllUseCase
class GetSubscriptions extends BaseGetAllUseCase<SubscriptionEntity> {
  GetSubscriptions(super.repository);

  @override
  Future<Either<Failure, List<SubscriptionEntity>>> call(
    String organizationEmail,
  ) async =>
      repository.getSubscriptions(organizationEmail);
}
