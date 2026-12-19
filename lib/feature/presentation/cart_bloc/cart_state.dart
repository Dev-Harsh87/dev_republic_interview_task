part of 'cart_bloc.dart';

class CartState extends Equatable {
  final List<CartModel> cart;
  final double grandTotal;

  CartState({this.cart = const [], this.grandTotal = 0});

  int get totalQuantity {
    return cart.fold<int>(
      0,
          (total, item) => total + item.qty,
    );
  }

  CartState copyWith({
    List<CartModel>? items,
    double? grandTotal,
  }) {
    return CartState(
      cart: items ?? this.cart,
      grandTotal: grandTotal ?? this.grandTotal,
    );
  }



  @override
  List<Object?> get props => [cart, grandTotal];
}
