import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_usecase_with_params.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/role_entity.dart';
import '../repositories/users_repository.dart';

/// حالة استخدام الحصول على قائمة الأدوار - تمتد من BaseUseCaseWithParams
class GetRolesUseCase extends BaseUseCaseWithParams<List<RoleEntity>, NoParams> {
  GetRolesUseCase(super.repository);

  @override
  Future<Either<Failure, List<RoleEntity>>> call(NoParams params) async =>
      repository.getRoles();
}
