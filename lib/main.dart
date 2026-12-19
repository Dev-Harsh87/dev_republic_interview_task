import 'package:dev_republic_interview_task/feature/presentation/bloc/order_bloc.dart';
import 'package:dev_republic_interview_task/feature/presentation/cart_bloc/cart_bloc.dart';
import 'package:dev_republic_interview_task/feature/presentation/pages/product_screen.dart';
import 'package:dev_republic_interview_task/feature/presentation/product_bloc/product_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/di.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initDependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => sl<ProductBloc>()..add(const FetchProducts()),
        ),
        BlocProvider(create: (context) => CartBloc()),
        BlocProvider(create: (context) => sl<OrderBloc>()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false
        ,
        title: 'Dev Republic Task Project',
        home: ProductScreen(),
      ),
    );
  }
}
