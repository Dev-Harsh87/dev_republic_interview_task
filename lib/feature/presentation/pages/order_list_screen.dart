import 'package:dev_republic_interview_task/feature/data/datasource/product_dummy_data.dart';
import 'package:dev_republic_interview_task/feature/data/model/order_place_model.dart';
import 'package:dev_republic_interview_task/feature/data/model/product_model.dart';
import 'package:dev_republic_interview_task/feature/presentation/bloc/order_bloc.dart';
import 'package:dev_republic_interview_task/feature/presentation/pages/developer_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<OrderBloc>().add(const FetchOrderEvent());
  }

  Future<void> _showEditDialog(Orders order) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _EditOrderDialog(
        order: order,
        onSave: (updatedOrder) {
          context.read<OrderBloc>().add(UpdateOrderEvent(updatedOrder));
        },
      ),
    );
  }

  Future<void> _confirmDelete(Orders order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Order'),
          content: Text('Delete order for ${order.customerName}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      context.read<OrderBloc>().add(DeleteOrderEvent(order.clientOrderId));
    }
  }

  (Color, Color) _statusColors(String status) {
    switch (status) {
      case OrderSyncStatus.synced:
        return (Colors.green.shade100, Colors.green.shade800);
      case OrderSyncStatus.syncing:
        return (Colors.blue.shade100, Colors.blue.shade800);
      case OrderSyncStatus.failed:
        return (Colors.red.shade100, Colors.red.shade800);
      case OrderSyncStatus.rejected:
        return (Colors.grey.shade300, Colors.grey.shade900);
      case OrderSyncStatus.pending:
      default:
        return (Colors.orange.shade100, Colors.orange.shade800);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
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
        ],
      ),
      body: BlocConsumer<OrderBloc, OrderState>(
        listener: (context, state) {
          if (state is OrderError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage)),
            );
          } else if (state is OrderLoaded) {
            if (state.message != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message!)),
              );
            } else if (state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage!)),
              );
            }
          }
        },
        builder: (context, state) {
          if (state is OrderLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is OrderError) {
            return Center(child: Text(state.errorMessage));
          }

          if (state is OrderLoaded) {
            if (state.orders.isEmpty) {
              return const Center(child: Text('No orders placed yet'));
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final order = state.orders[index];
                final subtotalAmount =
                    (order.subtotalCents / 100).toStringAsFixed(2);
                final discountAmount =
                    (order.discountCents / 100).toStringAsFixed(2);
                final totalAmount = (order.totalCents / 100).toStringAsFixed(2);
                final (bgColor, textColor) = _statusColors(order.syncStatus);

                return Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                order.customerName,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: bgColor,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                order.syncStatus.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: textColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Date: ${order.orderDate}  •  Items: ${order.items.length}',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Divider(height: 1),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Subtotal: ₹$subtotalAmount',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            Text(
                              'Discount (${order.discountPercent}%): -₹$discountAmount',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.green.shade700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total: ₹$totalAmount',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () => _showEditDialog(order),
                                  icon: const Icon(Icons.edit_outlined),
                                  tooltip: 'Edit Order',
                                ),
                                IconButton(
                                  onPressed: () => _confirmDelete(order),
                                  icon: const Icon(Icons.delete_outline),
                                  tooltip: 'Delete Order',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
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

class _EditOrderDialog extends StatefulWidget {
  final Orders order;
  final ValueChanged<Orders> onSave;

  const _EditOrderDialog({
    required this.order,
    required this.onSave,
  });

  @override
  State<_EditOrderDialog> createState() => _EditOrderDialogState();
}

class _EditOrderDialogState extends State<_EditOrderDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _discountController;
  final _formKey = GlobalKey<FormState>();
  late String _selectedDate;
  late List<Items> _editableItems;
  ProductModel? _selectedProductToAdd = ProductDummyData.products.first;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.order.customerName);
    _discountController = TextEditingController(
      text: widget.order.discountPercent.toString(),
    );
    _selectedDate = widget.order.orderDate;
    _editableItems = List<Items>.from(widget.order.items);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  int _computeSubtotalCents() => _editableItems.fold<int>(
        0,
        (sum, item) => sum + (item.quantity * item.unitPriceCents),
      );

  int get _parsedDiscountPercent {
    final text = _discountController.text.trim();
    if (text.isEmpty) return 0;
    return (int.tryParse(text) ?? 0).clamp(0, 20);
  }

  @override
  Widget build(BuildContext context) {
    final subtotalCents = _computeSubtotalCents();
    final discountPercent = _parsedDiscountPercent;
    final discountCents = calculateDiscountCents(subtotalCents, discountPercent);
    final totalCents = subtotalCents - discountCents;

    return AlertDialog(
      title: const Text('Edit Order'),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Customer Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Date: $_selectedDate'),
                    TextButton(
                      onPressed: () async {
                        final initial =
                            DateTime.tryParse(_selectedDate) ?? DateTime.now();
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: initial,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() {
                            _selectedDate =
                                '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                          });
                        }
                      },
                      child: const Text('Change'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _discountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'Discount (%)',
                    hintText: '0 - 20',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    isDense: true,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return null;
                    }
                    final parsed = int.tryParse(value.trim());
                    if (parsed == null || parsed < 0 || parsed > 20) {
                      return 'Must be 0–20';
                    }
                    return null;
                  },
                ),
                const Divider(),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<ProductModel>(
                        initialValue: _selectedProductToAdd,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Add Product',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                        items: ProductDummyData.products.map((p) {
                          return DropdownMenuItem<ProductModel>(
                            value: p,
                            child: Text(
                              '${p.productName} (₹${p.productPrice})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedProductToAdd = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: _selectedProductToAdd == null
                          ? null
                          : () {
                              final product = _selectedProductToAdd!;
                              setState(() {
                                final idx = _editableItems.indexWhere(
                                  (e) => e.productName == product.productName,
                                );
                                if (idx != -1) {
                                  final existing = _editableItems[idx];
                                  _editableItems[idx] = Items(
                                    productName: existing.productName,
                                    quantity: existing.quantity + 1,
                                    unitPriceCents: existing.unitPriceCents,
                                  );
                                } else {
                                  _editableItems.add(
                                    Items(
                                      productName: product.productName,
                                      quantity: 1,
                                      unitPriceCents:
                                          (product.productPrice * 100).round(),
                                    ),
                                  );
                                }
                              });
                            },
                      icon: const Icon(Icons.add_circle_outline),
                      tooltip: 'Add Item',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Items (${_editableItems.length})',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                if (_editableItems.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'At least 1 item is required',
                      style: TextStyle(color: Colors.red),
                    ),
                  )
                else
                  ...List.generate(_editableItems.length, (i) {
                    final item = _editableItems[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.productName,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              setState(() {
                                if (item.quantity > 1) {
                                  _editableItems[i] = Items(
                                    productName: item.productName,
                                    quantity: item.quantity - 1,
                                    unitPriceCents: item.unitPriceCents,
                                  );
                                } else {
                                  _editableItems.removeAt(i);
                                }
                              });
                            },
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              size: 20,
                            ),
                          ),
                          Text('${item.quantity}'),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              setState(() {
                                _editableItems[i] = Items(
                                  productName: item.productName,
                                  quantity: item.quantity + 1,
                                  unitPriceCents: item.unitPriceCents,
                                );
                              });
                            },
                            icon: const Icon(
                              Icons.add_circle_outline,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Subtotal'),
                    Text('₹${(subtotalCents / 100).toStringAsFixed(2)}'),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Discount ($discountPercent%)'),
                    Text('-₹${(discountCents / 100).toStringAsFixed(2)}'),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '₹${(totalCents / 100).toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if ((_formKey.currentState?.validate() ?? false) &&
                _editableItems.isNotEmpty) {
              final sub = _computeSubtotalCents();
              final pct = _parsedDiscountPercent;
              final disc = calculateDiscountCents(sub, pct);
              final updatedOrder = Orders(
                clientOrderId: widget.order.clientOrderId,
                customerName: _nameController.text.trim(),
                orderDate: _selectedDate,
                items: _editableItems,
                subtotalCents: sub,
                discountPercent: pct,
                totalCents: sub - disc,
                syncStatus: OrderSyncStatus.pending,
              );
              widget.onSave(updatedOrder);
              Navigator.pop(context);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
