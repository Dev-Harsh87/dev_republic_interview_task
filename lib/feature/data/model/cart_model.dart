import 'package:dev_republic_interview_task/feature/data/model/product_model.dart';
import 'package:equatable/equatable.dart';

class CartModel extends Equatable {
  final ProductModel prodctModel;
  final int qty;

  CartModel({required this.prodctModel, required this.qty});

  CartModel copyWith({
    int? qty
}){
    return CartModel(prodctModel: prodctModel, qty: qty ?? this.qty);
  }

  double get grandTotoal => prodctModel.productPrice * qty;

  @override
  // TODO: implement props
  List<Object?> get props => [prodctModel, qty];
}
