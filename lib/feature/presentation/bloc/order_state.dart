part of 'order_bloc.dart';

sealed class OrderState extends Equatable {
  const OrderState();

  @override
  List<Object?> get props => [];
}

class OrderInitial extends OrderState {
  const OrderInitial();
}

class OrderLoading extends OrderState {
  const OrderLoading();
}

class OrderLoaded extends OrderState {
  final List<Orders> orders;
  final String? message;
  final String? errorMessage;

  const OrderLoaded(
    this.orders, {
    this.message,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [orders, message, errorMessage];
}

class OrderSuccess extends OrderState {
  final String message;

  const OrderSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class OrderError extends OrderState {
  final String errorMessage;

  const OrderError(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}
