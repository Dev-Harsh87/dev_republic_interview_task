import 'package:dev_republic_interview_task/feature/data/datasource/product_datasource.dart';
import 'package:get_it/get_it.dart';

import '../../feature/data/repository/product_repository.dart';
import '../../feature/presentation/bloc/order_bloc.dart';
import '../../feature/presentation/product_bloc/product_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  sl.registerLazySingleton<ProductDatasource>(
    () => ProductDataSourceImpl(),
  );

  // Repository
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(
      sl<ProductDatasource>(),
    ),
  );

  // Bloc
  sl.registerFactory<ProductBloc>(
    () => ProductBloc(
      sl<ProductRepository>(),
    ),
  );

  sl.registerFactory<OrderBloc>(
    () => OrderBloc(),
  );
}