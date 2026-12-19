import 'package:dev_republic_interview_task/core/database/app_database.dart';
import 'package:dev_republic_interview_task/core/network/mock_order_server.dart';
import 'package:dev_republic_interview_task/feature/data/datasource/order_local_datasource.dart';
import 'package:dev_republic_interview_task/feature/data/datasource/order_remote_datasoruce.dart';
import 'package:dev_republic_interview_task/feature/data/datasource/product_datasource.dart';
import 'package:dev_republic_interview_task/feature/data/repository/order_repository.dart';
import 'package:get_it/get_it.dart';

import '../../feature/data/repository/product_repository.dart';
import '../../feature/presentation/bloc/order_bloc.dart';
import '../../feature/presentation/product_bloc/product_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  sl.registerLazySingleton<AppDatabase>(() => AppDatabase.instance);
  sl.registerLazySingleton<MockOrderServer>(() => MockOrderServer());

  // Datasources
  sl.registerLazySingleton<ProductDatasource>(
    () => ProductDataSourceImpl(),
  );
  sl.registerLazySingleton<OrderLocalDatasource>(
    () => OrderLocalDatasourceImpl(sl<AppDatabase>()),
  );
  sl.registerLazySingleton<OrderRemoteDatasource>(
    () => sl<MockOrderServer>(),
  );

  // Repositories
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(
      sl<ProductDatasource>(),
    ),
  );
  sl.registerLazySingleton<OrderRepository>(
    () => OrderRepositoryImpl(
      sl<OrderLocalDatasource>(),
      sl<OrderRemoteDatasource>(),
    ),
  );

  // Blocs
  sl.registerFactory<ProductBloc>(
    () => ProductBloc(
      sl<ProductRepository>(),
    ),
  );
  sl.registerFactory<OrderBloc>(
    () => OrderBloc(
      sl<OrderRepository>(),
    ),
  );
}
