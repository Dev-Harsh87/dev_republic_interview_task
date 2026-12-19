import 'package:dev_republic_interview_task/feature/data/datasource/product_datasource.dart';
import 'package:dev_republic_interview_task/feature/data/model/product_model.dart';

abstract class ProductRepository {
  Future<List<ProductModel>> getAllProducts();
}

class ProductRepositoryImpl extends ProductRepository {
  final ProductDatasource productDatasource;

  ProductRepositoryImpl(this.productDatasource);

  @override
  Future<List<ProductModel>> getAllProducts() {
    return productDatasource.getAllProducts();
  }
}