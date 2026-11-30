import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_usecase_with_params.dart';
import '../entities/user_log_entity.dart';
import '../repositories/users_repository.dart';

/// Use case للحصول على سجل نشاطات المستخدمين - تمتد من BaseUseCaseWithParams
class GetUserLogs extends BaseUseCaseWithParams<List<UserLogEntity>, GetUserLogsParams> {
  GetUserLogs(super.repository);

  @override
  Future<Either<Failure, List<UserLogEntity>>> call(
    GetUserLogsParams params,
  ) async =>
      repository.getUserLogs(
        userId: params.userId,
        searchQuery: params.searchQuery,
        actionFilter: params.actionFilter,
        dateFilter: params.dateFilter,
        startDate: params.startDate,
        endDate: params.endDate,
        limit: params.limit,
      );
}

/// معاملات الحصول على سجل نشاطات المستخدمين
class GetUserLogsParams extends Equatable {
  const GetUserLogsParams({
    this.userId,
    this.searchQuery,
    this.actionFilter,
    this.dateFilter,
    this.startDate,
    this.endDate,
    this.limit,
  });

  final String? userId;
  final String? searchQuery;
  final String? actionFilter;
  final String? dateFilter;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? limit;

  @override
  List<Object?> get props => [
        userId,
        searchQuery,
        actionFilter,
        dateFilter,
        startDate,
        endDate,
        limit,
      ];
}
