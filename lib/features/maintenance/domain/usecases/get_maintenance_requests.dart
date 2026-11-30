import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_get_all_usecase.dart';
import '../entities/maintenance_request_entity.dart';
import '../repositories/maintenance_repository.dart';

/// حالة استخدام جلب طلبات الصيانة - تمتد من BaseGetAllUseCase
class GetMaintenanceRequests extends BaseGetAllUseCase<MaintenanceRequestEntity> {
  GetMaintenanceRequests(super.repository);

  @override
  Future<Either<Failure, List<MaintenanceRequestEntity>>> call(
    String organizationEmail,
  ) async =>
      repository.getMaintenanceRequests(organizationEmail);
}
