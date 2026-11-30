import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_get_all_usecase.dart';
import '../entities/expense_entity.dart';
import '../repositories/expense_repository.dart';

/// حالة استخدام جلب المصروفات - تمتد من BaseGetAllUseCase
class GetExpenses extends BaseGetAllUseCase<ExpenseEntity> {
  GetExpenses(super.repository);

  @override
  Future<Either<Failure, List<ExpenseEntity>>> call(
    String organizationEmail,
  ) async =>
      repository.getExpenses(organizationEmail);
}
