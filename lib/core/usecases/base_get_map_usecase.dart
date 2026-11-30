import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';

/// فئة أساسية مشتركة لحالات استخدام "جلب خريطة" (Get Map).
/// تزيل التكرار بين حالات الاستخدام التي تستقبل بريد المنظمة
/// وتعيد خريطة من الإحصائيات.
///
/// مثال على الاستخدام:
/// ```dart
/// class GetSubscriptionStats extends BaseGetMapUseCase {
///   GetSubscriptionStats(SubscriptionRepository repository) : super(repository);
///
///   @override
///   Future<Either<Failure, Map<String, dynamic>>> call(
///     String organizationEmail,
///   ) async =>
///       repository.getSubscriptionStats(organizationEmail);
/// }
/// ```
abstract class BaseGetMapUseCase {
  final dynamic repository;

  BaseGetMapUseCase(this.repository);

  Future<Either<Failure, Map<String, dynamic>>> call(String organizationEmail);
}
