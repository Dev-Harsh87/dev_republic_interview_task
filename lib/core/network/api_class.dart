import 'package:dev_republic_interview_task/feature/data/model/order_place_model.dart';
import 'package:dio/dio.dart';

final dio = Dio(
  BaseOptions(
    baseUrl: 'https://your-api-url.com',
    headers: {
      'Content-Type': 'application/json',
    },
  ),
);



