import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_usecase_with_params.dart';
import '../entities/category_entity.dart';
import '../repositories/product_repository.dart';

/// حالة استخدام إنشاء فئة جديدة - تمتد من BaseUseCaseWithParams
class CreateCategory extends BaseUseCaseWithParams<CategoryEntity, CreateCategoryParams> {
  CreateCategory(super.repository);

  @override
  Future<Either<Failure, CategoryEntity>> call(
    CreateCategoryParams params,
  ) async =>
      repository.createCategory(params.category);
}

/// معاملات إنشاء الفئة
class CreateCategoryParams extends Equatable {
  const CreateCategoryParams({required this.category});
  final CategoryEntity category;

  @override
  List<Object?> get props => [category];
}
