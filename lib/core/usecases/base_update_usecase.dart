import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';

/// فئة أساسية مشتركة لحالات استخدام "تحديث" (Update).
/// تزيل التكرار بين حالات الاستخدام التي تستقبل كياناً وتحدثه.
///
/// مثال على الاستخدام:
/// ```dart
/// class UpdateCustomer extends BaseUpdateUseCase<CustomerEntity> {
///   UpdateCustomer(CustomerRepository repository) : super(repository);
///
///   @override
///   Future<Either<Failure, void>> call(
///     CustomerEntity customer,
///   ) async =>
///       repository.updateCustomer(customer);
/// }
/// ```
abstract class BaseUpdateUseCase<T> {
  final dynamic repository;

  BaseUpdateUseCase(this.repository);

  Future<Either<Failure, void>> call(T item);
}
