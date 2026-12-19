import 'package:dev_republic_interview_task/feature/presentation/cart_bloc/cart_bloc.dart';
import 'package:dev_republic_interview_task/feature/presentation/pages/developer_settings_screen.dart';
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
                  builder: (_) => const DeveloperSettingsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.developer_mode),
            tooltip: 'Developer Settings',
          ),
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
          
          if (state is ProductInitial || state is ProductLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ProductError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(state.errorMessage),
              ),
            );
          }

          if (state is ProductLoaded) {
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.products.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final product = state.products[index];
                return Card(
                  margin: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: Colors.grey.shade300),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    title: Text(
                      product.productName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '₹${product.productPrice.toStringAsFixed(2)}',
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ),
                    trailing: FilledButton.tonalIcon(
                      onPressed: () {
                        context.read<CartBloc>().add(AddToCartEvent(product));
                      },
                      icon: const Icon(Icons.add_shopping_cart, size: 18),
                      label: const Text('Add'),
                    ),
                  ),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
