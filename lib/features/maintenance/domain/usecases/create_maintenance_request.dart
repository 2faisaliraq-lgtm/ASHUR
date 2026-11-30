import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_create_usecase.dart';
import '../entities/maintenance_request_entity.dart';
import '../repositories/maintenance_repository.dart';

/// حالة استخدام: إنشاء طلب صيانة - تمتد من BaseCreateUseCase
class CreateMaintenanceRequest extends BaseCreateUseCase<MaintenanceRequestEntity, String> {
  CreateMaintenanceRequest(super.repository);

  @override
  Future<Either<Failure, String>> call(MaintenanceRequestEntity request) async =>
      repository.createMaintenanceRequest(request);
}
