import 'package:dev_republic_interview_task/feature/presentation/product_bloc/product_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Product Screen "),
        actions: [
          IconButton(onPressed: () {}, icon: Icon(Icons.add_shopping_cart)),
        ],
      ),
      body: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, state) {
          
          if(state is ProductInitial || state is ProductLoading){
            return CircularProgressIndicator();
          }
          
          if(state is ProductError){
            return Text(state.errorMessage);
          }
          
          if(state is ProductLoaded){
            return ListView.builder(
              itemCount: state.products.length,
                itemBuilder: (context, index) {
                  final product = state.products[index];
                  return ListTile(
                      title: Text(product.productName),
                      subtitle: Text('₹${product.productPrice}'),
                      trailing:TextButton(onPressed: (){}, child: Text("Cart")),
                  );
                },

            );
          }
          return SizedBox.shrink();
        },
      ),
    );
  }
}
