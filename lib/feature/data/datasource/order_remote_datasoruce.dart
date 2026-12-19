import 'package:dev_republic_interview_task/feature/data/model/order_place_model.dart';
import 'package:dio/dio.dart';

class OrderSyncException implements Exception {
  final String message;
  final bool isRejected;

  OrderSyncException(this.message, {this.isRejected = false});

  @override
  String toString() => message;
}

abstract class OrderRemoteDatasource {
  Future<void> syncOrders(OrderPlacedModel orderPlacedModel);
}

class OrderRemoteDatasourceImpl implements OrderRemoteDatasource {
  final Dio dio;

  OrderRemoteDatasourceImpl(this.dio);

  @override
  Future<void> syncOrders(OrderPlacedModel orderPlacedModel) async {
    try {
      final response = await dio.post(
        '/submitOrders',
        data: orderPlacedModel.toJson(),
      );

      final statusCode = response.statusCode;
      if (statusCode == null || statusCode < 200 || statusCode >= 300) {
        final isPermanent = _isPermanentRejection(statusCode);
        throw OrderSyncException(
          'Sync failed with status: $statusCode',
          isRejected: isPermanent,
        );
      }
    } on OrderSyncException {
      rethrow;
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final isPermanent = _isPermanentRejection(statusCode);
      throw OrderSyncException(
        e.response?.data?.toString() ??
            e.message ??
            'Network error during sync',
        isRejected: isPermanent,
      );
    } catch (e) {
      throw OrderSyncException(e.toString());
    }
  }

  bool _isPermanentRejection(int? statusCode) {
    if (statusCode == null) return false;
    // 408 (Request Timeout) and 429 (Too Many Requests) are temporary;
    // other 4xx responses are permanent server rejections.
    return statusCode >= 400 &&
        statusCode < 500 &&
        statusCode != 408 &&
        statusCode != 429;
  }
}
