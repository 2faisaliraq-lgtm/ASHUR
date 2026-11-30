import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_delete_usecase.dart';
import '../repositories/report_repository.dart';

/// حالة استخدام حذف تقرير - تمتد من BaseDeleteUseCase
class DeleteReport extends BaseDeleteUseCase {
  DeleteReport(super.repository);

  @override
  Future<Either<Failure, void>> call(
    String id,
    String organizationEmail,
  ) async =>
      repository.deleteReport(id, organizationEmail);
}
