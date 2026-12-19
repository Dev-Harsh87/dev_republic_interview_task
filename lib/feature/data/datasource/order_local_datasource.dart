import 'dart:convert';

import 'package:dev_republic_interview_task/core/database/app_database.dart';
import 'package:dev_republic_interview_task/feature/data/model/order_place_model.dart';

abstract class OrderLocalDatasource {
  Future<void> insertOrder(Orders order);
  Future<List<Orders>> getAllOrders();
  Future<List<Orders>> getSyncableOrders();
  Future<void> updateOrder(Orders order);
  Future<void> deleteOrder(String clientOrderId);
  Future<void> updateOrdersSyncStatus(
    List<String> clientOrderIds,
    String status,
  );
}

class OrderLocalDatasourceImpl implements OrderLocalDatasource {
  final AppDatabase appDatabase;

  OrderLocalDatasourceImpl(this.appDatabase);

  @override
  Future<void> insertOrder(Orders order) async {
    final db = await appDatabase.database;
    final itemsJson = jsonEncode(order.items.map((e) => e.toJson()).toList());

    await db.insert('orders', {
      'client_order_id': order.clientOrderId,
      'customer_name': order.customerName,
      'subtotal_cents': order.subtotalCents,
      'discount_percent': order.discountPercent,
      'total_cents': order.totalCents,
      'order_date': order.orderDate,
      'items_json': itemsJson,
      'sync_status': OrderSyncStatus.pending,
    });
  }

  @override
  Future<List<Orders>> getAllOrders() async {
    final db = await appDatabase.database;
    final rows = await db.query('orders', orderBy: 'id DESC');
    return _mapRowsToOrders(rows);
  }

  @override
  Future<List<Orders>> getSyncableOrders() async {
    final db = await appDatabase.database;
    final rows = await db.query(
      'orders',
      where: 'sync_status IN (?, ?)',
      whereArgs: [OrderSyncStatus.pending, OrderSyncStatus.failed],
      orderBy: 'id ASC',
    );
    return _mapRowsToOrders(rows);
  }

  List<Orders> _mapRowsToOrders(List<Map<String, Object?>> rows) {
    return rows.map((row) {
      final decodedItems =
          (jsonDecode(row['items_json'] as String) as List<dynamic>)
              .map((item) => Items.fromJson(item as Map<String, dynamic>))
              .toList();

      final totalCents = row['total_cents'] as int;
      final rawSubtotal = row['subtotal_cents'] as int?;
      return Orders(
        clientOrderId: row['client_order_id'] as String,
        customerName: row['customer_name'] as String,
        orderDate: row['order_date'] as String,
        items: decodedItems,
        subtotalCents:
            (rawSubtotal == null || rawSubtotal == 0) ? totalCents : rawSubtotal,
        discountPercent: (row['discount_percent'] as int?) ?? 0,
        totalCents: totalCents,
        syncStatus: row['sync_status'] as String? ?? OrderSyncStatus.pending,
      );
    }).toList();
  }

  @override
  Future<void> updateOrder(Orders order) async {
    final db = await appDatabase.database;
    final itemsJson = jsonEncode(order.items.map((e) => e.toJson()).toList());

    await db.update(
      'orders',
      {
        'customer_name': order.customerName,
        'subtotal_cents': order.subtotalCents,
        'discount_percent': order.discountPercent,
        'total_cents': order.totalCents,
        'order_date': order.orderDate,
        'items_json': itemsJson,
        'sync_status': OrderSyncStatus.pending,
      },
      where: 'client_order_id = ?',
      whereArgs: [order.clientOrderId],
    );
  }

  @override
  Future<void> deleteOrder(String clientOrderId) async {
    final db = await appDatabase.database;
    await db.delete(
      'orders',
      where: 'client_order_id = ?',
      whereArgs: [clientOrderId],
    );
  }

  @override
  Future<void> updateOrdersSyncStatus(
    List<String> clientOrderIds,
    String status,
  ) async {
    if (clientOrderIds.isEmpty) return;
    final db = await appDatabase.database;
    final placeholders = List.filled(clientOrderIds.length, '?').join(', ');
    await db.update(
      'orders',
      {'sync_status': status},
      where: 'client_order_id IN ($placeholders)',
      whereArgs: clientOrderIds,
    );
  }
}
