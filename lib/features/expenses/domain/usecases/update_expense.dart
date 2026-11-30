import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_update_usecase.dart';
import '../entities/expense_entity.dart';
import '../repositories/expense_repository.dart';

/// حالة استخدام تحديث مصروف - تمتد من BaseUpdateUseCase
class UpdateExpense extends BaseUpdateUseCase<ExpenseEntity> {
  UpdateExpense(super.repository);

  @override
  Future<Either<Failure, void>> call(
    ExpenseEntity expense,
  ) async =>
      repository.updateExpense(expense);
}
