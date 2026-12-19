import 'package:bloc/bloc.dart';
import 'package:dev_republic_interview_task/feature/data/model/cart_model.dart';
import 'package:dev_republic_interview_task/feature/data/model/product_model.dart';
import 'package:equatable/equatable.dart';

part 'cart_event.dart';
part 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(CartState()) {
    on<AddToCartEvent>(_addToCart);
    on<IncreaseQtyEvent>(_increaseQty);
    on<DecreaseQtyEvent>(_decreaseQty);
    on<ClearCartEvent>((event, emit) => emit(CartState()));
    // on<RemoveQtyEvent>(_removeQty);
  }
  void _addToCart(
      AddToCartEvent event,
      Emitter<CartState> emit
      ){
    final item  = List<CartModel>.from(state.cart);

    final index = item.indexWhere(
          (item) => item.prodctModel.productId == event.product.productId,
    );

    if (index != -1) {
      item[index] = item[index].copyWith(
        qty: item[index].qty + 1,
      );
    } else {
      item.add(
        CartModel(
          prodctModel:  event.product,
          qty: 1,
        ),
      );
    }
    _updateCart(item, emit);
  }


  void _increaseQty(
      IncreaseQtyEvent event,
      Emitter<CartState> emit
      ){
    final item  = List<CartModel>.from(state.cart);

    final index = item.indexWhere(
          (item) => item.prodctModel.productId == event.productId,
    );

    if (index != -1) {
      item[index] = item[index].copyWith(
        qty: item[index].qty + 1,
      );
    }

    _updateCart(item, emit);
  }


  void _decreaseQty(
      DecreaseQtyEvent event,
      Emitter<CartState> emit
      ){
    final item  = List<CartModel>.from(state.cart);

    final index = item.indexWhere(
          (item) => item.prodctModel.productId == event.productId,
    );

    if (index != -1) {
      if (item[index].qty > 1) {
        item[index] = item[index].copyWith(
          qty: item[index].qty - 1,
        );
      } else {
        item.removeAt(index);
      }
    }

    _updateCart(item, emit);
  }
  void _updateCart(
      List<CartModel> items,
      Emitter<CartState> emit,
      ) {
    final total = items.fold<double>(
      0,
          (sum, item) => sum + item.grandTotoal,
    );

    emit(
      CartState(
        cart: items,
        grandTotal: total,
      ),
    );
  }
}
