import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_get_stats_usecase.dart';
import '../entities/report_stats_entity.dart';
import '../repositories/report_repository.dart';

/// حالة استخدام جلب إحصائيات التقارير - تمتد من BaseGetStatsUseCase
class GetReportStats extends BaseGetStatsUseCase<ReportStatsEntity> {
  GetReportStats(super.repository);

  @override
  Future<Either<Failure, ReportStatsEntity>> call(
    String organizationEmail,
  ) async =>
      repository.getReportStats(organizationEmail);
}
