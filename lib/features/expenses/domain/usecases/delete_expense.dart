import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_delete_usecase.dart';
import '../repositories/expense_repository.dart';

/// حالة استخدام حذف مصروف - تمتد من BaseDeleteUseCase
class DeleteExpense extends BaseDeleteUseCase {
  DeleteExpense(super.repository);

  @override
  Future<Either<Failure, void>> call(
    String id,
    String organizationEmail,
  ) async =>
      repository.deleteExpense(id, organizationEmail);
}
