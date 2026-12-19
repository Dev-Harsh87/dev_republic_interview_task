import 'package:dev_republic_interview_task/feature/presentation/pages/order_screen.dart';
import 'package:dev_republic_interview_task/feature/presentation/pages/product_screen.dart';
import 'package:dev_republic_interview_task/feature/presentation/product_bloc/product_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/di.dart';

void main()async {
  WidgetsFlutterBinding.ensureInitialized();

  await initDependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      home: BlocProvider(
        create: (context) => sl<ProductBloc>()..add(const FetchProducts()),
        child: ProductScreen(),
      ),
    );
  }
}
