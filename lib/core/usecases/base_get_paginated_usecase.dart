import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';

/// فئة أساسية مشتركة لحالات استخدام "جلب بالت pagination" (Get Paginated).
/// تزيل التكرار بين حالات الاستخدام التي تستدعي دالة المستودع
/// ببريد المنظمة وخيارات التصفح (forceRefresh).
///
/// مثال على الاستخدام:
/// ```dart
/// class GetCustomersPaginated extends BaseGetPaginatedUseCase<CustomerEntity> {
///   GetCustomersPaginated(CustomerRepository repository) : super(repository);
///
///   @override
///   Future<Either<Failure, List<CustomerEntity>>> call(
///     String organizationEmail, {
///     bool forceRefresh = false,
///   }) async =>
///       repository.getCustomersPaginated(
///         organizationEmail,
///         forceRefresh: forceRefresh,
///       );
/// }
/// ```
abstract class BaseGetPaginatedUseCase<T> {
  /// المستودع المنفذ لمنطق جلب البيانات
  final dynamic repository;

  /// إنشاء مثيل جديد مع إسناد المستودع
  BaseGetPaginatedUseCase(this.repository);

  /// تنفيذ عملية جلب بالت pagination لبريد المنظمة المحدد
  Future<Either<Failure, List<T>>> call(
    String organizationEmail, {
    bool forceRefresh = false,
  });
}
