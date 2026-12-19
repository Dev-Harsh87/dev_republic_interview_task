import 'package:bloc/bloc.dart';
import 'package:dev_republic_interview_task/feature/data/model/product_model.dart';
import 'package:dev_republic_interview_task/feature/data/repository/product_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

part 'product_event.dart';
part 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository productRepository;
  ProductBloc(this.productRepository) : super(ProductInitial()) {
    on<FetchProducts>(_loadProducts);
  }

  Future<void> _loadProducts(FetchProducts event, Emitter<ProductState> emit ) async {
    emit(ProductLoading());
    try{
      final productData = await productRepository.getAllProducts();
      emit(ProductLoaded(productData));
    }catch(e){
      emit(ProductError(e.toString()));
    }
  }
}


