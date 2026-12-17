import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_clean_starter/features/auth/data/datasource/auth_datasrc.dart';
import 'package:flutter_clean_starter/features/auth/data/repository/auth_repo.dart';
import 'package:flutter_clean_starter/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_clean_starter/features/auth/domain/usecases/ensure_signed_in.dart';
import 'package:flutter_clean_starter/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:flutter_clean_starter/features/queue/data/datasources/queue_remote_data.dart';
import 'package:flutter_clean_starter/features/queue/data/repositories/queue_repository_impl.dart';
import 'package:flutter_clean_starter/features/queue/domain/repositories/queue_repository.dart';
import 'package:flutter_clean_starter/features/queue/domain/usecases/call_next.dart';
import 'package:flutter_clean_starter/features/queue/domain/usecases/create_queue.dart';
import 'package:flutter_clean_starter/features/queue/domain/usecases/join_queue.dart';
import 'package:flutter_clean_starter/features/queue/domain/usecases/leave_queue.dart';
import 'package:flutter_clean_starter/features/queue/domain/usecases/queue_exsists.dart';
import 'package:flutter_clean_starter/features/queue/domain/usecases/set_queue_open.dart';
import 'package:flutter_clean_starter/features/queue/domain/usecases/watch_queue_entry.dart';
import 'package:flutter_clean_starter/features/queue/domain/usecases/watch_queue_room.dart';
import 'package:flutter_clean_starter/features/queue/presentation/bloc/queue_bloc.dart';
import 'package:flutter_clean_starter/features/queue/presentation/cubit/entry_cubit.dart';
import 'package:get_it/get_it.dart';

import '../network/dio_client.dart';

/// Global Service Locator instance shared across the application.
final GetIt sl = GetIt.instance;

/// Initializes all core services and feature dependency graphs.
///
/// Must be awaited in `main()` before `runApp(...)`.
Future<void> init({String baseUrl = ''}) async {
  // ===========================================================================
  // Features

   if (!sl.isRegistered<AuthCubit>()){
         sl.registerFactory<AuthCubit>(() =>  AuthCubit(ensuredIn: sl()));
   }
    if (!sl.isRegistered<ensureSignedIn>()){
         sl.registerLazySingleton<ensureSignedIn>(() =>  ensureSignedIn(sl()));
   }
    if (!sl.isRegistered<AuthRepository>()){
         sl.registerLazySingleton<AuthRepository>(() =>  AuthRepo(datasrc: sl()));
   }
    if (!sl.isRegistered<AuthDatasrc>()){
         sl.registerLazySingleton<AuthDatasrc>(() =>  AuthDatasrcImpl(firebase: sl()));
   }
   sl.registerLazySingleton(()=>CreateQueue(sl()));
   sl.registerLazySingleton(()=>JoinQueue(sl()));
   sl.registerLazySingleton(()=>SetQueueOpen(sl()));
   sl.registerLazySingleton(()=>CallNext(sl()));
   sl.registerLazySingleton(()=>LeaveQueue(sl()));
   sl.registerLazySingleton(()=>WatchQueueEntry(sl()));
   sl.registerLazySingleton(()=>WatchQueueRoom(sl()));
   sl.registerLazySingleton(()=>QueueExsists(sl()));

   sl.registerLazySingleton<QueueRepository>(
    () => QueueRepositoryImpl(remoteDatasrc: sl()),
  );
  sl.registerLazySingleton<QueueRemoteData>(
    () => QueueRemoteDataImpl(firestore: sl()),
  );

sl.registerFactory(() => QueueBloc(
  watchQueueRoom: sl(),
  watchQueueEntry: sl(),
  joinQueue: sl(),
  leaveQueue: sl(),
  callNext: sl(),
  setQueueOpen: sl(),
));
sl.registerFactory(() => EntryCubit(createQueue: sl(), queueExists: sl()));

  // ===========================================================================
  // Register each feature module below in isolated blocks to minimize merge
  // conflicts across teammates. Follow this strict lifecycle convention:
  //
  //   // Feature: <FeatureName>
  //   // BLoC / Cubit -> registerFactory (fresh instance per screen lifecycle)
  //   // sl.registerFactory(() => SampleBloc(getSampleUseCase: sl()));
  //   //
  //   // UseCases -> registerLazySingleton
  //   // sl.registerLazySingleton(() => GetSampleUseCase(sl()));
  //   //
  //   // Repository -> registerLazySingleton (bind abstract contract to impl)
  //   // sl.registerLazySingleton<SampleRepository>(
  //   //   () => SampleRepositoryImpl(remoteDataSource: sl()),
  //   // );
  //   //
  //   // DataSources -> registerLazySingleton
  //   // sl.registerLazySingleton<SampleRemoteDataSource>(
  //   //   () => SampleRemoteDataSourceImpl(dioClient: sl()),
  //   // );

  // ===========================================================================
  // Core
  // ===========================================================================
  if (!sl.isRegistered<DioClient>()) {
    sl.registerLazySingleton<DioClient>(() => DioClient(baseUrl: baseUrl));
  }

  // ===========================================================================
  // External
  // ===========================================================================
  // Register external SDKs or storage engines here (e.g., SharedPreferences,
  // Hive boxes, Firebase instances).
    if (!sl.isRegistered<FirebaseAuth>()) {
    sl.registerLazySingleton<FirebaseAuth>(
      () => FirebaseAuth.instance,
    );
  }
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
}
