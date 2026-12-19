import 'package:bloc/bloc.dart';
import 'package:dev_republic_interview_task/feature/data/repository/order_repository.dart';
import 'package:equatable/equatable.dart';

import '../../data/model/order_place_model.dart';

part 'order_event.dart';
part 'order_state.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderRepository orderRepository;

  OrderBloc(this.orderRepository) : super(const OrderInitial()) {
    on<CreateOrderEvent>(_createOrder);
    on<FetchOrderEvent>(_loadOrders);
    on<UpdateOrderEvent>(_updateOrder);
    on<DeleteOrderEvent>(_deleteOrder);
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
        subtotalCents: event.subtotalCents,
        discountPercent: event.discountPercent,
        totalCents: event.totalCents,
        syncStatus: OrderSyncStatus.pending,
      );
      await orderRepository.createOrder(newOrder);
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
      final orders = await orderRepository.getAllOrders();
      emit(OrderLoaded(orders));
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }

  Future<void> _updateOrder(
    UpdateOrderEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());
    try {
      await orderRepository.updateOrder(event.order);
      final orders = await orderRepository.getAllOrders();
      emit(OrderLoaded(orders, message: 'Order updated'));
    } catch (e) {
      final orders = await orderRepository.getAllOrders();
      emit(OrderLoaded(orders, errorMessage: e.toString()));
    }
  }

  Future<void> _deleteOrder(
    DeleteOrderEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());
    try {
      await orderRepository.deleteOrder(event.clientOrderId);
      final orders = await orderRepository.getAllOrders();
      emit(OrderLoaded(orders, message: 'Order deleted'));
    } catch (e) {
      final orders = await orderRepository.getAllOrders();
      emit(OrderLoaded(orders, errorMessage: e.toString()));
    }
  }

  Future<void> _syncOrder(
    SyncOrderEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());
    try {
      await orderRepository.syncPendingOrders();
      final orders = await orderRepository.getAllOrders();
      emit(OrderLoaded(orders, message: 'Orders synced successfully'));
    } catch (e) {
      final orders = await orderRepository.getAllOrders();
      emit(OrderLoaded(orders, errorMessage: e.toString()));
    }
  }
}
