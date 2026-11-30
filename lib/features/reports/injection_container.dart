import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

import 'data/repositories/report_repository_impl.dart';
import 'domain/repositories/report_repository.dart';
import 'domain/usecases/add_report.dart';
import 'domain/usecases/delete_report.dart';
import 'domain/usecases/get_report_logs.dart';
import 'domain/usecases/get_report_stats.dart';
import 'domain/usecases/get_reports.dart';
import 'domain/usecases/get_reports_stats_stream.dart';
import 'domain/usecases/get_reports_stream.dart';
import 'domain/usecases/update_report.dart';
import 'presentation/bloc/cashbox_bloc.dart';
import 'presentation/bloc/report_bloc.dart';

final getIt = GetIt.instance;

Future<void> initReports() async {
  // Repository
  getIt.registerLazySingleton<ReportRepository>(
    () => ReportRepositoryImpl(firestore: getIt<FirebaseFirestore>()),
  );

  // Use Cases
  getIt.registerLazySingleton(() => GetReports(getIt<ReportRepository>()));
  getIt.registerLazySingleton(() => GetReportsStream(getIt<ReportRepository>()));
  getIt.registerLazySingleton(
    () => GetReportsStatsStream(getIt<ReportRepository>()),
  );
  getIt.registerLazySingleton(() => AddReport(getIt<ReportRepository>()));
  getIt.registerLazySingleton(() => UpdateReport(getIt<ReportRepository>()));
  getIt.registerLazySingleton(() => DeleteReport(getIt<ReportRepository>()));
  getIt.registerLazySingleton(() => GetReportStats(getIt<ReportRepository>()));
  getIt.registerLazySingleton(() => GetReportLogs(getIt<ReportRepository>()));

  // BLoC
  getIt.registerFactory(
    () => ReportBloc(
      getReports: getIt<GetReports>(),
      getReportsStream: getIt<GetReportsStream>(),
      getReportsStatsStream: getIt<GetReportsStatsStream>(),
      addReport: getIt<AddReport>(),
      updateReport: getIt<UpdateReport>(),
      deleteReport: getIt<DeleteReport>(),
      getReportStats: getIt<GetReportStats>(),
      getReportLogs: getIt<GetReportLogs>(),
      repository: getIt<ReportRepository>(),
    ),
  );

  // Cashbox BLoC
  getIt.registerFactory(() => CashboxBloc(repository: getIt<ReportRepository>()));
}
