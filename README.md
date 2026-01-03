# Sales Mobile App

A modern, feature-rich sales management mobile application built with Flutter and Dart.

## Features

- **Dashboard**: View sales statistics, total revenue, customer count, and recent sales
- **Product Management**: Add, edit, and delete products with pricing and inventory tracking
- **Customer Management**: Manage customer information including contact details
- **Sales Management**: Create new sales, view sales history, and track transactions
- **Modern UI**: Beautiful Material Design 3 interface with smooth navigation

## Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK
- Android Studio / Xcode (for mobile development)
- VS Code or Android Studio (for development)

### Installation

1. Clone or download this project
2. Navigate to the project directory
3. Install dependencies:

```bash
flutter pub get
```

### Running the App

```bash
flutter run
```

This will launch the app on your connected device or emulator.

## Project Structure

```
lib/
├── main.dart                 # App entry point and navigation
├── models/
│   ├── product.dart          # Product data model
│   ├── customer.dart         # Customer data model
│   └── sale.dart             # Sale/SaleItem data models
├── screens/
│   ├── dashboard_screen.dart # Main dashboard with statistics
│   ├── products_screen.dart  # Product management screen
│   ├── customers_screen.dart # Customer management screen
│   ├── sales_screen.dart     # Sales list and details
│   └── add_sale_screen.dart  # Create new sale screen
└── services/
    └── data_service.dart     # Data management service (in-memory)
```

## Usage

1. **Dashboard**: View overall sales statistics and recent transactions
2. **Products**: Add products with name, description, price, stock, and category
3. **Customers**: Add customer information including name, email, phone, and address
4. **Sales**: Create new sales by selecting a customer and adding products, view sales history

## Data Storage

Currently, the app uses in-memory storage. To persist data, you can integrate:
- SQLite (using `sqflite` package)
- Firebase Firestore
- REST API backend
- Local JSON file storage

## License

This project is open source and available for personal and commercial use.



