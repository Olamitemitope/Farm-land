import '../models/product.dart';
import '../models/customer.dart';
import '../models/sale.dart';

class DataService {
  // In-memory storage (in a real app, this would be a database)
  static final List<Product> _products = [];
  static final List<Customer> _customers = [];
  static final List<Sale> _sales = [];

  // Initialize with sample data
  static void initialize() {
    if (_products.isEmpty) {
      _products.addAll([
        Product(
          id: '1',
          name: 'Laptop Pro',
          description: 'High-performance laptop for professionals',
          price: 1299.99,
          stock: 25,
          category: 'Electronics',
        ),
        Product(
          id: '2',
          name: 'Wireless Mouse',
          description: 'Ergonomic wireless mouse',
          price: 29.99,
          stock: 100,
          category: 'Electronics',
        ),
        Product(
          id: '3',
          name: 'Office Chair',
          description: 'Comfortable ergonomic office chair',
          price: 199.99,
          stock: 50,
          category: 'Furniture',
        ),
        Product(
          id: '4',
          name: 'Monitor 27"',
          description: '4K Ultra HD monitor',
          price: 399.99,
          stock: 30,
          category: 'Electronics',
        ),
      ]);
    }

    if (_customers.isEmpty) {
      _customers.addAll([
        Customer(
          id: '1',
          name: 'John Doe',
          email: 'john.doe@email.com',
          phone: '+1234567890',
          address: '123 Main St, City, Country',
        ),
        Customer(
          id: '2',
          name: 'Jane Smith',
          email: 'jane.smith@email.com',
          phone: '+0987654321',
          address: '456 Oak Ave, City, Country',
        ),
        Customer(
          id: '3',
          name: 'Bob Johnson',
          email: 'bob.johnson@email.com',
          phone: '+1122334455',
          address: '789 Pine Rd, City, Country',
        ),
      ]);
    }
  }

  // Product methods
  static List<Product> getProducts() => List.unmodifiable(_products);
  
  static void addProduct(Product product) {
    _products.add(product);
  }
  
  static void updateProduct(Product product) {
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      _products[index] = product;
    }
  }
  
  static void deleteProduct(String id) {
    _products.removeWhere((p) => p.id == id);
  }

  // Customer methods
  static List<Customer> getCustomers() => List.unmodifiable(_customers);
  
  static void addCustomer(Customer customer) {
    _customers.add(customer);
  }
  
  static void updateCustomer(Customer customer) {
    final index = _customers.indexWhere((c) => c.id == customer.id);
    if (index != -1) {
      _customers[index] = customer;
    }
  }
  
  static void deleteCustomer(String id) {
    _customers.removeWhere((c) => c.id == id);
  }

  // Sale methods
  static List<Sale> getSales() => List.unmodifiable(_sales);
  
  static void addSale(Sale sale) {
    _sales.add(sale);
    // Update customer's last purchase date
    final customerIndex = _customers.indexWhere((c) => c.id == sale.customer.id);
    if (customerIndex != -1) {
      _customers[customerIndex] = sale.customer.copyWith(
        lastPurchaseDate: sale.date,
      );
    }
    // Update product stock
    for (var item in sale.items) {
      final productIndex = _products.indexWhere((p) => p.id == item.product.id);
      if (productIndex != -1) {
        final product = _products[productIndex];
        _products[productIndex] = product.copyWith(
          stock: product.stock - item.quantity,
        );
      }
    }
  }
  
  static void deleteSale(String id) {
    _sales.removeWhere((s) => s.id == id);
  }

  // Statistics
  static double getTotalSales() {
    return _sales.fold(0.0, (sum, sale) => sum + sale.totalAmount);
  }

  static int getTotalCustomers() => _customers.length;
  
  static int getTotalProducts() => _products.length;
  
  static int getTotalSalesCount() => _sales.length;
  
  static List<Sale> getRecentSales({int limit = 5}) {
    final sortedSales = List<Sale>.from(_sales);
    sortedSales.sort((a, b) => b.date.compareTo(a.date));
    return sortedSales.take(limit).toList();
  }
}



