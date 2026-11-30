import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

import 'data/repositories/setting_repository_impl.dart';
import 'domain/repositories/setting_repository.dart';
import 'domain/usecases/create_setting.dart';
import 'domain/usecases/delete_setting.dart';
import 'domain/usecases/get_setting_by_key.dart';
import 'domain/usecases/get_settings.dart';
import 'domain/usecases/get_settings_by_category.dart';
import 'domain/usecases/get_settings_stats_stream.dart';
import 'domain/usecases/get_settings_stream.dart';
import 'domain/usecases/update_setting.dart';
import 'presentation/bloc/setting_bloc.dart';

final sl = GetIt.instance;

Future<void> initSettingFeature() async {
  // BLoC
  sl.registerFactory(
    () => SettingBloc(
      getSettings: sl<GetSettings>(),
      createSetting: sl<CreateSetting>(),
      updateSetting: sl<UpdateSetting>(),
      deleteSetting: sl<DeleteSetting>(),
      getSettingByKey: sl<GetSettingByKey>(),
      getSettingsByCategory: sl<GetSettingsByCategory>(),
      getSettingsStream: sl<GetSettingsStream>(),
      getSettingsStatsStream: sl<GetSettingsStatsStream>(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton(() => GetSettings(sl<SettingRepository>()));
  sl.registerLazySingleton(() => CreateSetting(sl<SettingRepository>()));
  sl.registerLazySingleton(() => UpdateSetting(sl<SettingRepository>()));
  sl.registerLazySingleton(() => DeleteSetting(sl<SettingRepository>()));
  sl.registerLazySingleton(() => GetSettingByKey(sl<SettingRepository>()));
  sl.registerLazySingleton(() => GetSettingsByCategory(sl<SettingRepository>()));
  sl.registerLazySingleton(() => GetSettingsStream(sl<SettingRepository>()));
  sl.registerLazySingleton(() => GetSettingsStatsStream(sl<SettingRepository>()));

  // Repository
  sl.registerLazySingleton<SettingRepository>(
    () => SettingRepositoryImpl(firestore: sl<FirebaseFirestore>()),
  );
}
