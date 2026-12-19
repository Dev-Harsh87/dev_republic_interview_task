part of 'order_bloc.dart';

sealed class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object?> get props => [];
}

class CreateOrderEvent extends OrderEvent {
  final String customerName;
  final String orderDate;
  final List<Items> items;
  final int subtotalCents;
  final int discountPercent;
  final int totalCents;

  const CreateOrderEvent({
    required this.customerName,
    required this.orderDate,
    required this.items,
    required this.subtotalCents,
    this.discountPercent = 0,
    required this.totalCents,
  });

  @override
  List<Object?> get props => [
        customerName,
        orderDate,
        items,
        subtotalCents,
        discountPercent,
        totalCents,
      ];
}

class FetchOrderEvent extends OrderEvent {
  const FetchOrderEvent();
}

class UpdateOrderEvent extends OrderEvent {
  final Orders order;

  const UpdateOrderEvent(this.order);

  @override
  List<Object?> get props => [order];
}

class DeleteOrderEvent extends OrderEvent {
  final String clientOrderId;

  const DeleteOrderEvent(this.clientOrderId);

  @override
  List<Object?> get props => [clientOrderId];
}

class SyncOrderEvent extends OrderEvent {
  const SyncOrderEvent();
}
