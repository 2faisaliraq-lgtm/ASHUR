import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_update_usecase.dart';
import '../entities/rental_unit_entity.dart';
import '../repositories/rental_unit_repository.dart';

/// حالة استخدام تحديث وحدة إيجار - تمتد من BaseUpdateUseCase
class UpdateRentalUnit extends BaseUpdateUseCase<RentalUnitEntity> {
  UpdateRentalUnit(super.repository);

  @override
  Future<Either<Failure, void>> call(RentalUnitEntity params) async =>
      repository.updateRentalUnit(params);
}
