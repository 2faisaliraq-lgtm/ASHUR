import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../core/error/failures.dart';

/// فئة أساسية مشتركة لحالات الاستخدام التي تأخذ كائن معاملات (Params).
/// تزيل التكرار بين حالات الاستخدام التي تستخدم معلمتين عامتين (T, P).
///
/// مثال على الاستخدام:
/// ```dart
/// class GetCategories extends BaseUseCaseWithParams<List<CategoryEntity>, GetCategoriesParams> {
///   GetCategories(CategoryRepository repository) : super(repository);
///
///   @override
///   Future<Either<Failure, List<CategoryEntity>>> call(
///     GetCategoriesParams params,
///   ) async =>
///       repository.getCategories(
///         organizationEmail: params.organizationEmail,
///         parentId: params.parentId,
///         isActive: params.isActive,
///       );
/// }
/// ```
abstract class BaseUseCaseWithParams<T, P extends Equatable> {
  final dynamic repository;

  BaseUseCaseWithParams(this.repository);

  Future<Either<Failure, T>> call(P params);
}
