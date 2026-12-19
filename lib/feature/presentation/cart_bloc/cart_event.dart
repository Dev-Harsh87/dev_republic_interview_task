part of 'cart_bloc.dart';

 class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];

}

class AddToCartEvent extends CartEvent{
   final ProductModel product;

   AddToCartEvent(this.product);

  @override
  List<Object?> get props => [product];
}


class IncreaseQtyEvent extends CartEvent{
   final int productId;

   IncreaseQtyEvent(this.productId);

   @override
  List<Object?> get props => [productId];
}


class DecreaseQtyEvent extends CartEvent{
  final int productId;

  DecreaseQtyEvent(this.productId);

  @override
  List<Object?> get props => [productId];
}


class RemoveQtyEvent extends CartEvent{
  final int productId;

  RemoveQtyEvent(this.productId);

  @override
  List<Object?> get props => [productId];
}

class ClearCartEvent extends CartEvent {
  const ClearCartEvent();
}

