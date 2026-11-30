import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';

/// فئة أساسية مشتركة لحالات استخدام "جلب Stream" (Get Stream).
/// تزيل التكرار بين حالات الاستخدام التي تعيد تدفق بيانات (Stream)
/// لبريد المنظمة المحدد.
///
/// مثال على الاستخدام:
/// ```dart
/// class GetCustomersStream extends BaseGetStreamUseCase<CustomerEntity> {
///   GetCustomersStream(CustomerRepository repository) : super(repository);
///
///   @override
///   Stream<Either<Failure, List<CustomerEntity>>> call(
///     String organizationEmail,
///   ) async* =>
///       repository.getCustomersStream(organizationEmail);
/// }
/// ```
abstract class BaseGetStreamUseCase<T> {
  /// المستودع المنفذ لمنطق جلب البيانات
  final dynamic repository;

  /// إنشاء مثيل جديد مع إسناد المستودع
  BaseGetStreamUseCase(this.repository);

  /// تنفيذ عملية جلب التدفق (Stream) لبريد المنظمة المحدد
  Stream<Either<Failure, List<T>>> call(String organizationEmail);
}
