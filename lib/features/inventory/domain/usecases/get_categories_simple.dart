import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_usecase_with_params.dart';
import '../entities/category_entity.dart';
import '../repositories/product_repository.dart';

/// حالة استخدام مبسطة للحصول على الفئات - تمتد من BaseUseCaseWithParams
class GetCategoriesSimple extends BaseUseCaseWithParams<List<CategoryEntity>, GetCategoriesSimpleParams> {
  GetCategoriesSimple(super.repository);

  @override
  Future<Either<Failure, List<CategoryEntity>>> call(
    GetCategoriesSimpleParams params,
  ) async =>
      repository.getCategories(
        organizationEmail: params.organizationEmail,
        isActive: params.isActive,
      );
}

/// معاملات حالة استخدام الحصول على الفئات المبسطة
class GetCategoriesSimpleParams extends Equatable {

  const GetCategoriesSimpleParams({
    required this.organizationEmail,
    this.isActive,
  });
  final String organizationEmail;
  final bool? isActive;

  @override
  List<Object?> get props => [organizationEmail, isActive];
}
