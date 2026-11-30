import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_get_all_usecase.dart';
import '../entities/rental_entity.dart';
import '../repositories/rental_repository.dart';

/// حالة استخدام جلب الإيجارات - تمتد من BaseGetAllUseCase
class GetRentals extends BaseGetAllUseCase<RentalEntity> {
  GetRentals(super.repository);

  @override
  Future<Either<Failure, List<RentalEntity>>> call(
    String organizationEmail,
  ) async =>
      repository.getRentals(organizationEmail);
}
