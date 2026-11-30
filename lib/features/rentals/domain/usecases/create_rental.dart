import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_create_usecase.dart';
import '../entities/rental_entity.dart';
import '../repositories/rental_repository.dart';

/// حالة استخدام إنشاء إيجار - تمتد من BaseCreateUseCase
class CreateRental extends BaseCreateUseCase<RentalEntity, void> {
  CreateRental(super.repository);

  @override
  Future<Either<Failure, void>> call(RentalEntity rental) async =>
      repository.createRental(rental);
}
