import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

import 'data/repositories/customer_repository_impl.dart';
import 'domain/repositories/customer_repository.dart';
import 'domain/usecases/add_customer.dart';
import 'domain/usecases/add_customer_with_opening_balance.dart';
import 'domain/usecases/delete_customer.dart';
import 'domain/usecases/get_customer_logs.dart';
import 'domain/usecases/get_customer_stats.dart';
import 'domain/usecases/get_customer_stats_stream.dart';
import 'domain/usecases/get_customers.dart';
import 'domain/usecases/get_customers_paginated.dart';
import 'domain/usecases/get_customers_stream.dart';
import 'domain/usecases/update_customer.dart';
import 'presentation/bloc/customer_bloc.dart';

final getIt = GetIt.instance;

Future<void> initCustomers() async {
  // Repository
  getIt.registerLazySingleton<CustomerRepository>(
    () => CustomerRepositoryImpl(firestore: getIt<FirebaseFirestore>()),
  );

  // Use Cases
  getIt.registerLazySingleton(() => GetCustomers(getIt<CustomerRepository>()));
  getIt.registerLazySingleton(
    () => GetCustomersPaginated(getIt<CustomerRepository>()),
  );
  getIt.registerLazySingleton(
    () => GetCustomersStream(getIt<CustomerRepository>()),
  ); // جديد
  getIt.registerLazySingleton(
    () => GetCustomerStatsStream(getIt<CustomerRepository>()),
  ); // جديد
  getIt.registerLazySingleton(() => AddCustomer(getIt<CustomerRepository>()));
  getIt.registerLazySingleton(
    () => AddCustomerWithOpeningBalance(getIt<CustomerRepository>()),
  );
  getIt.registerLazySingleton(() => UpdateCustomer(getIt<CustomerRepository>()));
  getIt.registerLazySingleton(() => DeleteCustomer(getIt<CustomerRepository>()));
  getIt.registerLazySingleton(() => GetCustomerStats(getIt<CustomerRepository>()));
  getIt.registerLazySingleton(() => GetCustomerLogs(getIt<CustomerRepository>()));

  // BLoC
  getIt.registerFactory(
    () => CustomerBloc(
      getCustomers: getIt<GetCustomers>(),
      getCustomersPaginated: getIt<GetCustomersPaginated>(),
      getCustomersStream: getIt<GetCustomersStream>(), // جديد
      getCustomerStatsStream: getIt<GetCustomerStatsStream>(), // جديد
      addCustomer: getIt<AddCustomer>(),
      addCustomerWithOpeningBalance: getIt<AddCustomerWithOpeningBalance>(),
      updateCustomer: getIt<UpdateCustomer>(),
      deleteCustomer: getIt<DeleteCustomer>(),
      getCustomerStats: getIt<GetCustomerStats>(),
      getCustomerLogs: getIt<GetCustomerLogs>(),
      repository: getIt<CustomerRepository>(),
    ),
  );
}
