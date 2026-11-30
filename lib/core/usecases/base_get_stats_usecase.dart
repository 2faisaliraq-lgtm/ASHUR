import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';

/// فئة أساسية مشتركة لحالات استخدام "جلب الإحصائيات" (Get Stats).
/// تزيل التكرار بين حالات الاستخدام التي تستقبل بريد المنظمة
/// وتعيد كيان الإحصائيات المقابل.
///
/// مثال على الاستخدام:
/// ```dart
/// class GetCustomerStats extends BaseGetStatsUseCase<CustomerStatsEntity> {
///   GetCustomerStats(CustomerRepository repository) : super(repository);
///
///   @override
///   Future<Either<Failure, CustomerStatsEntity>> call(
///     String organizationEmail,
///   ) async =>
///       repository.getCustomerStats(organizationEmail);
/// }
/// ```
abstract class BaseGetStatsUseCase<T> {
  final dynamic repository;

  BaseGetStatsUseCase(this.repository);

  Future<Either<Failure, T>> call(String organizationEmail);
}
