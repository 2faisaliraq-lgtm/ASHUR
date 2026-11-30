import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_update_usecase.dart';
import '../entities/rental_entity.dart';
import '../repositories/rental_repository.dart';

/// حالة استخدام تحديث إيجار - تمتد من BaseUpdateUseCase
class UpdateRental extends BaseUpdateUseCase<RentalEntity> {
  UpdateRental(super.repository);

  @override
  Future<Either<Failure, void>> call(RentalEntity rental) async =>
      repository.updateRental(rental);
}
