import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_create_usecase.dart';
import '../entities/rental_unit_entity.dart';
import '../repositories/rental_unit_repository.dart';

/// حالة استخدام إنشاء وحدة إيجار - تمتد من BaseCreateUseCase
class CreateRentalUnit extends BaseCreateUseCase<RentalUnitEntity, void> {
  CreateRentalUnit(super.repository);

  @override
  Future<Either<Failure, void>> call(RentalUnitEntity params) async =>
      repository.createRentalUnit(params);
}
