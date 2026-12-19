part of 'product_bloc.dart';

sealed class ProductState extends Equatable {
  const ProductState();
  @override
  List<Object> get props => [];
}

final class ProductInitial extends ProductState {}

final class ProductLoading extends ProductState{}

final class ProductLoaded extends ProductState{
  
  final List<ProductModel> products;
  
  ProductLoaded(this.products);
  
  @override
  // TODO: implement props
  List<Object> get props => [products];
}

class ProductError extends ProductState{
  final String errorMessage;
  ProductError(this.errorMessage);

  @override
  // TODO: implement props
  List<Object> get props => [errorMessage];
}
