import 'package:equatable/equatable.dart';

class ProductModel extends Equatable {
  final int productId;
  final String productName;
  final double productPrice;

  const ProductModel({
    required this.productId,
    required this.productName,
    required this.productPrice,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      productId: map['id'],
      productName: map['product_name'],
      productPrice: map['product_price'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "product_id": productId,
      "product_name": productName,
      "product_price": productPrice,
    };
  }

  @override
  // TODO: implement props
  List<Object?> get props => [productId, productName, productPrice];
}
