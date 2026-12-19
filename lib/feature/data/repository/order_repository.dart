import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dev_republic_interview_task/feature/data/datasource/order_local_datasource.dart';
import 'package:dev_republic_interview_task/feature/data/datasource/order_remote_datasoruce.dart';
import 'package:dev_republic_interview_task/feature/data/model/order_place_model.dart';

abstract class OrderRepository {
  Future<void> createOrder(Orders order);
  Future<List<Orders>> getAllOrders();
  Future<void> updateOrder(Orders order);
  Future<void> deleteOrder(String clientOrderId);
  Future<void> syncPendingOrders();
}

class OrderRepositoryImpl implements OrderRepository {
  static const int _maxBatchSize = 5;

  final OrderLocalDatasource localDatasource;
  final OrderRemoteDatasource remoteDatasource;
  bool _isSyncing = false;

  OrderRepositoryImpl(this.localDatasource, this.remoteDatasource);

  @override
  Future<void> createOrder(Orders order) {
    return localDatasource.insertOrder(order);
  }

  @override
  Future<List<Orders>> getAllOrders() {
    return localDatasource.getAllOrders();
  }

  @override
  Future<void> updateOrder(Orders order) {
    return localDatasource.updateOrder(order);
  }

  @override
  Future<void> deleteOrder(String clientOrderId) {
    return localDatasource.deleteOrder(clientOrderId);
  }

  @override
  Future<void> syncPendingOrders() async {
    if (_isSyncing) {
      throw Exception('Sync already in progress');
    }

    _isSyncing = true;
    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity.every((result) => result == ConnectivityResult.none)) {
        throw Exception('No internet connection');
      }

      final syncableOrders = await localDatasource.getSyncableOrders();
      if (syncableOrders.isEmpty) {
        return;
      }

      for (var i = 0; i < syncableOrders.length; i += _maxBatchSize) {
        final end = (i + _maxBatchSize < syncableOrders.length)
            ? i + _maxBatchSize
            : syncableOrders.length;
        final batch = syncableOrders.sublist(i, end);
        final batchIds = batch.map((o) => o.clientOrderId).toList();

        await localDatasource.updateOrdersSyncStatus(
          batchIds,
          OrderSyncStatus.syncing,
        );

        try {
          final response = await remoteDatasource.submitOrders(
            OrderPlacedModel(orders: batch),
          );

          final syncedIds = <String>[];
          final rejectedIds = <String>[];
          for (final result in response.results) {
            if (result.status == 'accepted' || result.status == 'duplicate') {
              syncedIds.add(result.clientOrderId);
            } else {
              rejectedIds.add(result.clientOrderId);
            }
          }

          if (syncedIds.isNotEmpty) {
            await localDatasource.updateOrdersSyncStatus(
              syncedIds,
              OrderSyncStatus.synced,
            );
          }
          if (rejectedIds.isNotEmpty) {
            await localDatasource.updateOrdersSyncStatus(
              rejectedIds,
              OrderSyncStatus.rejected,
            );
          }
        } on OrderSyncException catch (e) {
          await localDatasource.updateOrdersSyncStatus(
            batchIds,
            e.isRejected ? OrderSyncStatus.rejected : OrderSyncStatus.failed,
          );
          rethrow;
        } catch (_) {
          await localDatasource.updateOrdersSyncStatus(
            batchIds,
            OrderSyncStatus.failed,
          );
          rethrow;
        }
      }
    } finally {
      _isSyncing = false;
    }
  }
}
