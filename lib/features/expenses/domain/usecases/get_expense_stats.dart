import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_get_stats_usecase.dart';
import '../entities/expense_stats_entity.dart';
import '../repositories/expense_repository.dart';

/// حالة استخدام جلب إحصائيات المصروفات - تمتد من BaseGetStatsUseCase
class GetExpenseStats extends BaseGetStatsUseCase<ExpenseStatsEntity> {
  GetExpenseStats(super.repository);

  @override
  Future<Either<Failure, ExpenseStatsEntity>> call(
    String organizationEmail,
  ) async =>
      repository.getExpenseStats(organizationEmail);
}
