import 'package:dev_republic_interview_task/feature/data/model/order_place_model.dart';

class OrderSyncException implements Exception {
  final String message;
  final bool isRejected;
  final int? statusCode;
  final int? retryAfterSeconds;

  OrderSyncException(
    this.message, {
    this.isRejected = false,
    this.statusCode,
    this.retryAfterSeconds,
  });

  @override
  String toString() => message;
}

class OrderSubmitResult {
  final String clientOrderId;
  final String status; // 'accepted' | 'duplicate' | 'rejected'
  final String? serverOrderNumber;
  final int? serverTotalCents;
  final String? errorCode;
  final String? message;

  const OrderSubmitResult({
    required this.clientOrderId,
    required this.status,
    this.serverOrderNumber,
    this.serverTotalCents,
    this.errorCode,
    this.message,
  });

  factory OrderSubmitResult.fromJson(Map<String, dynamic> json) {
    return OrderSubmitResult(
      clientOrderId: json['clientOrderId'] as String? ?? '',
      status: json['status'] as String? ?? 'rejected',
      serverOrderNumber: json['serverOrderNumber'] as String?,
      serverTotalCents: json['serverTotalCents'] as int?,
      errorCode: json['errorCode'] as String?,
      message: json['message'] as String?,
    );
  }
}

class SubmitOrdersResponse {
  final List<OrderSubmitResult> results;

  const SubmitOrdersResponse({required this.results});

  factory SubmitOrdersResponse.fromJson(Map<String, dynamic> json) {
    return SubmitOrdersResponse(
      results: (json['results'] as List<dynamic>? ?? [])
          .map((e) => OrderSubmitResult.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

abstract class OrderRemoteDatasource {
  Future<SubmitOrdersResponse> submitOrders(OrderPlacedModel request);
}
