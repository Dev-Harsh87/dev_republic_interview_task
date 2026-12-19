import 'package:dev_republic_interview_task/feature/data/model/cart_model.dart';
import 'package:dev_republic_interview_task/feature/data/model/order_place_model.dart';
import 'package:dev_republic_interview_task/feature/presentation/bloc/order_bloc.dart';
import 'package:dev_republic_interview_task/feature/presentation/cart_bloc/cart_bloc.dart';
import 'package:dev_republic_interview_task/feature/presentation/pages/order_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrderScreen extends StatefulWidget {
  final List<CartModel> cart;
  const OrderScreen({required this.cart,super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {

  final customerNameController = TextEditingController();
  final discountController = TextEditingController(text: '0');
  final _formKey = GlobalKey<FormState>();
  DateTime selectedDate = DateTime.now();

  @override
  void dispose() {
    customerNameController.dispose();
    discountController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  int get _parsedDiscountPercent {
    final text = discountController.text.trim();
    if (text.isEmpty) return 0;
    return (int.tryParse(text) ?? 0).clamp(0, 20);
  }

  @override
  Widget build(BuildContext context) {
    final cartState = context.watch<CartBloc>().state;
    final cart = cartState.cart;
    final subtotalCents = cart.fold<int>(
      0,
      (sum, item) => sum + ((item.prodctModel.productPrice * 100).round() * item.qty),
    );
    final discountPercent = _parsedDiscountPercent;
    final discountCents = calculateDiscountCents(subtotalCents, discountPercent);
    final totalCents = subtotalCents - discountCents;

    return BlocListener<OrderBloc, OrderState>(
      listener: (context, state) {
        if (state is OrderSuccess) {
          context.read<CartBloc>().add(const ClearCartEvent());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const OrderListScreen(),
            ),
          );
        } else if (state is OrderError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage)),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Offline-Order-App"),
          actions: [
            IconButton(
              onPressed: () {
                context.read<OrderBloc>().add(const FetchOrderEvent());
              },
              icon: const Icon(Icons.refresh),
            ),
            IconButton(
              onPressed: () {
                context.read<OrderBloc>().add(const SyncOrderEvent());
              },
              icon: const Icon(Icons.sync),
            ),
          ],
        ),
        body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: customerNameController,
                    decoration: InputDecoration(
                      labelText: 'Customer Name',
                      hintText: 'Enter customer name',
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Name is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
                              style: const TextStyle(fontSize: 15),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: pickDate,
                          child: const Text("Select Date"),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: discountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Discount (%)',
                      hintText: '0 - 20 (optional)',
                      prefixIcon: const Icon(Icons.percent),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return null;
                      }
                      final parsed = int.tryParse(value.trim());
                      if (parsed == null || parsed < 0 || parsed > 20) {
                        return 'Discount must be a whole number between 0 and 20';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 48,
                    child: BlocBuilder<OrderBloc, OrderState>(
                      builder: (context, state) {
                        final isLoading = state is OrderLoading;
                        return ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () {
                                  if (_formKey.currentState?.validate() ?? false) {
                                    if (cart.isEmpty) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Cart is empty'),
                                        ),
                                      );
                                      return;
                                    }
                                    final formattedDate =
                                        '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';
                                    final orderItems = cart
                                        .map(
                                          (item) => Items(
                                            productName: item.prodctModel.productName,
                                            quantity: item.qty,
                                            unitPriceCents:
                                                (item.prodctModel.productPrice * 100)
                                                    .round(),
                                          ),
                                        )
                                        .toList();
                                    context.read<OrderBloc>().add(
                                          CreateOrderEvent(
                                            customerName:
                                                customerNameController.text.trim(),
                                            orderDate: formattedDate,
                                            items: orderItems,
                                            subtotalCents: subtotalCents,
                                            discountPercent: discountPercent,
                                            totalCents: totalCents,
                                          ),
                                        );
                                  }
                                },
                          child: isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text("Submit"),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                Text(
                  "Order Items (${cart.length})",
                  style: Theme.of(context).textTheme.titleMedium,
                ),

              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: cart.isEmpty
                  ? const Center(child: Text("No items in cart"))
                  : ListView.separated(
                      itemCount: cart.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final data = cart[index];
                        return Card(
                          margin: EdgeInsets.zero,
                          child: Column(
                            children: [
                              ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 4,
                                ),
                                title: Text(data.prodctModel.productName),
                                subtitle: Text("Qty: ${data.qty}"),
                                trailing: Text(
                                  "₹${data.grandTotoal.toStringAsFixed(2)}",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    ElevatedButton(
                                      onPressed: () {
                                        context.read<CartBloc>().add(
                                              IncreaseQtyEvent(
                                                data.prodctModel.productId,
                                              ),
                                            );
                                      },
                                      child: const Text("Increase"),
                                    ),
                                    ElevatedButton(
                                      onPressed: () {
                                        context.read<CartBloc>().add(
                                              DecreaseQtyEvent(
                                                data.prodctModel.productId,
                                              ),
                                            );
                                      },
                                      child: const Text("Decrease"),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              width: double.infinity,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Subtotal", style: TextStyle(fontSize: 15)),
                      Text(
                        "₹${(subtotalCents / 100).toStringAsFixed(2)}",
                        style: const TextStyle(fontSize: 15),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Discount ($discountPercent%)",
                        style: const TextStyle(fontSize: 15),
                      ),
                      Text(
                        "-₹${(discountCents / 100).toStringAsFixed(2)}",
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Total",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "₹${(totalCents / 100).toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          ],
        ),
      ),
      ),
    );
  }
}

