import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_create_usecase.dart';
import '../entities/report_entity.dart';
import '../repositories/report_repository.dart';

/// حالة استخدام إنشاء تقرير - تمتد من BaseCreateUseCase
class AddReport extends BaseCreateUseCase<ReportEntity, String> {
  AddReport(super.repository);

  @override
  Future<Either<Failure, String>> call(ReportEntity report) async =>
      repository.addReport(report);
}
