import 'package:dev_republic_interview_task/feature/data/datasource/product_dummy_data.dart';

import '../model/product_model.dart';

abstract class ProductDatasource {
  Future<List<ProductModel>> getAllProducts();
}


class ProductDataSourceImpl extends ProductDatasource {


  @override
  Future<List<ProductModel>> getAllProducts()  async {
    await Future.delayed(const Duration(seconds: 1));

    return ProductDummyData.products;
  }
}
