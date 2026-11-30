import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_create_usecase.dart';
import '../entities/expense_entity.dart';
import '../repositories/expense_repository.dart';

/// حالة استخدام إنشاء مصروف - تمتد من BaseCreateUseCase
class AddExpense extends BaseCreateUseCase<ExpenseEntity, void> {
  AddExpense(super.repository);

  @override
  Future<Either<Failure, void>> call(
    ExpenseEntity expense,
  ) async =>
      repository.addExpense(expense);
}
