import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';

/// فئة أساسية مشتركة لحالات استخدام "حذف" (Delete).
/// تزيل التكرار بين حالات الاستخدام التي تستقبل معرف وبريد منظمة
/// وتحذف السجل المقابل.
///
/// مثال على الاستخدام:
/// ```dart
/// class DeleteCustomer extends BaseDeleteUseCase {
///   DeleteCustomer(CustomerRepository repository) : super(repository);
///
///   @override
///   Future<Either<Failure, void>> call(
///     String id,
///     String organizationEmail,
///   ) async =>
///       repository.deleteCustomer(id, organizationEmail);
/// }
/// ```
abstract class BaseDeleteUseCase {
  final dynamic repository;

  BaseDeleteUseCase(this.repository);

  Future<Either<Failure, void>> call(String id, String organizationEmail);
}
