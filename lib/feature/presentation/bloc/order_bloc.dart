import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../data/model/order_place_model.dart';

part 'order_event.dart';
part 'order_state.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final List<Orders> _orders = [];

  OrderBloc() : super(const OrderInitial()) {
    on<CreateOrderEvent>(_createOrder);
    on<FetchOrderEvent>(_loadOrders);
    on<SyncOrderEvent>(_syncOrder);
  }

  Future<void> _createOrder(
    CreateOrderEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());
    try {
      final newOrder = Orders(
        clientOrderId: DateTime.now().microsecondsSinceEpoch.toString(),
        customerName: event.customerName,
        orderDate: event.orderDate,
        items: event.items,
        totalCents: event.totalCents,
      );
      _orders.add(newOrder);
      emit(const OrderSuccess('Order placed successfully'));
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }

  Future<void> _loadOrders(
    FetchOrderEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());
    try {
      emit(OrderLoaded(List<Orders>.from(_orders)));
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }

  Future<void> _syncOrder(
    SyncOrderEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      emit(OrderSuccess('Synced ${_orders.length} order(s)'));
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }
}
