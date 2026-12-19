import 'package:dev_republic_interview_task/feature/presentation/cart_bloc/cart_bloc.dart';
import 'package:dev_republic_interview_task/feature/presentation/pages/order_list_screen.dart';
import 'package:dev_republic_interview_task/feature/presentation/pages/order_screen.dart';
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
        title: const Text("Product Screen"),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const OrderListScreen(),
                ),
              );
            },
            icon: const Icon(Icons.receipt_long),
          ),
          BlocBuilder<CartBloc, CartState>(
            builder: (context, state) {
              return Row(
                children: [
                  Stack(
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => OrderScreen(
                                cart: state.cart,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add_shopping_cart),
                      ),

                      if (state.totalQuantity > 0)
                        Positioned(
                          right: 5,
                          top: 5,
                          child: CircleAvatar(
                            radius: 9,
                            child: Text(
                              '${state.totalQuantity}',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, state) {
          
          if(state is ProductInitial || state is ProductLoading){
            return Center(child: CircularProgressIndicator());
          }
          
          if(state is ProductError){
            return Text(state.errorMessage);
          }
          
          if(state is ProductLoaded){
            return ListView.builder(
              itemCount: state.products.length,
                itemBuilder: (context, index) {
                  final product = state.products[index];
                  return Container(
                    margin: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.black
                      )
                    ),
                    child: ListTile(
                        title: Text(product.productName),
                        subtitle: Text('₹${product.productPrice}'),
                        trailing:TextButton(onPressed: (){
                          context.read<CartBloc>().add(
                            AddToCartEvent(product),

                          );
                        }, child: Text("Cart")),
                    ),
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
