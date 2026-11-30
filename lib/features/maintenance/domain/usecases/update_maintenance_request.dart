import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_update_usecase.dart';
import '../entities/maintenance_request_entity.dart';
import '../repositories/maintenance_repository.dart';

/// حالة استخدام: تحديث طلب صيانة - تمتد من BaseUpdateUseCase
class UpdateMaintenanceRequest extends BaseUpdateUseCase<MaintenanceRequestEntity> {
  UpdateMaintenanceRequest(super.repository);

  @override
  Future<Either<Failure, void>> call(MaintenanceRequestEntity request) async =>
      repository.updateMaintenanceRequest(request);
}
