import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';

/// فئة أساسية مشتركة لحالات استخدام "إنشاء" (Create).
/// تزيل التكرار بين حالات الاستخدام التي تستقبل كياناً وتعيد نتيجة الإنشاء.
///
/// مثال على الاستخدام (يُعيد الكيان المنشأ):
/// ```dart
/// class AddCustomer extends BaseCreateUseCase<CustomerEntity, CustomerEntity> {
///   AddCustomer(CustomerRepository repository) : super(repository);
///
///   @override
///   Future<Either<Failure, CustomerEntity>> call(
///     CustomerEntity customer,
///   ) async =>
///       repository.addCustomer(customer);
/// }
/// ```
///
/// مثال على الاستخدام (يُعيد void):
/// ```dart
/// class AddExpense extends BaseCreateUseCase<ExpenseEntity, void> {
///   AddExpense(ExpenseRepository repository) : super(repository);
///
///   @override
///   Future<Either<Failure, void>> call(
///     ExpenseEntity expense,
///   ) async =>
///       repository.addExpense(expense);
/// }
/// ```
abstract class BaseCreateUseCase<T, R> {
  final dynamic repository;

  BaseCreateUseCase(this.repository);

  Future<Either<Failure, R>> call(T item);
}
