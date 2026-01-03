import 'product.dart';
import 'customer.dart';

class SaleItem {
  final Product product;
  final int quantity;
  final double unitPrice;

  SaleItem({
    required this.product,
    required this.quantity,
    required this.unitPrice,
  });

  double get total => quantity * unitPrice;
}

class Sale {
  final String id;
  final Customer customer;
  final List<SaleItem> items;
  final DateTime date;
  final double totalAmount;
  final String status; // 'pending', 'completed', 'cancelled'

  Sale({
    required this.id,
    required this.customer,
    required this.items,
    required this.date,
    required this.totalAmount,
    this.status = 'completed',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer': customer.toJson(),
      'items': items.map((item) => {
            'product': item.product.toJson(),
            'quantity': item.quantity,
            'unitPrice': item.unitPrice,
          }).toList(),
      'date': date.toIso8601String(),
      'totalAmount': totalAmount,
      'status': status,
    };
  }

  factory Sale.fromJson(Map<String, dynamic> json) {
    return Sale(
      id: json['id'],
      customer: Customer.fromJson(json['customer']),
      items: (json['items'] as List)
          .map((item) => SaleItem(
                product: Product.fromJson(item['product']),
                quantity: item['quantity'],
                unitPrice: item['unitPrice'].toDouble(),
              ))
          .toList(),
      date: DateTime.parse(json['date']),
      totalAmount: json['totalAmount'].toDouble(),
      status: json['status'] ?? 'completed',
    );
  }
}



