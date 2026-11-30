import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/base_usecase_with_params.dart';
import '../entities/inventory_log_entity.dart';
import '../repositories/product_repository.dart';

/// Use case للحصول على سجل نشاطات المخزون - تمتد من BaseUseCaseWithParams
class GetInventoryLogs extends BaseUseCaseWithParams<List<InventoryLogEntity>, GetInventoryLogsParams> {
  GetInventoryLogs(super.repository);

  @override
  Future<Either<Failure, List<InventoryLogEntity>>> call(
    GetInventoryLogsParams params,
  ) async =>
      repository.getInventoryLogs(
        userId: params.userId,
        searchQuery: params.searchQuery,
        actionFilter: params.actionFilter,
        dateFilter: params.dateFilter,
        startDate: params.startDate,
        endDate: params.endDate,
        limit: params.limit,
      );
}

/// معاملات الحصول على سجل نشاطات المخزون
class GetInventoryLogsParams extends Equatable {
  const GetInventoryLogsParams({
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
