import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';

/// فئة أساسية مشتركة لحالات استخدام "جلب الكل" (Get All).
/// تزيل التكرار بين حالات الاستخدام البسيطة التي تستدعي
/// دالة المستودع مباشرة ببريد المنظمة فقط.
///
/// مثال على الاستخدام:
/// ```dart
/// class GetCustomers extends BaseGetAllUseCase<CustomerEntity> {
///   GetCustomers(CustomerRepository repository) : super(repository);
///
///   @override
///   Future<Either<Failure, List<CustomerEntity>>> call(
///     String organizationEmail,
///   ) async =>
///       repository.getCustomers(organizationEmail);
/// }
/// ```
abstract class BaseGetAllUseCase<T> {
  /// المستودع المنفذ لمنطق جلب البيانات
  final dynamic repository;

  /// إنشاء مثيل جديد مع إسناد المستودع
  BaseGetAllUseCase(this.repository);

  /// تنفيذ عملية جلب الكل لبريد المنظمة المحدد
  Future<Either<Failure, List<T>>> call(String organizationEmail);
}
