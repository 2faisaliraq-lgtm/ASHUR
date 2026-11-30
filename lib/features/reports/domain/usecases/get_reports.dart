import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_get_all_usecase.dart';
import '../entities/report_entity.dart';
import '../repositories/report_repository.dart';

/// حالة استخدام جلب التقارير - تمتد من BaseGetAllUseCase
class GetReports extends BaseGetAllUseCase<ReportEntity> {
  GetReports(super.repository);

  @override
  Future<Either<Failure, List<ReportEntity>>> call(
    String organizationEmail,
  ) async =>
      repository.getReports(organizationEmail);
}
