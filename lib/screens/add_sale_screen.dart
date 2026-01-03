import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/customer.dart';
import '../models/sale.dart';
import '../services/data_service.dart';

class AddSaleScreen extends StatefulWidget {
  const AddSaleScreen({super.key});

  @override
  State<AddSaleScreen> createState() => _AddSaleScreenState();
}

class _AddSaleScreenState extends State<AddSaleScreen> {
  Customer? _selectedCustomer;
  final List<SaleItem> _items = [];

  @override
  void initState() {
    super.initState();
    DataService.initialize();
  }

  void _selectCustomer() {
    final customers = DataService.getCustomers();
    if (customers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a customer first')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Customer'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: customers.length,
            itemBuilder: (context, index) {
              final customer = customers[index];
              return ListTile(
                title: Text(customer.name),
                subtitle: Text(customer.email),
                onTap: () {
                  setState(() {
                    _selectedCustomer = customer;
                  });
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _addProduct() {
    final products = DataService.getProducts().where((p) => p.stock > 0).toList();
    if (products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No products available')),
      );
      return;
    }

    Product? selectedProduct;
    int quantity = 1;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Product'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<Product>(
                decoration: const InputDecoration(
                  labelText: 'Product',
                  border: OutlineInputBorder(),
                ),
                items: products.map((product) {
                  return DropdownMenuItem(
                    value: product,
                    child: Text('${product.name} (\$${product.price.toStringAsFixed(2)}) - Stock: ${product.stock}'),
                  );
                }).toList(),
                onChanged: (product) {
                  setDialogState(() {
                    selectedProduct = product;
                    quantity = 1;
                  });
                },
              ),
              if (selectedProduct != null) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text('Quantity: '),
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: quantity > 1
                          ? () {
                              setDialogState(() {
                                quantity--;
                              });
                            }
                          : null,
                    ),
                    Text(quantity.toString()),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: quantity < (selectedProduct?.stock ?? 0)
                          ? () {
                              setDialogState(() {
                                quantity++;
                              });
                            }
                          : null,
                    ),
                    const Spacer(),
                    Text('Max: ${selectedProduct?.stock ?? 0}'),
                  ],
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: selectedProduct == null
                  ? null
                  : () {
                      final existingIndex = _items.indexWhere(
                        (item) => item.product.id == selectedProduct!.id,
                      );

                      if (existingIndex != -1) {
                        final existingItem = _items[existingIndex];
                        final newQuantity = existingItem.quantity + quantity;
                        if (newQuantity <= selectedProduct!.stock) {
                          setState(() {
                            _items[existingIndex] = SaleItem(
                              product: selectedProduct!,
                              quantity: newQuantity,
                              unitPrice: selectedProduct!.price,
                            );
                          });
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Insufficient stock')),
                          );
                        }
                      } else {
                        setState(() {
                          _items.add(SaleItem(
                            product: selectedProduct!,
                            quantity: quantity,
                            unitPrice: selectedProduct!.price,
                          ));
                        });
                      }
                      Navigator.pop(context);
                    },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  void _updateQuantity(int index, int newQuantity) {
    if (newQuantity <= 0) {
      _removeItem(index);
      return;
    }
    final item = _items[index];
    if (newQuantity > item.product.stock) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Insufficient stock')),
      );
      return;
    }
    setState(() {
      _items[index] = SaleItem(
        product: item.product,
        quantity: newQuantity,
        unitPrice: item.unitPrice,
      );
    });
  }

  void _saveSale() {
    if (_selectedCustomer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a customer')),
      );
      return;
    }

    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one item')),
      );
      return;
    }

    final totalAmount = _items.fold(0.0, (sum, item) => sum + item.total);
    final sale = Sale(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      customer: _selectedCustomer!,
      items: _items,
      date: DateTime.now(),
      totalAmount: totalAmount,
    );

    DataService.addSale(sale);
    Navigator.pop(context, true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sale created: \$${totalAmount.toStringAsFixed(2)}'),
        backgroundColor: Colors.green,
      ),
    );
  }

  double get _totalAmount => _items.fold(0.0, (sum, item) => sum + item.total);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Sale'),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Customer Selection
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(_selectedCustomer?.name ?? 'Select Customer'),
                      subtitle: Text(_selectedCustomer?.email ?? 'Tap to select'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: _selectCustomer,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Items Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Items',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _addProduct,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Product'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  if (_items.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: Text(
                            'No items added yet',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                    )
                  else
                    ..._items.asMap().entries.map((entry) {
                      final index = entry.key;
                      final item = entry.value;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(item.product.name),
                          subtitle: Text('\$${item.unitPrice.toStringAsFixed(2)} each'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: () => _updateQuantity(index, item.quantity - 1),
                              ),
                              Text(
                                item.quantity.toString(),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: () => _updateQuantity(index, item.quantity + 1),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _removeItem(index),
                              ),
                            ],
                          ),
                          isThreeLine: true,
                          dense: false,
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),

          // Bottom Summary
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Amount',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '\$${_totalAmount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saveSale,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Complete Sale',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}



