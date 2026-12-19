import 'dart:math';

import 'package:dev_republic_interview_task/feature/data/datasource/order_remote_datasoruce.dart';
import 'package:dev_republic_interview_task/feature/data/model/order_place_model.dart';

enum MockResponseScenario {
  normal('Normal'),
  error500('500 Server Error'),
  error503('503 Service Unavailable'),
  rateLimited429('429 Rate Limited'),
  timeoutAfterProcessing('Timeout After Processing'),
  timeoutBeforeProcessing('Timeout Before Processing'),
  randomFailure('Random Failure');

  final String label;
  const MockResponseScenario(this.label);
}

class MockServerConfig {
  MockResponseScenario scenario;
  double randomFailureRate;
  int minLatencyMs;
  int maxLatencyMs;
  int serverDateOffsetDays;
  bool simulateOffline;
  int clientTimeoutMs;

  MockServerConfig({
    this.scenario = MockResponseScenario.normal,
    this.randomFailureRate = 0.3,
    this.minLatencyMs = 200,
    this.maxLatencyMs = 600,
    this.serverDateOffsetDays = 0,
    this.simulateOffline = false,
    this.clientTimeoutMs = 2000,
  });
}

class MockStoredOrder {
  final String serverOrderNumber;
  final Orders order;
  final DateTime storedAt;

  const MockStoredOrder({
    required this.serverOrderNumber,
    required this.order,
    required this.storedAt,
  });
}

class MockOrderServer implements OrderRemoteDatasource {
  final MockServerConfig config = MockServerConfig();
  final Map<String, MockStoredOrder> _store = {};
  final Random _random = Random();
  int _sequence = 0;

  List<MockStoredOrder> get storedOrders =>
      _store.values.toList().reversed.toList();

  void clearStoredOrders() {
    _store.clear();
    _sequence = 0;
  }

  DateTime get serverCurrentDate {
    final now = DateTime.now().add(Duration(days: config.serverDateOffsetDays));
    return DateTime.utc(now.year, now.month, now.day);
  }

  @override
  Future<SubmitOrdersResponse> submitOrders(OrderPlacedModel request) async {
    if (config.simulateOffline) {
      throw OrderSyncException('Simulated offline: request never reached server');
    }

    final effectiveScenario = _resolveScenario();

    if (effectiveScenario == MockResponseScenario.timeoutBeforeProcessing) {
      await Future.delayed(Duration(milliseconds: config.clientTimeoutMs));
      throw OrderSyncException('Request timed out before server processing');
    }

    final minMs = config.minLatencyMs;
    final maxMs = max(minMs, config.maxLatencyMs);
    final delayMs = minMs + (maxMs > minMs ? _random.nextInt(maxMs - minMs + 1) : 0);
    await Future.delayed(Duration(milliseconds: delayMs));

    switch (effectiveScenario) {
      case MockResponseScenario.error500:
        throw OrderSyncException('500 Internal Server Error', statusCode: 500);
      case MockResponseScenario.error503:
        throw OrderSyncException('503 Service Unavailable', statusCode: 503);
      case MockResponseScenario.rateLimited429:
        throw OrderSyncException(
          '429 RATE_LIMITED: Retry after 5 seconds',
          statusCode: 429,
          retryAfterSeconds: 5,
        );
      case MockResponseScenario.normal:
      case MockResponseScenario.timeoutAfterProcessing:
      case MockResponseScenario.timeoutBeforeProcessing:
      case MockResponseScenario.randomFailure:
        break;
    }

    if (request.orders.length > 5) {
      throw OrderSyncException(
        '400 BATCH_TOO_LARGE: At most 5 orders per request',
        statusCode: 400,
        isRejected: true,
      );
    }

    final results = <OrderSubmitResult>[];
    for (final order in request.orders) {
      final existing = _store[order.clientOrderId];
      if (existing != null) {
        results.add(
          OrderSubmitResult(
            clientOrderId: order.clientOrderId,
            status: 'duplicate',
            serverOrderNumber: existing.serverOrderNumber,
            serverTotalCents: existing.order.totalCents,
          ),
        );
        continue;
      }

      final validationError = _validateOrder(order);
      if (validationError != null) {
        results.add(validationError);
        continue;
      }

      _sequence += 1;
      final serverOrderNumber = 'SO-${_sequence.toString().padLeft(6, '0')}';
      _store[order.clientOrderId] = MockStoredOrder(
        serverOrderNumber: serverOrderNumber,
        order: order,
        storedAt: DateTime.now(),
      );

      results.add(
        OrderSubmitResult(
          clientOrderId: order.clientOrderId,
          status: 'accepted',
          serverOrderNumber: serverOrderNumber,
          serverTotalCents: order.totalCents,
        ),
      );
    }

    if (effectiveScenario == MockResponseScenario.timeoutAfterProcessing) {
      await Future.delayed(Duration(milliseconds: config.clientTimeoutMs));
      throw OrderSyncException(
        'Request timed out after server processed the orders',
      );
    }

    return SubmitOrdersResponse(results: results);
  }

  MockResponseScenario _resolveScenario() {
    if (config.scenario != MockResponseScenario.randomFailure) {
      return config.scenario;
    }
    if (_random.nextDouble() >= config.randomFailureRate) {
      return MockResponseScenario.normal;
    }
    const failureScenarios = [
      MockResponseScenario.error500,
      MockResponseScenario.error503,
      MockResponseScenario.rateLimited429,
      MockResponseScenario.timeoutBeforeProcessing,
      MockResponseScenario.timeoutAfterProcessing,
    ];
    return failureScenarios[_random.nextInt(failureScenarios.length)];
  }

  OrderSubmitResult? _validateOrder(Orders order) {
    if (order.items.isEmpty || order.items.length > 20) {
      return OrderSubmitResult(
        clientOrderId: order.clientOrderId,
        status: 'rejected',
        errorCode: 'INVALID_ITEMS',
        message: 'Order must have between 1 and 20 items',
      );
    }

    for (final item in order.items) {
      if (item.quantity < 1 || item.quantity > 999 || item.unitPriceCents <= 0) {
        return OrderSubmitResult(
          clientOrderId: order.clientOrderId,
          status: 'rejected',
          errorCode: 'INVALID_ITEMS',
          message: 'Item quantity must be 1–999 and price > 0',
        );
      }
    }

    final itemsSum = order.items.fold<int>(
      0,
      (sum, item) => sum + (item.quantity * item.unitPriceCents),
    );
    final validDiscount = order.discountPercent >= 0 && order.discountPercent <= 20;
    final expectedDiscount =
        calculateDiscountCents(itemsSum, order.discountPercent);
    final expectedTotal = itemsSum - expectedDiscount;

    if (!validDiscount ||
        order.subtotalCents != itemsSum ||
        order.totalCents != expectedTotal) {
      return OrderSubmitResult(
        clientOrderId: order.clientOrderId,
        status: 'rejected',
        errorCode: 'TOTAL_MISMATCH',
        message:
            'Expected subtotal=$itemsSum, discount=$expectedDiscount, total=$expectedTotal',
      );
    }

    final parsedDate = _parseCalendarDate(order.orderDate);
    if (parsedDate == null) {
      return OrderSubmitResult(
        clientOrderId: order.clientOrderId,
        status: 'rejected',
        errorCode: 'INVALID_DATE',
        message: 'orderDate must be YYYY-MM-DD',
      );
    }

    final serverToday = serverCurrentDate;
    final diffDays = serverToday.difference(parsedDate).inDays;
    if (parsedDate.isAfter(serverToday) || diffDays > 30) {
      return OrderSubmitResult(
        clientOrderId: order.clientOrderId,
        status: 'rejected',
        errorCode: 'INVALID_DATE',
        message: 'Order date must be within the last 30 days',
      );
    }

    return null;
  }

  DateTime? _parseCalendarDate(String value) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
    if (match == null) return null;
    final year = int.tryParse(match.group(1)!);
    final month = int.tryParse(match.group(2)!);
    final day = int.tryParse(match.group(3)!);
    if (year == null || month == null || day == null) return null;
    final dt = DateTime.utc(year, month, day);
    if (dt.year != year || dt.month != month || dt.day != day) return null;
    return dt;
  }
}
