import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_usecase_with_params.dart';
import '../repositories/product_repository.dart';

/// حالة استخدام حذف منتج - تمتد من BaseUseCaseWithParams
class DeleteProduct extends BaseUseCaseWithParams<void, DeleteProductParams> {
  DeleteProduct(super.repository);

  @override
  Future<Either<Failure, void>> call(DeleteProductParams params) async =>
      repository.deleteProduct(
        id: params.productId,
        organizationEmail: params.organizationEmail,
      );
}

/// معاملات حالة استخدام حذف منتج
class DeleteProductParams extends Equatable {

  const DeleteProductParams({
    required this.productId,
    required this.organizationEmail,
  });
  final String productId;
  final String organizationEmail;

  @override
  List<Object?> get props => [productId, organizationEmail];
}
