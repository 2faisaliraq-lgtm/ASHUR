import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

// Data Layer
import 'data/repositories/users_repository_impl.dart';
// Domain Layer
import 'domain/repositories/users_repository.dart';
import 'domain/usecases/create_user_usecase.dart';
import 'domain/usecases/delete_user_usecase.dart';
import 'domain/usecases/get_roles_stream.dart';
import 'domain/usecases/get_roles_usecase.dart';
import 'domain/usecases/get_user_logs.dart';
import 'domain/usecases/get_users_paginated.dart';
import 'domain/usecases/get_users_stats_stream.dart';
import 'domain/usecases/get_users_stream.dart';
import 'domain/usecases/get_users_usecase.dart';
import 'domain/usecases/update_user_usecase.dart';
// Presentation Layer
import 'presentation/bloc/users_bloc.dart';

final sl = GetIt.instance;

/// تهيئة حقن التبعيات لقسم المستخدمين
Future<void> initUsersInjection() async {
  // Bloc
  sl.registerFactory(
    () => UsersBloc(
      getUsersUseCase: sl<GetUsersUseCase>(),
      getUsersPaginated: sl<GetUsersPaginated>(),
      getUsersStream: sl<GetUsersStream>(),
      getUsersStatsStream: sl<GetUsersStatsStream>(),
      getRolesStream: sl<GetRolesStream>(),
      createUserUseCase: sl<CreateUserUseCase>(),
      updateUserUseCase: sl<UpdateUserUseCase>(),
      deleteUserUseCase: sl<DeleteUserUseCase>(),
      getRolesUseCase: sl<GetRolesUseCase>(),
      getUserLogs: sl<GetUserLogs>(),
      repository: sl<UsersRepository>(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton(() => GetUsersUseCase(sl<UsersRepository>()));
  sl.registerLazySingleton(() => GetUsersPaginated(sl<UsersRepository>()));
  sl.registerLazySingleton(() => GetUsersStream(sl<UsersRepository>()));
  sl.registerLazySingleton(() => GetUsersStatsStream(sl<UsersRepository>()));
  sl.registerLazySingleton(() => GetRolesStream(sl<UsersRepository>()));
  sl.registerLazySingleton(() => CreateUserUseCase(sl<UsersRepository>()));
  sl.registerLazySingleton(() => UpdateUserUseCase(sl<UsersRepository>()));
  sl.registerLazySingleton(() => DeleteUserUseCase(sl<UsersRepository>()));
  sl.registerLazySingleton(() => GetRolesUseCase(sl<UsersRepository>()));
  sl.registerLazySingleton(() => GetUserLogs(sl<UsersRepository>()));

  // Repository
  sl.registerLazySingleton<UsersRepository>(
    () => UsersRepositoryImpl(
      firestore: sl<FirebaseFirestore>(),
      auth: sl<FirebaseAuth>(),
    ),
  );
}
