import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_update_usecase.dart';
import '../entities/report_entity.dart';
import '../repositories/report_repository.dart';

/// حالة استخدام تحديث تقرير - تمتد من BaseUpdateUseCase
class UpdateReport extends BaseUpdateUseCase<ReportEntity> {
  UpdateReport(super.repository);

  @override
  Future<Either<Failure, void>> call(ReportEntity report) async =>
      repository.updateReport(report);
}
