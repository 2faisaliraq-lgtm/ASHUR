import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

import 'data/repositories/expense_repository_impl.dart';
import 'domain/repositories/expense_repository.dart';
import 'domain/usecases/add_expense.dart';
import 'domain/usecases/delete_expense.dart';
import 'domain/usecases/get_expense_logs.dart';
import 'domain/usecases/get_expense_logs_stream.dart';
import 'domain/usecases/get_expense_stats.dart';
import 'domain/usecases/get_expense_stats_stream.dart';
import 'domain/usecases/get_expenses.dart';
import 'domain/usecases/get_expenses_paginated.dart';
import 'domain/usecases/get_expenses_stream.dart';
import 'domain/usecases/update_expense.dart';
import 'presentation/bloc/expense_bloc.dart';

final getIt = GetIt.instance;

Future<void> initExpenses() async {
  // Repository
  if (!getIt.isRegistered<ExpenseRepository>()) {
    getIt.registerLazySingleton<ExpenseRepository>(
      () => ExpenseRepositoryImpl(firestore: getIt<FirebaseFirestore>()),
    );
  }

  // Use Cases
  if (!getIt.isRegistered<GetExpenses>()) {
    getIt.registerLazySingleton(() => GetExpenses(getIt<ExpenseRepository>()));
  }
  if (!getIt.isRegistered<GetExpensesPaginated>()) {
    getIt.registerLazySingleton(
      () => GetExpensesPaginated(getIt<ExpenseRepository>()),
    );
  }
  if (!getIt.isRegistered<GetExpensesStream>()) {
    getIt.registerLazySingleton(() => GetExpensesStream(getIt<ExpenseRepository>()));
  }
  if (!getIt.isRegistered<GetExpenseStatsStream>()) {
    getIt.registerLazySingleton(
      () => GetExpenseStatsStream(getIt<ExpenseRepository>()),
    );
  }
  if (!getIt.isRegistered<AddExpense>()) {
    getIt.registerLazySingleton(() => AddExpense(getIt<ExpenseRepository>()));
  }
  if (!getIt.isRegistered<UpdateExpense>()) {
    getIt.registerLazySingleton(() => UpdateExpense(getIt<ExpenseRepository>()));
  }
  if (!getIt.isRegistered<DeleteExpense>()) {
    getIt.registerLazySingleton(() => DeleteExpense(getIt<ExpenseRepository>()));
  }
  if (!getIt.isRegistered<GetExpenseStats>()) {
    getIt.registerLazySingleton(() => GetExpenseStats(getIt<ExpenseRepository>()));
  }
  if (!getIt.isRegistered<GetExpenseLogs>()) {
    getIt.registerLazySingleton(() => GetExpenseLogs(getIt<ExpenseRepository>()));
  }
  if (!getIt.isRegistered<GetExpenseLogsStream>()) {
    getIt.registerLazySingleton(
      () => GetExpenseLogsStream(getIt<ExpenseRepository>()),
    );
  }

  // BLoC
  if (!getIt.isRegistered<ExpenseBloc>()) {
    getIt.registerFactory(
      () => ExpenseBloc(
        getExpenses: getIt<GetExpenses>(),
        getExpensesPaginated: getIt<GetExpensesPaginated>(),
        getExpensesStream: getIt<GetExpensesStream>(),
        getExpenseStatsStream: getIt<GetExpenseStatsStream>(),
        addExpense: getIt<AddExpense>(),
        updateExpense: getIt<UpdateExpense>(),
        deleteExpense: getIt<DeleteExpense>(),
        getExpenseStats: getIt<GetExpenseStats>(),
        getExpenseLogs: getIt<GetExpenseLogs>(),
        getExpenseLogsStream: getIt<GetExpenseLogsStream>(),
        repository: getIt<ExpenseRepository>(),
      ),
    );
  }
}
