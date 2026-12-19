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

Future<void> submitOrder(OrderPlacedModel orderPlacedModel) async {
  try {
    final response = await dio.post(
      '/submitOrders',
      data: orderPlacedModel.toJson(),
    );

    print(response.data);
  } on DioException catch (e) {
    print("Dio Error: ${e.message}");
    print("Response: ${e.response?.data}");
  } catch (e) {
    print("Error: $e");
  }
}

