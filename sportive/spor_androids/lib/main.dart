import 'dart:math';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MarketPosApp());
}

class MarketPosApp extends StatelessWidget {
  const MarketPosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: MarketController(
        MarketRepository.seeded(),
        ApiRepository(MarketApiClient()),
      ),
      child: AppHost(),
    );
  }
}

class AppHost extends StatelessWidget {
  AppHost({super.key});

  final _dark = AppTheme.dark();
  final _light = AppTheme.light();

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Nova Market POS',
      theme: _light,
      darkTheme: _dark,
      themeMode: controller.themeMode,
      home: controller.isAuthenticated
          ? const ShellScreen()
          : const LoginScreen(),
    );
  }
}

class AppScope extends InheritedNotifier<MarketController> {
  const AppScope({
    super.key,
    required MarketController controller,
    required super.child,
  }) : super(notifier: controller);

  static MarketController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope bulunamadi');
    return scope!.notifier!;
  }
}

class AppTheme {
  static const _green = Color(0xFF34F5AD);
  static const _orange = Color(0xFFFFB000);
  static const _ink = Color(0xFF0A101A);

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: _green,
      brightness: Brightness.dark,
      primary: _green,
      secondary: _orange,
      surface: const Color(0xFF101822),
    );

    return _base(scheme).copyWith(
      scaffoldBackgroundColor: const Color(0xFF070D16),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: const Color(0xFF0B111B),
        selectedIconTheme: const IconThemeData(color: _green),
        selectedLabelTextStyle: const TextStyle(
          color: _green,
          fontWeight: FontWeight.w800,
        ),
        unselectedLabelTextStyle: const TextStyle(
          color: Color(0xFF8A93A5),
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: _cardTheme(const Color(0xFF101822), const Color(0xFF263544)),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Color(0xFF152131),
      ),
    );
  }

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF00A86B),
      brightness: Brightness.light,
      primary: const Color(0xFF007A5A),
      secondary: const Color(0xFFC06C00),
      surface: Colors.white,
    );

    return _base(scheme).copyWith(
      scaffoldBackgroundColor: const Color(0xFFEDF4F1),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.white,
        selectedIconTheme: const IconThemeData(color: Color(0xFF006C47)),
        selectedLabelTextStyle: const TextStyle(
          color: Color(0xFF006C47),
          fontWeight: FontWeight.w800,
        ),
        unselectedLabelTextStyle: const TextStyle(
          color: Color(0xFF5B6573),
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: _cardTheme(Colors.white, const Color(0xFFE2E8F0)),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static ThemeData _base(ColorScheme scheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Roboto',
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0),
        headlineMedium: TextStyle(
          fontWeight: FontWeight.w900,
          letterSpacing: 0,
        ),
        titleLarge: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0),
        titleMedium: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0),
        bodyMedium: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 0),
        labelLarge: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.brightness == Brightness.dark
            ? const Color(0xFF0B111B)
            : const Color(0xFFFFFFFF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: scheme.primary, width: 1.4),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          foregroundColor: _ink,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: 0,
          ),
        ),
      ),
    );
  }

  static CardThemeData _cardTheme(Color color, Color border) {
    return CardThemeData(
      color: color,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: border),
      ),
    );
  }
}

enum ProductType { piece, kilogram }

enum StockAction { sale, manualAdd, manualRemove }

enum PaymentMethod { cash, creditCard, debitCard, mixed }

class Product {
  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.barcode,
    required this.categoryId,
    required this.categoryName,
    required this.salePrice,
    required this.buyPrice,
    required this.stock,
    required this.minStock,
    required this.type,
    this.isActive = true,
    this.isFavorite = false,
  });

  final int id;
  final String name;
  final String description;
  final String barcode;
  final int categoryId;
  final String categoryName;
  final double salePrice;
  final double buyPrice;
  double stock;
  final double minStock;
  final ProductType type;
  final bool isActive;
  final bool isFavorite;

  double get profitPerUnit => salePrice - buyPrice;
  bool get isCritical => stock <= minStock;
  String get unitLabel => type == ProductType.piece ? 'Adet' : 'Kg';
}

class Category {
  const Category(this.id, this.name);

  final int id;
  final String name;
}

class CartLine {
  CartLine({required this.product, required this.quantity});

  final Product product;
  double quantity;

  double get total => product.salePrice * quantity;
  String get quantityLabel {
    if (product.type == ProductType.kilogram && quantity < 1) {
      return '${(quantity * 1000).round()} g';
    }
    return product.type == ProductType.kilogram
        ? '${quantity.toStringAsFixed(2)} kg'
        : '${quantity.toStringAsFixed(0)} adet';
  }
}

class Sale {
  Sale({
    required this.id,
    required this.saleNumber,
    required this.items,
    required this.totalAmount,
    required this.paymentMethod,
    required this.createdAt,
    required this.cashier,
  });

  final int id;
  final String saleNumber;
  final List<SaleItem> items;
  final double totalAmount;
  final PaymentMethod paymentMethod;
  final DateTime createdAt;
  final String cashier;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'saleNumber': saleNumber,
      'items': items.map((i) => i.toJson()).toList(),
      'totalAmount': totalAmount,
      'paymentMethod': paymentMethod.index,
      'createdAt': createdAt.toIso8601String(),
      'cashier': cashier,
    };
  }

  static Sale fromJson(Map<String, dynamic> json) {
    final itemsRaw = json['items'] as List<dynamic>? ?? const [];
    final items = itemsRaw
        .map(
          (e) => SaleItem.fromJson(
            e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{},
          ),
        )
        .toList();
    final pmIndex = int.tryParse(json['paymentMethod']?.toString() ?? '') ?? 0;
    final paymentMethod =
        (pmIndex >= 0 && pmIndex < PaymentMethod.values.length)
        ? PaymentMethod.values[pmIndex]
        : PaymentMethod.cash;
    final createdAt =
        DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
        DateTime.now();
    return Sale(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      saleNumber: json['saleNumber']?.toString() ?? '',
      items: items,
      totalAmount: (json['totalAmount'] is num)
          ? (json['totalAmount'] as num).toDouble()
          : double.tryParse(json['totalAmount']?.toString() ?? '') ?? 0.0,
      paymentMethod: paymentMethod,
      createdAt: createdAt,
      cashier: json['cashier']?.toString() ?? 'Kasiyer',
    );
  }
}

class SaleItem {
  const SaleItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.unitType,
  });

  final int productId;
  final String productName;
  final double quantity;
  final double unitPrice;
  final double totalPrice;
  final ProductType unitType;

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'totalPrice': totalPrice,
      'unitType': unitType.index,
    };
  }

  static SaleItem fromJson(Map<String, dynamic> json) {
    final unitTypeIndex = int.tryParse(json['unitType']?.toString() ?? '') ?? 0;
    final unitType =
        (unitTypeIndex >= 0 && unitTypeIndex < ProductType.values.length)
        ? ProductType.values[unitTypeIndex]
        : ProductType.piece;
    final quantity = (json['quantity'] is num)
        ? (json['quantity'] as num).toDouble()
        : double.tryParse(json['quantity']?.toString() ?? '') ?? 0.0;
    return SaleItem(
      productId: int.tryParse(json['productId']?.toString() ?? '') ?? 0,
      productName: json['productName']?.toString() ?? '',
      quantity: quantity,
      unitPrice: (json['unitPrice'] is num)
          ? (json['unitPrice'] as num).toDouble()
          : double.tryParse(json['unitPrice']?.toString() ?? '') ?? 0.0,
      totalPrice: (json['totalPrice'] is num)
          ? (json['totalPrice'] as num).toDouble()
          : double.tryParse(json['totalPrice']?.toString() ?? '') ?? 0.0,
      unitType: unitType,
    );
  }
}

class StockLog {
  const StockLog({
    required this.productId,
    required this.productName,
    required this.action,
    required this.oldStock,
    required this.newStock,
    required this.createdAt,
  });

  final int productId;
  final String productName;
  final StockAction action;
  final double oldStock;
  final double newStock;
  final DateTime createdAt;

  double get change => newStock - oldStock;
}

class DashboardStats {
  const DashboardStats({
    required this.dailySales,
    required this.monthlySales,
    required this.productCount,
    required this.criticalStockCount,
    required this.topSelling,
    required this.topProfit,
  });

  final double dailySales;
  final double monthlySales;
  final int productCount;
  final int criticalStockCount;
  final List<ProductRank> topSelling;
  final List<ProductRank> topProfit;
}

class ProductRank {
  const ProductRank(this.name, this.value);

  final String name;
  final double value;
}

class MarketRepository {
  MarketRepository({
    required this.products,
    required this.categories,
    required this.sales,
    required this.stockLogs,
  });

  final List<Product> products;
  final List<Category> categories;
  final List<Sale> sales;
  final List<StockLog> stockLogs;

  static MarketRepository seeded() {
    final categories = [
      const Category(1, 'Temel Gida'),
      const Category(2, 'Meyve Sebze'),
      const Category(3, 'Icecek'),
      const Category(4, 'Atistirmalik'),
    ];
    final products = [
      Product(
        id: 1,
        name: 'Ekmek',
        description: 'Gunluk firin ekmegi',
        barcode: '869100000001',
        categoryId: 1,
        categoryName: 'Temel Gida',
        salePrice: 12,
        buyPrice: 8,
        stock: 78,
        minStock: 20,
        type: ProductType.piece,
        isFavorite: true,
      ),
      Product(
        id: 2,
        name: 'Sut 1 L',
        description: 'Tam yagli sut',
        barcode: '869100000002',
        categoryId: 3,
        categoryName: 'Icecek',
        salePrice: 38,
        buyPrice: 29,
        stock: 42,
        minStock: 12,
        type: ProductType.piece,
        isFavorite: true,
      ),
      Product(
        id: 3,
        name: 'Elma',
        description: 'Kg fiyatli meyve',
        barcode: '280000000003',
        categoryId: 2,
        categoryName: 'Meyve Sebze',
        salePrice: 60,
        buyPrice: 36,
        stock: 18.5,
        minStock: 8,
        type: ProductType.kilogram,
        isFavorite: true,
      ),
      Product(
        id: 4,
        name: 'Muz',
        description: 'Kg fiyatli ithal muz',
        barcode: '280000000004',
        categoryId: 2,
        categoryName: 'Meyve Sebze',
        salePrice: 92,
        buyPrice: 65,
        stock: 5.2,
        minStock: 6,
        type: ProductType.kilogram,
      ),
      Product(
        id: 5,
        name: 'Domates',
        description: 'Salkim domates',
        barcode: '280000000005',
        categoryId: 2,
        categoryName: 'Meyve Sebze',
        salePrice: 48,
        buyPrice: 31,
        stock: 21,
        minStock: 7,
        type: ProductType.kilogram,
      ),
      Product(
        id: 6,
        name: 'Cikolata',
        description: 'Sutlu cikolata',
        barcode: '869100000006',
        categoryId: 4,
        categoryName: 'Atistirmalik',
        salePrice: 32,
        buyPrice: 21,
        stock: 9,
        minStock: 10,
        type: ProductType.piece,
      ),
      Product(
        id: 7,
        name: 'Kola 1 L',
        description: 'Gazli icecek',
        barcode: '869100000007',
        categoryId: 3,
        categoryName: 'Icecek',
        salePrice: 45,
        buyPrice: 34,
        stock: 33,
        minStock: 10,
        type: ProductType.piece,
      ),
      Product(
        id: 8,
        name: 'Peynir 500 g',
        description: 'Vakumlu beyaz peynir',
        barcode: '869100000008',
        categoryId: 1,
        categoryName: 'Temel Gida',
        salePrice: 145,
        buyPrice: 108,
        stock: 18,
        minStock: 5,
        type: ProductType.piece,
        isFavorite: true,
      ),
      Product(
        id: 9,
        name: 'Patates',
        description: 'Kg fiyatli patates',
        barcode: '280000000009',
        categoryId: 2,
        categoryName: 'Meyve Sebze',
        salePrice: 28,
        buyPrice: 17,
        stock: 24,
        minStock: 6,
        type: ProductType.kilogram,
      ),
      Product(
        id: 10,
        name: 'Kahve 200 g',
        description: 'Filtre kahve',
        barcode: '869100000010',
        categoryId: 1,
        categoryName: 'Temel Gida',
        salePrice: 119,
        buyPrice: 82,
        stock: 16,
        minStock: 4,
        type: ProductType.piece,
      ),
      Product(
        id: 11,
        name: 'Portakal',
        description: 'Kg fiyatli portakal',
        barcode: '280000000011',
        categoryId: 2,
        categoryName: 'Meyve Sebze',
        salePrice: 42,
        buyPrice: 25,
        stock: 15.5,
        minStock: 5,
        type: ProductType.kilogram,
      ),
      Product(
        id: 12,
        name: 'Yumurta 15li',
        description: 'Gezen tavuk yumurtasi',
        barcode: '869100000012',
        categoryId: 1,
        categoryName: 'Temel Gida',
        salePrice: 92,
        buyPrice: 66,
        stock: 20,
        minStock: 6,
        type: ProductType.piece,
      ),
    ];

    final saleItems = [
      const SaleItem(
        productId: 1,
        productName: 'Ekmek',
        quantity: 2,
        unitPrice: 12,
        totalPrice: 24,
        unitType: ProductType.piece,
      ),
      const SaleItem(
        productId: 3,
        productName: 'Elma',
        quantity: .25,
        unitPrice: 60,
        totalPrice: 15,
        unitType: ProductType.kilogram,
      ),
      const SaleItem(
        productId: 2,
        productName: 'Sut 1 L',
        quantity: 1,
        unitPrice: 38,
        totalPrice: 38,
        unitType: ProductType.piece,
      ),
    ];
    final now = DateTime.now();
    String saleNo(DateTime date, int id) =>
        'FIS-${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}-${id.toString().padLeft(3, '0')}';
    final sales = [
      Sale(
        id: 1,
        saleNumber: saleNo(now.subtract(const Duration(minutes: 42)), 1),
        items: saleItems,
        totalAmount: 77,
        paymentMethod: PaymentMethod.cash,
        createdAt: now.subtract(const Duration(minutes: 42)),
        cashier: 'Market Sahibi',
      ),
      Sale(
        id: 2,
        saleNumber: saleNo(now.subtract(const Duration(hours: 2)), 2),
        items: [
          const SaleItem(
            productId: 7,
            productName: 'Kola 1 L',
            quantity: 2,
            unitPrice: 45,
            totalPrice: 90,
            unitType: ProductType.piece,
          ),
        ],
        totalAmount: 90,
        paymentMethod: PaymentMethod.creditCard,
        createdAt: now.subtract(const Duration(hours: 2)),
        cashier: 'Market Sahibi',
      ),
      Sale(
        id: 3,
        saleNumber: saleNo(now.subtract(const Duration(days: 1, hours: 1)), 3),
        items: [
          const SaleItem(
            productId: 8,
            productName: 'Peynir 500 g',
            quantity: 1,
            unitPrice: 145,
            totalPrice: 145,
            unitType: ProductType.piece,
          ),
          const SaleItem(
            productId: 9,
            productName: 'Patates',
            quantity: 1.75,
            unitPrice: 28,
            totalPrice: 49,
            unitType: ProductType.kilogram,
          ),
        ],
        totalAmount: 194,
        paymentMethod: PaymentMethod.debitCard,
        createdAt: now.subtract(const Duration(days: 1, hours: 1)),
        cashier: 'Market Sahibi',
      ),
      Sale(
        id: 4,
        saleNumber: saleNo(now.subtract(const Duration(days: 2, hours: 4)), 4),
        items: [
          const SaleItem(
            productId: 10,
            productName: 'Kahve 200 g',
            quantity: 2,
            unitPrice: 119,
            totalPrice: 238,
            unitType: ProductType.piece,
          ),
          const SaleItem(
            productId: 11,
            productName: 'Portakal',
            quantity: 0.8,
            unitPrice: 42,
            totalPrice: 33.6,
            unitType: ProductType.kilogram,
          ),
        ],
        totalAmount: 271.6,
        paymentMethod: PaymentMethod.creditCard,
        createdAt: now.subtract(const Duration(days: 2, hours: 4)),
        cashier: 'Market Sahibi',
      ),
      Sale(
        id: 5,
        saleNumber: saleNo(now.subtract(const Duration(days: 3, hours: 2)), 5),
        items: [
          const SaleItem(
            productId: 12,
            productName: 'Yumurta 15li',
            quantity: 1,
            unitPrice: 92,
            totalPrice: 92,
            unitType: ProductType.piece,
          ),
          const SaleItem(
            productId: 4,
            productName: 'Muz',
            quantity: 0.65,
            unitPrice: 92,
            totalPrice: 59.8,
            unitType: ProductType.kilogram,
          ),
        ],
        totalAmount: 151.8,
        paymentMethod: PaymentMethod.cash,
        createdAt: now.subtract(const Duration(days: 3, hours: 2)),
        cashier: 'Market Sahibi',
      ),
      Sale(
        id: 6,
        saleNumber: saleNo(now.subtract(const Duration(days: 5, hours: 3)), 6),
        items: [
          const SaleItem(
            productId: 6,
            productName: 'Cikolata',
            quantity: 4,
            unitPrice: 32,
            totalPrice: 128,
            unitType: ProductType.piece,
          ),
          const SaleItem(
            productId: 5,
            productName: 'Domates',
            quantity: 1.4,
            unitPrice: 48,
            totalPrice: 67.2,
            unitType: ProductType.kilogram,
          ),
        ],
        totalAmount: 195.2,
        paymentMethod: PaymentMethod.creditCard,
        createdAt: now.subtract(const Duration(days: 5, hours: 3)),
        cashier: 'Market Sahibi',
      ),
      Sale(
        id: 7,
        saleNumber: saleNo(now.subtract(const Duration(days: 8, hours: 1)), 7),
        items: [
          const SaleItem(
            productId: 10,
            productName: 'Kahve 200 g',
            quantity: 1,
            unitPrice: 119,
            totalPrice: 119,
            unitType: ProductType.piece,
          ),
          const SaleItem(
            productId: 7,
            productName: 'Kola 1 L',
            quantity: 3,
            unitPrice: 45,
            totalPrice: 135,
            unitType: ProductType.piece,
          ),
        ],
        totalAmount: 254,
        paymentMethod: PaymentMethod.debitCard,
        createdAt: now.subtract(const Duration(days: 8, hours: 1)),
        cashier: 'Market Sahibi',
      ),
      Sale(
        id: 8,
        saleNumber: saleNo(now.subtract(const Duration(days: 13, hours: 4)), 8),
        items: [
          const SaleItem(
            productId: 3,
            productName: 'Elma',
            quantity: 1.6,
            unitPrice: 60,
            totalPrice: 96,
            unitType: ProductType.kilogram,
          ),
          const SaleItem(
            productId: 12,
            productName: 'Yumurta 15li',
            quantity: 2,
            unitPrice: 92,
            totalPrice: 184,
            unitType: ProductType.piece,
          ),
        ],
        totalAmount: 280,
        paymentMethod: PaymentMethod.cash,
        createdAt: now.subtract(const Duration(days: 13, hours: 4)),
        cashier: 'Market Sahibi',
      ),
      Sale(
        id: 9,
        saleNumber: saleNo(now.subtract(const Duration(days: 22, hours: 2)), 9),
        items: [
          const SaleItem(
            productId: 8,
            productName: 'Peynir 500 g',
            quantity: 2,
            unitPrice: 145,
            totalPrice: 290,
            unitType: ProductType.piece,
          ),
          const SaleItem(
            productId: 11,
            productName: 'Portakal',
            quantity: 2.2,
            unitPrice: 42,
            totalPrice: 92.4,
            unitType: ProductType.kilogram,
          ),
        ],
        totalAmount: 382.4,
        paymentMethod: PaymentMethod.creditCard,
        createdAt: now.subtract(const Duration(days: 22, hours: 2)),
        cashier: 'Market Sahibi',
      ),
      Sale(
        id: 10,
        saleNumber: saleNo(
          now.subtract(const Duration(days: 36, hours: 5)),
          10,
        ),
        items: [
          const SaleItem(
            productId: 2,
            productName: 'Sut 1 L',
            quantity: 4,
            unitPrice: 38,
            totalPrice: 152,
            unitType: ProductType.piece,
          ),
          const SaleItem(
            productId: 4,
            productName: 'Muz',
            quantity: 1.2,
            unitPrice: 92,
            totalPrice: 110.4,
            unitType: ProductType.kilogram,
          ),
        ],
        totalAmount: 262.4,
        paymentMethod: PaymentMethod.debitCard,
        createdAt: now.subtract(const Duration(days: 36, hours: 5)),
        cashier: 'Market Sahibi',
      ),
      Sale(
        id: 11,
        saleNumber: saleNo(
          now.subtract(const Duration(days: 68, hours: 2)),
          11,
        ),
        items: [
          const SaleItem(
            productId: 9,
            productName: 'Patates',
            quantity: 4.8,
            unitPrice: 28,
            totalPrice: 134.4,
            unitType: ProductType.kilogram,
          ),
          const SaleItem(
            productId: 1,
            productName: 'Ekmek',
            quantity: 8,
            unitPrice: 12,
            totalPrice: 96,
            unitType: ProductType.piece,
          ),
        ],
        totalAmount: 230.4,
        paymentMethod: PaymentMethod.cash,
        createdAt: now.subtract(const Duration(days: 68, hours: 2)),
        cashier: 'Market Sahibi',
      ),
      Sale(
        id: 12,
        saleNumber: saleNo(
          now.subtract(const Duration(days: 104, hours: 6)),
          12,
        ),
        items: [
          const SaleItem(
            productId: 10,
            productName: 'Kahve 200 g',
            quantity: 2,
            unitPrice: 119,
            totalPrice: 238,
            unitType: ProductType.piece,
          ),
          const SaleItem(
            productId: 6,
            productName: 'Cikolata',
            quantity: 5,
            unitPrice: 32,
            totalPrice: 160,
            unitType: ProductType.piece,
          ),
        ],
        totalAmount: 398,
        paymentMethod: PaymentMethod.creditCard,
        createdAt: now.subtract(const Duration(days: 104, hours: 6)),
        cashier: 'Market Sahibi',
      ),
    ];
    final stockLogs = [
      StockLog(
        productId: 3,
        productName: 'Elma',
        action: StockAction.sale,
        oldStock: 18.75,
        newStock: 18.5,
        createdAt: now.subtract(const Duration(minutes: 42)),
      ),
      StockLog(
        productId: 6,
        productName: 'Cikolata',
        action: StockAction.manualRemove,
        oldStock: 12,
        newStock: 9,
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      StockLog(
        productId: 2,
        productName: 'Sut 1 L',
        action: StockAction.manualAdd,
        oldStock: 30,
        newStock: 42,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];

    return MarketRepository(
      products: products,
      categories: categories,
      sales: sales,
      stockLogs: stockLogs,
    );
  }

  static MarketRepository empty() {
    return MarketRepository(
      products: [],
      categories: [],
      sales: [],
      stockLogs: [],
    );
  }
}

class MarketApiClient {
  MarketApiClient({this.baseUrl = 'http://localhost:8080/api/'})
    : _httpClient = http.Client();

  static const _channel = MethodChannel('market_api');

  String baseUrl;
  final http.Client _httpClient;
  String? _bearerToken;

  Future<dynamic> invoke(
    String method, [
    Map<String, Object?> args = const {},
  ]) async {
    if (kIsWeb) {
      return _invokeHttp(method, args);
    }

    final payload = await _channel.invokeMethod<String>(method, {
      'baseUrl': _nativeBaseUrl,
      ...args,
    });
    if (payload == null || payload.isEmpty || payload == 'null') return null;
    return jsonDecode(payload);
  }

  Future<dynamic> _invokeHttp(String method, Map<String, Object?> args) async {
    return switch (method) {
      'login' => _post('login/', {
        'username': args['username'],
        'password': args['password'] ?? '',
      }, storeToken: true),
      'register' => _post('register/', {
        'username': args['username'],
        'email': args['email'] ?? '',
        'password': args['password'] ?? '',
      }),
      'products' => _get('products/'),
      'categories' => _get('categories/'),
      'dashboard' => _get('dashboard/'),
      'sales' => _get('sales/'),
      'createSale' => _post('sales/', {
        'payment_method': args['paymentMethod'] ?? 'cash',
        'items': args['items'] ?? const [],
      }),
      _ => throw UnsupportedError('Bilinmeyen API metodu: $method'),
    };
  }

  Future<dynamic> _get(String path) async {
    final response = await _httpClient.get(_uri(path), headers: _headers());
    return _decodeResponse(response);
  }

  Future<dynamic> _post(
    String path,
    Map<String, Object?> body, {
    bool storeToken = false,
  }) async {
    final response = await _httpClient.post(
      _uri(path),
      headers: _headers(json: true),
      body: jsonEncode(_withoutNulls(body)),
    );
    final decoded = _decodeResponse(response);
    if (storeToken) {
      final json = decoded is Map<String, dynamic> ? decoded : const {};
      _bearerToken =
          json['token']?.toString() ??
          json['key']?.toString() ??
          json['access']?.toString();
    }
    return decoded;
  }

  dynamic _decodeResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = response.body.trim();
      throw StateError(body.isEmpty ? 'HTTP ${response.statusCode}' : body);
    }
    if (response.body.trim().isEmpty) return null;
    return jsonDecode(response.body);
  }

  Uri _uri(String path) => Uri.parse(_webBaseUrl).resolve(path);

  Map<String, String> _headers({bool json = false}) {
    return {
      if (json) 'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (_bearerToken != null) 'Authorization': 'Bearer $_bearerToken',
    };
  }

  Map<String, Object?> _withoutNulls(Map<String, Object?> value) {
    return {
      for (final entry in value.entries)
        if (entry.value != null) entry.key: entry.value,
    };
  }

  String get _webBaseUrl => baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';

  void setBaseUrl(String url) {
    if (url.isEmpty) return;
    baseUrl = url;
    _bearerToken = null;
  }

  String get _nativeBaseUrl {
    final normalized = _webBaseUrl;
    return normalized
        .replaceFirst('://127.0.0.1:', '://10.0.2.2:')
        .replaceFirst('://localhost:', '://10.0.2.2:');
  }

  Future<bool> ping(
    String path, {
    Duration timeout = const Duration(seconds: 2),
  }) async {
    try {
      final response = await _httpClient.get(_uri(path)).timeout(timeout);
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }
}

class ApiRepository {
  ApiRepository(this.client);

  final MarketApiClient client;

  Future<void> login(String password, {String? username}) async {
    await client.invoke('login', {'password': password, 'username': username});
  }

  Future<void> register({
    required String username,
    required String password,
    String email = '',
  }) async {
    await client.invoke('register', {
      'username': username,
      'password': password,
      'email': email,
    });
  }

  Future<List<Category>> getCategories() async {
    final json = await client.invoke('categories');
    return _asList(json).map(_categoryFromJson).toList();
  }

  Future<List<Product>> getProducts() async {
    final json = await client.invoke('products');
    return _asList(json).map(_productFromJson).toList();
  }

  Future<List<Sale>> getSales() async {
    final json = await client.invoke('sales');
    return _asList(json).map(_saleFromJson).toList();
  }

  Future<DashboardStats?> getDashboard() async {
    final json = await client.invoke('dashboard');
    if (json is! Map<String, dynamic>) return null;
    return DashboardStats(
      dailySales: _doubleValue(json, const [
        'daily_sales',
        'today_total',
        'dailySales',
      ]),
      monthlySales: _doubleValue(json, const [
        'monthly_sales',
        'month_total',
        'monthlySales',
      ]),
      productCount: _intValue(json, const [
        'product_count',
        'productCount',
        'total_products',
      ]),
      criticalStockCount: _intValue(json, const [
        'critical_stock_count',
        'criticalStockCount',
        'low_stock_count',
      ]),
      topSelling: _rankList(json['top_selling'] ?? json['top_products'], const [
        'total_quantity',
        'quantity',
        'value',
      ]),
      topProfit: _rankList(json['top_profit'] ?? json['top_revenue'], const [
        'revenue',
        'profit',
        'value',
        'total',
      ]),
    );
  }

  Future<void> createSale(List<CartLine> lines, PaymentMethod method) async {
    await client.invoke('createSale', {
      'paymentMethod': _paymentApiValue(method),
      'items': lines.map((line) {
        return {
          'productId': line.product.id,
          'quantity': line.product.type == ProductType.kilogram
              ? line.quantity * 1000
              : line.quantity,
          'unitPrice': line.product.salePrice,
          'unitType': line.product.type == ProductType.kilogram
              ? 'weight'
              : 'piece',
        };
      }).toList(),
    });
  }

  static List<dynamic> _asList(dynamic json) {
    if (json is List) return json;
    if (json is Map<String, dynamic>) {
      final value =
          json['results'] ??
          json['items'] ??
          json['data'] ??
          json['sales'] ??
          json['products'] ??
          json['categories'];
      if (value is List) return value;
    }
    return const [];
  }

  static Category _categoryFromJson(dynamic raw) {
    final json = _asMap(raw);
    return Category(
      _intValue(json, const ['id']),
      _stringValue(json, const ['name'], fallback: 'Kategori'),
    );
  }

  static Product _productFromJson(dynamic raw) {
    final json = _asMap(raw);
    final category = _asMap(json['category']);
    final type = _productType(
      _stringValue(json, const ['product_type', 'productType', 'type']),
    );
    final stock = _doubleValue(json, const [
      'stock',
      'stock_quantity',
      'stockQuantity',
    ]);
    return Product(
      id: _intValue(json, const ['id']),
      name: _stringValue(json, const ['name'], fallback: 'Urun'),
      description: _stringValue(json, const ['description']),
      barcode: _stringValue(json, const ['barcode']),
      categoryId: _intValue(json, const [
        'category_id',
        'categoryId',
      ], fallback: _intValue(category, const ['id'])),
      categoryName: _stringValue(json, const [
        'category_name',
        'categoryName',
      ], fallback: _stringValue(category, const ['name'], fallback: 'Genel')),
      salePrice: _doubleValue(json, const ['sale_price', 'salePrice', 'price']),
      buyPrice: _doubleValue(
        json,
        const ['buy_price', 'buyPrice', 'cost'],
        fallback:
            _doubleValue(json, const ['sale_price', 'salePrice', 'price']) *
            .75,
      ),
      stock: type == ProductType.kilogram ? stock / 1000 : stock,
      minStock: type == ProductType.kilogram
          ? _doubleValue(json, const [
                  'min_stock',
                  'minStock',
                  'low_stock_threshold',
                ]) /
                1000
          : _doubleValue(json, const [
              'min_stock',
              'minStock',
              'low_stock_threshold',
            ]),
      type: type,
      isActive: _boolValue(json, const [
        'is_active',
        'isActive',
      ], fallback: true),
      isFavorite: _boolValue(json, const ['is_favorite', 'isFavorite']),
    );
  }

  static Sale _saleFromJson(dynamic raw) {
    final json = _asMap(raw);
    final items = _asList(json['items']).map(_saleItemFromJson).toList();
    final id = _intValue(json, const ['id']);
    return Sale(
      id: id,
      saleNumber: _stringValue(json, const [
        'sale_number',
        'saleNumber',
      ], fallback: 'FIS-${id.toString().padLeft(3, '0')}'),
      items: items,
      totalAmount: _doubleValue(json, const [
        'total_amount',
        'totalAmount',
        'total',
      ]),
      paymentMethod: _paymentMethod(
        _stringValue(json, const ['payment_method', 'paymentMethod']),
      ),
      createdAt: _dateValue(json, const ['created_at', 'createdAt']),
      cashier: _cashierName(json['cashier']),
    );
  }

  static SaleItem _saleItemFromJson(dynamic raw) {
    final json = _asMap(raw);
    final type = _productType(
      _stringValue(json, const ['unit_type', 'unitType', 'product_type']),
    );
    final rawQuantity = _doubleValue(json, const ['quantity']);
    return SaleItem(
      productId: _intValue(json, const ['product_id', 'productId']),
      productName: _stringValue(json, const [
        'product_name',
        'productName',
        'name',
      ], fallback: 'Urun'),
      quantity: type == ProductType.kilogram ? rawQuantity / 1000 : rawQuantity,
      unitPrice: _doubleValue(json, const ['unit_price', 'unitPrice', 'price']),
      totalPrice: _doubleValue(json, const [
        'total_price',
        'totalPrice',
        'line_total',
      ]),
      unitType: type,
    );
  }

  static List<ProductRank> _rankList(dynamic raw, List<String> valueKeys) {
    return _asList(raw).map((item) {
      final json = _asMap(item);
      return ProductRank(
        _stringValue(json, const [
          'product_name',
          'productName',
          'name',
        ], fallback: 'Urun'),
        _doubleValue(json, valueKeys),
      );
    }).toList();
  }

  static Map<String, dynamic> _asMap(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) {
      return raw.map((key, value) => MapEntry(key.toString(), value));
    }
    return const {};
  }

  static String _stringValue(
    Map<String, dynamic> json,
    List<String> keys, {
    String fallback = '',
  }) {
    for (final key in keys) {
      final value = json[key];
      if (value != null) return value.toString();
    }
    return fallback;
  }

  static double _doubleValue(
    Map<String, dynamic> json,
    List<String> keys, {
    double fallback = 0,
  }) {
    for (final key in keys) {
      final value = json[key];
      if (value is num) return value.toDouble();
      if (value is String) {
        return double.tryParse(value.replaceAll(',', '.')) ?? fallback;
      }
    }
    return fallback;
  }

  static int _intValue(
    Map<String, dynamic> json,
    List<String> keys, {
    int fallback = 0,
  }) {
    for (final key in keys) {
      final value = json[key];
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value) ?? fallback;
    }
    return fallback;
  }

  static bool _boolValue(
    Map<String, dynamic> json,
    List<String> keys, {
    bool fallback = false,
  }) {
    for (final key in keys) {
      final value = json[key];
      if (value is bool) return value;
      if (value is num) return value != 0;
      if (value is String) return value == 'true' || value == '1';
    }
    return fallback;
  }

  static DateTime _dateValue(Map<String, dynamic> json, List<String> keys) {
    final value = _stringValue(json, keys);
    return DateTime.tryParse(value)?.toLocal() ?? DateTime.now();
  }

  static ProductType _productType(String value) {
    final normalized = value.toLowerCase();
    return normalized == 'weight' ||
            normalized == 'kilogram' ||
            normalized == 'kilo'
        ? ProductType.kilogram
        : ProductType.piece;
  }

  static PaymentMethod _paymentMethod(String value) {
    return switch (value.toLowerCase()) {
      'credit_card' || 'creditcard' => PaymentMethod.creditCard,
      'debit_card' || 'debitcard' => PaymentMethod.debitCard,
      'mixed' => PaymentMethod.mixed,
      _ => PaymentMethod.cash,
    };
  }

  static String _paymentApiValue(PaymentMethod method) {
    return switch (method) {
      PaymentMethod.cash => 'cash',
      PaymentMethod.creditCard => 'credit_card',
      PaymentMethod.debitCard => 'debit_card',
      PaymentMethod.mixed => 'mixed',
    };
  }

  static String _cashierName(dynamic raw) {
    if (raw is String) return raw;
    final json = _asMap(raw);
    return _stringValue(json, const ['username', 'name'], fallback: 'Kasiyer');
  }
}

class MarketController extends ChangeNotifier {
  MarketController(this.repository, this.apiRepository) {
    _init();
  }

  static const demoUsername = 'kasiyer';
  static const demoPassword = 'kasiyer123';

  final MarketRepository repository;
  final ApiRepository apiRepository;
  final List<CartLine> cart = [];
  ThemeMode themeMode = ThemeMode.dark;
  bool isAuthenticated = false;
  bool isLoading = false;
  String? errorMessage;
  DashboardStats? remoteDashboardStats;
  int selectedIndex = 0;
  String marketName = 'Nova Market';
  String cashierName = 'Market Sahibi';
  String searchQuery = '';

  List<Product> get products => repository.products;
  List<Sale> get sales => repository.sales;
  List<StockLog> get stockLogs => repository.stockLogs;
  List<Product> get activeProducts =>
      products.where((product) => product.isActive).toList();
  List<Product> get criticalProducts =>
      products.where((product) => product.isCritical).toList();
  List<Product> get filteredProducts {
    final query = searchQuery.toLowerCase();
    if (query.isEmpty) return activeProducts;
    return activeProducts.where((product) {
      return product.name.toLowerCase().contains(query) ||
          product.barcode.contains(query) ||
          product.categoryName.toLowerCase().contains(query);
    }).toList();
  }

  double get subtotal => cart.fold(0, (sum, line) => sum + line.total);
  double get vat => subtotal * .10;
  double get grandTotal => subtotal + vat;
  double get totalQuantity => cart.fold(0, (sum, line) => sum + line.quantity);
  List<ProductRank> get revenueTrend => dailyRevenueTrend;

  List<ProductRank> get dailyRevenueTrend {
    final now = DateTime.now();
    return List.generate(7, (index) {
      final day = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: 6 - index));
      final total = sales
          .where(
            (sale) =>
                sale.createdAt.year == day.year &&
                sale.createdAt.month == day.month &&
                sale.createdAt.day == day.day,
          )
          .fold(0.0, (sum, sale) => sum + sale.totalAmount);
      return ProductRank('${day.day}.${day.month}', total);
    });
  }

  List<ProductRank> get weeklyRevenueTrend {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    return List.generate(6, (index) {
      final start = weekStart.subtract(Duration(days: 7 * (5 - index)));
      final end = start.add(const Duration(days: 6));
      return ProductRank(
        '${_shortDate(start)}-${_shortDate(end)}',
        _revenueBetween(start, end),
      );
    });
  }

  List<ProductRank> get monthlyRevenueTrend {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month);
    return List.generate(6, (index) {
      final start = _addMonths(monthStart, -(5 - index));
      final end = _addMonths(start, 1).subtract(const Duration(days: 1));
      return ProductRank(
        '${_two(start.month)}.${start.year}',
        _revenueBetween(start, end),
      );
    });
  }

  double _revenueBetween(DateTime start, DateTime end) {
    final cleanStart = DateTime(start.year, start.month, start.day);
    final cleanEnd = DateTime(end.year, end.month, end.day, 23, 59, 59, 999);
    return sales
        .where(
          (sale) =>
              !sale.createdAt.isBefore(cleanStart) &&
              !sale.createdAt.isAfter(cleanEnd),
        )
        .fold(0.0, (sum, sale) => sum + sale.totalAmount);
  }

  DateTime _addMonths(DateTime value, int months) {
    return DateTime(value.year, value.month + months);
  }

  String _shortDate(DateTime value) =>
      '${_two(value.day)}.${_two(value.month)}';

  DashboardStats get dashboardStats {
    if (remoteDashboardStats != null) return remoteDashboardStats!;
    final now = DateTime.now();
    final todaySales = sales.where(
      (sale) =>
          sale.createdAt.year == now.year &&
          sale.createdAt.month == now.month &&
          sale.createdAt.day == now.day,
    );
    final monthSales = sales.where(
      (sale) =>
          sale.createdAt.year == now.year && sale.createdAt.month == now.month,
    );
    final sellMap = <String, double>{};
    final profitMap = <String, double>{};
    for (final sale in sales) {
      for (final item in sale.items) {
        sellMap[item.productName] =
            (sellMap[item.productName] ?? 0) + item.quantity;
        final matches = products.where(
          (product) => product.id == item.productId,
        );
        final profitPerUnit = matches.isEmpty
            ? 0.0
            : matches.first.profitPerUnit;
        profitMap[item.productName] =
            (profitMap[item.productName] ?? 0) +
            (profitPerUnit * item.quantity);
      }
    }

    return DashboardStats(
      dailySales: todaySales.fold(0, (sum, sale) => sum + sale.totalAmount),
      monthlySales: monthSales.fold(0, (sum, sale) => sum + sale.totalAmount),
      productCount: products.length,
      criticalStockCount: criticalProducts.length,
      topSelling: _rank(sellMap),
      topProfit: _rank(profitMap),
    );
  }

  Future<void> login(String username, String password) async {
    final cleanUsername = username.trim();
    final cleanPassword = password.trim();
    if (cleanUsername.isEmpty || cleanPassword.isEmpty) {
      errorMessage = 'Kullanici adi ve sifre zorunlu.';
      notifyListeners();
      return;
    }

    if (cleanUsername != demoUsername || cleanPassword != demoPassword) {
      errorMessage =
          'Kullanici adi veya sifre hatali. Demo: $demoUsername / $demoPassword';
      notifyListeners();
      return;
    }

    _setLoading(true);
    try {
      isAuthenticated = true;
      cashierName = cleanUsername;
      errorMessage = null;
      try {
        await refreshFromApi(showError: false);
      } catch (_) {
        errorMessage = null;
      }
    } on MissingPluginException {
      isAuthenticated = true;
      cashierName = cleanUsername;
      errorMessage = null;
    } catch (error) {
      isAuthenticated = true;
      cashierName = cleanUsername;
      errorMessage = null;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> register({
    required String username,
    required String password,
    required String passwordAgain,
    String email = '',
  }) async {
    final cleanUsername = username.trim();
    if (cleanUsername.length < 3) {
      errorMessage = 'Kullanici adi en az 3 karakter olmali.';
      notifyListeners();
      return;
    }
    if (password.length < 6) {
      errorMessage = 'Sifre en az 6 karakter olmali.';
      notifyListeners();
      return;
    }
    if (password != passwordAgain) {
      errorMessage = 'Sifreler eslesmiyor.';
      notifyListeners();
      return;
    }

    _setLoading(true);
    try {
      await apiRepository.register(
        username: cleanUsername,
        password: password,
        email: email.trim(),
      );
      await login(cleanUsername, password);
    } catch (error) {
      errorMessage = 'Kayit basarisiz: $error';
    } finally {
      _setLoading(false);
    }
  }

  void logout() {
    isAuthenticated = false;
    errorMessage = null;
    selectedIndex = 0;
    notifyListeners();
  }

  Future<bool> refreshFromApi({bool showError = true}) async {
    var hasRemoteData = false;
    final errors = <Object>[];

    try {
      errorMessage = null;

      final categories = await _tryApi<List<Category>>(
        apiRepository.getCategories,
        errors,
      );
      final products = await _tryApi<List<Product>>(
        apiRepository.getProducts,
        errors,
      );
      final sales = await _tryApi<List<Sale>>(apiRepository.getSales, errors);
      final dashboard = await _tryApi<DashboardStats?>(
        apiRepository.getDashboard,
        errors,
      );

      if (categories != null && categories.isNotEmpty) {
        repository.categories
          ..clear()
          ..addAll(categories);
        hasRemoteData = true;
      }
      if (products != null && products.isNotEmpty) {
        repository.products
          ..clear()
          ..addAll(products);
        hasRemoteData = true;
      }
      if (sales != null) {
        if (sales.isNotEmpty) {
          repository.sales
            ..clear()
            ..addAll(sales);
          _persistSales();
          hasRemoteData = true;
        }
      }
      if (dashboard != null) {
        remoteDashboardStats = dashboard;
        hasRemoteData = true;
      }
    } on MissingPluginException {
      if (showError) {
        errorMessage =
            'Android Retrofit kanali test ortaminda yok; demo veri kullaniliyor.';
      }
    } catch (error) {
      errors.add(error);
    } finally {
      if (showError && !hasRemoteData && errors.isNotEmpty) {
        errorMessage = 'API verisi alinamadi: ${errors.first}';
      }
    }
    return hasRemoteData;
  }

  Future<void> reloadFromApi() async {
    _setLoading(true);
    try {
      await refreshFromApi(showError: false);
    } finally {
      _setLoading(false);
    }
  }

  Future<T?> _tryApi<T>(
    Future<T> Function() request,
    List<Object> errors,
  ) async {
    try {
      return await request();
    } catch (error) {
      errors.add(error);
      return null;
    }
  }

  void toggleTheme() {
    themeMode = themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void updateProfile(String marketName, String cashierName) {
    this.marketName = marketName;
    this.cashierName = cashierName;
    notifyListeners();
  }

  void selectPage(int index) {
    selectedIndex = index;
    notifyListeners();
  }

  void setSearch(String value) {
    searchQuery = value;
    notifyListeners();
  }

  void addByBarcode(String barcode) {
    final matches = products.where(
      (product) => product.barcode == barcode.trim(),
    );
    if (matches.isNotEmpty) addToCart(matches.first);
  }

  void addToCart(Product product, {double quantity = 1}) {
    final existing = cart.where((line) => line.product.id == product.id);
    if (existing.isEmpty) {
      cart.add(CartLine(product: product, quantity: quantity));
    } else {
      existing.first.quantity += quantity;
    }
    notifyListeners();
  }

  void changeLineQuantity(CartLine line, double delta) {
    line.quantity = max(0, line.quantity + delta);
    cart.removeWhere((item) => item.quantity <= 0);
    notifyListeners();
  }

  void setLineQuantity(CartLine line, double quantity) {
    line.quantity = max(0, quantity);
    cart.removeWhere((item) => item.quantity <= 0);
    notifyListeners();
  }

  void removeLine(CartLine line) {
    cart.remove(line);
    notifyListeners();
  }

  void clearCart() {
    cart.clear();
    notifyListeners();
  }

  Future<Sale> completeSale(PaymentMethod method) async {
    final snapshot = List<CartLine>.from(cart);
    _setLoading(true);
    try {
      await apiRepository.createSale(snapshot, method);
    } on MissingPluginException {
      errorMessage =
          'Android Retrofit kanali test ortaminda yok; satis demo olarak kaydedildi.';
    } catch (error) {
      errorMessage = 'Satis APIye gonderilemedi, yerel olarak islendi: $error';
    } finally {
      _setLoading(false);
    }

    final now = DateTime.now();
    final sale = Sale(
      id: sales.length + 1,
      saleNumber:
          'FIS-${now.year}${_two(now.month)}${_two(now.day)}-${(sales.length + 1).toString().padLeft(3, '0')}',
      items: cart.map((line) {
        return SaleItem(
          productId: line.product.id,
          productName: line.product.name,
          quantity: line.quantity,
          unitPrice: line.product.salePrice,
          totalPrice: line.total,
          unitType: line.product.type,
        );
      }).toList(),
      totalAmount: grandTotal,
      paymentMethod: method,
      createdAt: now,
      cashier: cashierName,
    );

    for (final line in cart) {
      final oldStock = line.product.stock;
      line.product.stock = max(0, line.product.stock - line.quantity);
      stockLogs.insert(
        0,
        StockLog(
          productId: line.product.id,
          productName: line.product.name,
          action: StockAction.sale,
          oldStock: oldStock,
          newStock: line.product.stock,
          createdAt: now,
        ),
      );
    }
    sales.insert(0, sale);
    _persistSales();
    cart.clear();
    notifyListeners();
    return sale;
  }

  Future<void> _persistSales() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        repository.sales.map((s) => s.toJson()).toList(),
      );
      await prefs.setString('persisted_sales', encoded);
    } catch (_) {
      // ignore persistence errors
    }
  }

  Future<void> _loadPersistedSales() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final str = prefs.getString('persisted_sales');
      if (str == null || str.isEmpty) return;
      final list = jsonDecode(str) as List<dynamic>;
      final parsed = list.map((e) {
        final map = e is Map
            ? Map<String, dynamic>.from(e)
            : <String, dynamic>{};
        return Sale.fromJson(map);
      }).toList();
      if (parsed.isNotEmpty) {
        repository.sales
          ..clear()
          ..addAll(parsed);
        notifyListeners();
      }
    } catch (_) {
      // ignore
    }
  }

  Future<void> _init() async {
    await _loadApiBaseUrl();
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('api_base_url');
      if (saved == null || saved.isEmpty) {
        await prefs.setString('api_base_url', apiRepository.client.baseUrl);
      }
    } catch (_) {
      // ignore
    }
    await _loadPersistedSales();
    await _autoDetectApiBaseUrl();
    await refreshFromApi(showError: false);
  }

  Future<void> _loadApiBaseUrl() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('api_base_url');
      if (saved != null && saved.isNotEmpty) {
        apiRepository.client.setBaseUrl(saved);
      }
    } catch (_) {
      // ignore
    }
  }

  Future<void> _autoDetectApiBaseUrl() async {
    final client = apiRepository.client;
    final original = client.baseUrl;
    final candidates = <String>[
      original,
      'http://localhost:8080/api/',
      'http://127.0.0.1:8000/api/',
      'http://localhost:8000/api/',
      'http://10.0.2.2:8000/api/',
      'http://10.0.2.2:8080/api/',
    ];

    String? found;
    for (final c in candidates) {
      try {
        client.setBaseUrl(c);
        final ok = await client.ping('categories/');
        if (ok) {
          found = c;
          break;
        }
      } catch (_) {
        // ignore and try next
      }
    }

    if (found != null) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('api_base_url', found);
      } catch (_) {}
      apiRepository.client.setBaseUrl(found);
      errorMessage = null;
      notifyListeners();
    } else {
      apiRepository.client.setBaseUrl(original);
    }
  }

  String get apiBaseUrl => apiRepository.client.baseUrl;

  Future<void> updateApiBaseUrl(String url) async {
    try {
      apiRepository.client.setBaseUrl(url);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('api_base_url', url);
      await refreshFromApi(showError: true);
      notifyListeners();
    } catch (e) {
      errorMessage = 'API url kaydedilemedi: $e';
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  void addProduct(Product product) {
    products.add(product);
    stockLogs.insert(
      0,
      StockLog(
        productId: product.id,
        productName: product.name,
        action: StockAction.manualAdd,
        oldStock: 0,
        newStock: product.stock,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void adjustStock(Product product, double amount) {
    final oldStock = product.stock;
    product.stock = max(0, product.stock + amount);
    stockLogs.insert(
      0,
      StockLog(
        productId: product.id,
        productName: product.name,
        action: amount >= 0 ? StockAction.manualAdd : StockAction.manualRemove,
        oldStock: oldStock,
        newStock: product.stock,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  List<ProductRank> _rank(Map<String, double> values) {
    final ranks = values.entries
        .map((entry) => ProductRank(entry.key, entry.value))
        .toList();
    ranks.sort((a, b) => b.value.compareTo(a.value));
    return ranks.take(5).toList();
  }

  String _two(int value) => value.toString().padLeft(2, '0');
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController(
    text: MarketController.demoUsername,
  );
  final _passwordController = TextEditingController(
    text: MarketController.demoPassword,
  );

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        Icons.point_of_sale,
                        size: 72,
                        color: colors.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Nova Market POS',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tek demo hesapla direkt giris yap',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: colors.secondary),
                      ),
                      const SizedBox(height: 22),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.primaryContainer.withValues(
                            alpha: 0.35,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: colors.primary.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Kullanici adi: kasiyer'),
                              SizedBox(height: 4),
                              Text('Sifre: kasiyer123'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _usernameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.person),
                          labelText: 'Kullanici adi',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.lock),
                          labelText: 'Sifre',
                        ),
                        onSubmitted: (_) => _submit(controller),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: controller.isLoading
                            ? null
                            : () => _submit(controller),
                        icon: controller.isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.login),
                        label: Text(
                          controller.isLoading ? 'Baglaniyor' : 'Giris Yap',
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: controller.isLoading
                            ? null
                            : () {
                                _usernameController.text =
                                    MarketController.demoUsername;
                                _passwordController.text =
                                    MarketController.demoPassword;
                                _submit(controller);
                              },
                        icon: const Icon(Icons.flash_on),
                        label: const Text('Demo Hesapla Gir'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: null,
                        icon: const Icon(Icons.person_add_alt_1),
                        label: const Text('Kayit Ol'),
                      ),
                      if (controller.errorMessage != null) ...[
                        const SizedBox(height: 10),
                        StatusPill(
                          text: controller.errorMessage!,
                          color: Colors.orange,
                        ),
                      ],
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: controller.toggleTheme,
                        icon: Icon(
                          controller.themeMode == ThemeMode.dark
                              ? Icons.light_mode
                              : Icons.dark_mode,
                        ),
                        label: const Text('Tema Degistir'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submit(MarketController controller) {
    controller.login(_usernameController.text, _passwordController.text);
  }
}

class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key});

  static const _pages = [
    DashboardScreen(),
    PosScreen(),
    ProductScreen(),
    StockLogScreen(),
    SalesScreen(),
    ReportsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final compact = MediaQuery.sizeOf(context).width < 780;
    final destinations = [
      const NavigationDestination(
        icon: Icon(Icons.dashboard_outlined),
        selectedIcon: Icon(Icons.dashboard),
        label: 'Panel',
      ),
      const NavigationDestination(
        icon: Icon(Icons.point_of_sale_outlined),
        selectedIcon: Icon(Icons.point_of_sale),
        label: 'POS',
      ),
      const NavigationDestination(
        icon: Icon(Icons.inventory_2_outlined),
        selectedIcon: Icon(Icons.inventory_2),
        label: 'Urunler',
      ),
      const NavigationDestination(
        icon: Icon(Icons.history_outlined),
        selectedIcon: Icon(Icons.history),
        label: 'Stok',
      ),
      const NavigationDestination(
        icon: Icon(Icons.receipt_long_outlined),
        selectedIcon: Icon(Icons.receipt_long),
        label: 'Satislar',
      ),
      const NavigationDestination(
        icon: Icon(Icons.bar_chart_outlined),
        selectedIcon: Icon(Icons.bar_chart),
        label: 'Rapor',
      ),
      const NavigationDestination(
        icon: Icon(Icons.settings_outlined),
        selectedIcon: Icon(Icons.settings),
        label: 'Ayar',
      ),
    ];

    if (compact) {
      return Scaffold(
        body: _pages[controller.selectedIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: controller.selectedIndex,
          onDestinationSelected: controller.selectPage,
          destinations: destinations,
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: controller.selectedIndex,
            onDestinationSelected: controller.selectPage,
            labelType: NavigationRailLabelType.all,
            scrollable: true,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Icon(
                Icons.storefront,
                color: Theme.of(context).colorScheme.primary,
                size: 34,
              ),
            ),
            destinations: destinations.map((item) {
              return NavigationRailDestination(
                icon: item.icon,
                selectedIcon: item.selectedIcon,
                label: Text(item.label),
              );
            }).toList(),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: _pages[controller.selectedIndex]),
        ],
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final stats = controller.dashboardStats;

    return PageFrame(
      title: 'Kontrol Paneli',
      subtitle: 'Bugunun satis ritmi, stok sagligi ve kasa nabzi',
      trailing: HeaderActions(controller: controller),
      child: AdaptiveGrid(
        minWidth: 230,
        children: [
          MetricCard(
            'Gunluk Satis',
            money(stats.dailySales),
            Icons.today,
            Colors.green,
          ),
          MetricCard(
            'Aylik Satis',
            money(stats.monthlySales),
            Icons.calendar_month,
            Colors.orange,
          ),
          MetricCard(
            'Toplam Urun',
            '${stats.productCount}',
            Icons.inventory_2,
            Colors.blue,
          ),
          MetricCard(
            'Kritik Stok',
            '${stats.criticalStockCount}',
            Icons.warning_amber,
            Colors.red,
          ),
          DataCard(
            title: 'Gunluk Gelir Grafigi',
            icon: Icons.trending_up,
            child: RevenueChart(points: controller.dailyRevenueTrend),
          ),
          DataCard(
            title: 'Son Satislar',
            icon: Icons.receipt_long,
            child: RecentSalesList(sales: controller.sales.take(5).toList()),
          ),
          DataCard(
            title: 'En Cok Satan',
            icon: Icons.local_fire_department,
            child: RankList(items: stats.topSelling, suffix: ' birim'),
          ),
          DataCard(
            title: 'En Cok Kazandiran',
            icon: Icons.trending_up,
            child: RankList(items: stats.topProfit, moneyValues: true),
          ),
          DataCard(
            title: 'Kritik Urunler',
            icon: Icons.production_quantity_limits,
            child: ProductMiniList(products: controller.criticalProducts),
          ),
        ],
      ),
    );
  }
}

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final _barcode = TextEditingController();

  @override
  void dispose() {
    _barcode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final wide = MediaQuery.sizeOf(context).width > 980;

    return PageFrame(
      title: 'Hizli POS',
      subtitle: 'Barkod okut, urunu bul, satisi tek akista kapat',
      trailing: HeaderActions(controller: controller),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 6,
                  child: ProductPicker(
                    controller: controller,
                    barcode: _barcode,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(flex: 5, child: CartPanel(controller: controller)),
              ],
            )
          : Column(
              children: [
                ProductPicker(controller: controller, barcode: _barcode),
                const SizedBox(height: 16),
                CartPanel(controller: controller),
              ],
            ),
    );
  }
}

class ProductPicker extends StatelessWidget {
  const ProductPicker({
    super.key,
    required this.controller,
    required this.barcode,
  });

  final MarketController controller;
  final TextEditingController barcode;

  @override
  Widget build(BuildContext context) {
    return DataCard(
      title: 'Urun Bul',
      icon: Icons.qr_code_scanner,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: barcode,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.qr_code),
                    labelText: 'Barkod ara / okut',
                  ),
                  onSubmitted: (value) {
                    controller.addByBarcode(value);
                    barcode.clear();
                  },
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filled(
                tooltip: 'Barkodla ekle',
                onPressed: () {
                  controller.addByBarcode(barcode.text);
                  barcode.clear();
                },
                icon: const Icon(Icons.add_shopping_cart),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              labelText: 'Urun adi, kategori veya barkod',
            ),
            onChanged: controller.setSearch,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: controller.filteredProducts
                .map(
                  (product) => ProductTile(
                    product: product,
                    onTap: () => _addProduct(context, controller, product),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  void _addProduct(
    BuildContext context,
    MarketController controller,
    Product product,
  ) {
    if (product.type == ProductType.piece) {
      controller.addToCart(product);
      return;
    }
    showDialog<void>(
      context: context,
      builder: (_) => WeightDialog(
        product: product,
        onAdd: (quantity) => controller.addToCart(product, quantity: quantity),
      ),
    );
  }
}

class WeightDialog extends StatefulWidget {
  const WeightDialog({super.key, required this.product, required this.onAdd});

  final Product product;
  final ValueChanged<double> onAdd;

  @override
  State<WeightDialog> createState() => _WeightDialogState();
}

class _WeightDialogState extends State<WeightDialog> {
  final _value = TextEditingController(text: '250');
  bool grams = true;

  double get quantity {
    final parsed = double.tryParse(_value.text.replaceAll(',', '.')) ?? 0;
    return grams ? parsed / 1000 : parsed;
  }

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = quantity * widget.product.salePrice;

    return AlertDialog(
      title: Text('${widget.product.name} agirlik'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: true,
                label: Text('Gram'),
                icon: Icon(Icons.scale),
              ),
              ButtonSegment(
                value: false,
                label: Text('Kilogram'),
                icon: Icon(Icons.monitor_weight),
              ),
            ],
            selected: {grams},
            onSelectionChanged: (value) => setState(() => grams = value.first),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _value,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: grams ? 'Gram miktari' : 'Kg miktari',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Text(
            '${grams ? _value.text : quantity.toStringAsFixed(2)} ${grams ? 'g' : 'kg'} x ${money(widget.product.salePrice)}/kg',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            money(total),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: Navigator.of(context).pop,
          child: const Text('Vazgec'),
        ),
        FilledButton(
          onPressed: quantity <= 0
              ? null
              : () {
                  widget.onAdd(quantity);
                  Navigator.of(context).pop();
                },
          child: const Text('Sepete Ekle'),
        ),
      ],
    );
  }
}

class CartPanel extends StatefulWidget {
  const CartPanel({super.key, required this.controller});

  final MarketController controller;

  @override
  State<CartPanel> createState() => _CartPanelState();
}

class _CartPanelState extends State<CartPanel> {
  PaymentMethod method = PaymentMethod.cash;
  final _received = TextEditingController();

  @override
  void dispose() {
    _received.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final received = double.tryParse(_received.text.replaceAll(',', '.')) ?? 0;
    final change = max(0.0, received - controller.grandTotal);

    return DataCard(
      title: 'Sepet',
      icon: Icons.shopping_cart,
      actions: [
        IconButton(
          tooltip: 'Sepeti temizle',
          onPressed: controller.cart.isEmpty ? null : controller.clearCart,
          icon: const Icon(Icons.delete_sweep),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (controller.cart.isEmpty)
            const EmptyState(
              icon: Icons.shopping_cart_outlined,
              text: 'Sepet bos',
            )
          else
            ...controller.cart.map(
              (line) => CartLineTile(controller: controller, line: line),
            ),
          const SizedBox(height: 14),
          TotalRow('Toplam urun', controller.totalQuantity.toStringAsFixed(2)),
          TotalRow('Ara toplam', money(controller.subtotal)),
          TotalRow('KDV (%10)', money(controller.vat)),
          const Divider(height: 22),
          TotalRow('Genel toplam', money(controller.grandTotal), strong: true),
          const SizedBox(height: 12),
          DropdownButtonFormField<PaymentMethod>(
            initialValue: method,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.payments),
              labelText: 'Odeme turu',
            ),
            items: PaymentMethod.values
                .map(
                  (item) => DropdownMenuItem(
                    value: item,
                    child: Text(paymentText(item)),
                  ),
                )
                .toList(),
            onChanged: (value) =>
                setState(() => method = value ?? PaymentMethod.cash),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _received,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.price_change),
              labelText: 'Alinan para',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          TotalRow('Para ustu', money(change), strong: true),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: controller.cart.isEmpty || controller.isLoading
                ? null
                : () async {
                    final sale = await controller.completeSale(method);
                    if (!context.mounted) return;
                    _received.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${sale.saleNumber} tamamlandi')),
                    );
                  },
            icon: const Icon(Icons.check_circle),
            label: const Text('Satisi Tamamla'),
          ),
        ],
      ),
    );
  }
}

class CartLineTile extends StatelessWidget {
  const CartLineTile({super.key, required this.controller, required this.line});

  final MarketController controller;
  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final step = line.product.type == ProductType.piece ? 1.0 : .05;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.product.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${line.quantityLabel} x ${money(line.product.salePrice)}${line.product.type == ProductType.kilogram ? '/kg' : ''}',
                ),
              ],
            ),
          ),
          IconButton.outlined(
            tooltip: 'Azalt',
            onPressed: () => controller.changeLineQuantity(line, -step),
            icon: const Icon(Icons.remove),
          ),
          SizedBox(
            width: 66,
            child: Center(
              child: Text(
                line.quantityLabel,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          ),
          IconButton.outlined(
            tooltip: 'Artir',
            onPressed: () => controller.changeLineQuantity(line, step),
            icon: const Icon(Icons.add),
          ),
          SizedBox(
            width: 88,
            child: Text(
              money(line.total),
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          IconButton(
            tooltip: 'Cikar',
            onPressed: () => controller.removeLine(line),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}

class ProductScreen extends StatelessWidget {
  const ProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);

    return PageFrame(
      title: 'Urun Yonetimi',
      subtitle: 'Adetli ve kiloluk urunler, fiyatlar, barkodlar ve stok durumu',
      trailing: FilledButton.icon(
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => ProductFormDialog(controller: controller),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Urun Ekle'),
      ),
      child: DataCard(
        title: 'Urun Listesi',
        icon: Icons.inventory_2,
        child: Column(
          children: controller.products
              .map(
                (product) =>
                    ProductRow(product: product, controller: controller),
              )
              .toList(),
        ),
      ),
    );
  }
}

class ProductFormDialog extends StatefulWidget {
  const ProductFormDialog({super.key, required this.controller});

  final MarketController controller;

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  final name = TextEditingController();
  final description = TextEditingController();
  final barcode = TextEditingController();
  final salePrice = TextEditingController();
  final buyPrice = TextEditingController();
  final stock = TextEditingController();
  final minStock = TextEditingController();
  ProductType type = ProductType.piece;
  Category? category;

  @override
  void initState() {
    super.initState();
    category = widget.controller.repository.categories.first;
  }

  @override
  void dispose() {
    name.dispose();
    description.dispose();
    barcode.dispose();
    salePrice.dispose();
    buyPrice.dispose();
    stock.dispose();
    minStock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Yeni Urun'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 520,
          child: Column(
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Urun adi'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: description,
                decoration: const InputDecoration(labelText: 'Aciklama'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: barcode,
                decoration: const InputDecoration(labelText: 'Barkod'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<Category>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: widget.controller.repository.categories
                    .map(
                      (item) =>
                          DropdownMenuItem(value: item, child: Text(item.name)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => category = value),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: salePrice,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Satis fiyati',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: buyPrice,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Alis fiyati',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: stock,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Stok miktari',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: minStock,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Minimum stok',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<ProductType>(
                initialValue: type,
                decoration: const InputDecoration(labelText: 'Urun tipi'),
                items: const [
                  DropdownMenuItem(
                    value: ProductType.piece,
                    child: Text('Adet'),
                  ),
                  DropdownMenuItem(
                    value: ProductType.kilogram,
                    child: Text('Kilo'),
                  ),
                ],
                onChanged: (value) =>
                    setState(() => type = value ?? ProductType.piece),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: Navigator.of(context).pop,
          child: const Text('Vazgec'),
        ),
        FilledButton(onPressed: _save, child: const Text('Kaydet')),
      ],
    );
  }

  void _save() {
    final selected = category ?? widget.controller.repository.categories.first;
    widget.controller.addProduct(
      Product(
        id: widget.controller.products.length + 1,
        name: name.text.trim().isEmpty ? 'Yeni Urun' : name.text.trim(),
        description: description.text.trim(),
        barcode: barcode.text.trim().isEmpty
            ? DateTime.now().millisecondsSinceEpoch.toString()
            : barcode.text.trim(),
        categoryId: selected.id,
        categoryName: selected.name,
        salePrice: parseMoney(salePrice.text),
        buyPrice: parseMoney(buyPrice.text),
        stock: parseMoney(stock.text),
        minStock: parseMoney(minStock.text),
        type: type,
      ),
    );
    Navigator.of(context).pop();
  }
}

class ProductRow extends StatelessWidget {
  const ProductRow({
    super.key,
    required this.product,
    required this.controller,
  });

  final Product product;
  final MarketController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor.withValues(alpha: .4),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text('${product.barcode} | ${product.categoryName}'),
              ],
            ),
          ),
          Expanded(
            child: Text(
              product.type == ProductType.piece ? 'Adetli' : 'Kiloluk',
            ),
          ),
          Expanded(child: Text(money(product.salePrice))),
          Expanded(
            child: Text(
              '${product.stock.toStringAsFixed(product.type == ProductType.piece ? 0 : 2)} ${product.unitLabel}',
            ),
          ),
          StatusPill(
            text: product.isActive ? 'Aktif' : 'Pasif',
            color: product.isActive ? Colors.green : Colors.grey,
          ),
          const SizedBox(width: 8),
          IconButton.outlined(
            tooltip: 'Stok ekle',
            onPressed: () => controller.adjustStock(
              product,
              product.type == ProductType.piece ? 1 : 1,
            ),
            icon: const Icon(Icons.add),
          ),
          IconButton.outlined(
            tooltip: 'Stok dusur',
            onPressed: () => controller.adjustStock(
              product,
              product.type == ProductType.piece ? -1 : -1,
            ),
            icon: const Icon(Icons.remove),
          ),
        ],
      ),
    );
  }
}

class StockLogScreen extends StatelessWidget {
  const StockLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);

    return PageFrame(
      title: 'Stok Gecmisi',
      subtitle: 'Satis, manuel ekleme ve manuel dusurme hareketleri',
      trailing: HeaderActions(controller: controller),
      child: DataCard(
        title: 'Hareket Kayitlari',
        icon: Icons.history,
        child: Column(
          children: [
            FilterStrip(
              labels: const ['Bugun', 'Urun', 'Islem turu', 'Tarih araligi'],
            ),
            const SizedBox(height: 8),
            ...controller.stockLogs.map((log) => StockLogRow(log: log)),
          ],
        ),
      ),
    );
  }
}

class SalesScreen extends StatelessWidget {
  const SalesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);

    return PageFrame(
      title: 'Satis Gecmisi',
      subtitle: 'Fisler, odeme tipleri ve satis detaylari',
      trailing: HeaderActions(controller: controller),
      child: DataCard(
        title: 'Satis Kayitlari',
        icon: Icons.receipt_long,
        child: Column(
          children: [
            FilterStrip(
              labels: const ['Gunluk', 'Haftalik', 'Aylik', 'Tarih araligi'],
            ),
            const SizedBox(height: 8),
            ...controller.sales.map((sale) => SaleRow(sale: sale)),
          ],
        ),
      ),
    );
  }
}

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final stats = controller.dashboardStats;

    return PageFrame(
      title: 'Raporlar',
      subtitle: 'Gunluk, haftalik, aylik performans ve kar analizi',
      trailing: HeaderActions(controller: controller),
      child: AdaptiveGrid(
        minWidth: 280,
        children: [
          DataCard(
            title: 'Gunluk Gelir Grafigi',
            icon: Icons.show_chart,
            child: RevenueChart(points: controller.dailyRevenueTrend),
          ),
          DataCard(
            title: 'Haftalik Gelir',
            icon: Icons.stacked_bar_chart,
            child: RevenueChart(points: controller.weeklyRevenueTrend),
          ),
          DataCard(
            title: 'Aylik Gelir',
            icon: Icons.area_chart,
            child: RevenueChart(points: controller.monthlyRevenueTrend),
          ),
          DataCard(
            title: 'En Cok Satan Urunler',
            icon: Icons.local_fire_department,
            child: RankList(items: stats.topSelling, suffix: ' birim'),
          ),
          DataCard(
            title: 'En Karli Urunler',
            icon: Icons.payments,
            child: RankList(items: stats.topProfit, moneyValues: true),
          ),
          DataCard(
            title: 'Dis Aktarim',
            icon: Icons.file_download,
            child: ExportActions(),
          ),
        ],
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _marketController;
  late TextEditingController _cashierController;
  late TextEditingController _apiController;
  bool _inited = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_inited) return;
    final controller = AppScope.of(context);
    _marketController = TextEditingController(text: controller.marketName);
    _cashierController = TextEditingController(text: controller.cashierName);
    _apiController = TextEditingController(text: controller.apiBaseUrl);
    _inited = true;
  }

  @override
  void dispose() {
    _marketController.dispose();
    _cashierController.dispose();
    _apiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);

    return PageFrame(
      title: 'Ayarlar',
      subtitle: 'Profil, market bilgileri, yedekleme ve tema',
      trailing: HeaderActions(controller: controller),
      child: AdaptiveGrid(
        minWidth: 320,
        children: [
          DataCard(
            title: 'Market Profili',
            icon: Icons.store,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _marketController,
                  decoration: const InputDecoration(labelText: 'Market adi'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _cashierController,
                  decoration: const InputDecoration(labelText: 'Kasiyer'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    controller.updateProfile(
                      _marketController.text,
                      _cashierController.text,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Profil kaydedildi')),
                    );
                  },
                  icon: const Icon(Icons.save),
                  label: const Text('Profili Kaydet'),
                ),
              ],
            ),
          ),
          DataCard(
            title: 'API Ayarlari',
            icon: Icons.network_wifi,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _apiController,
                  decoration: const InputDecoration(
                    labelText: 'API Base URL',
                    helperText: 'Or: http://192.168.1.10:8000/api/',
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () async {
                    final url = _apiController.text.trim();
                    await controller.updateApiBaseUrl(url);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          controller.errorMessage ??
                              'API url kaydedildi, veriler yenileniyor...',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.save),
                  label: const Text('Kaydet ve Yenile'),
                ),
              ],
            ),
          ),
          DataCard(
            title: 'Tema',
            icon: Icons.palette,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile.adaptive(
                  value: controller.themeMode == ThemeMode.dark,
                  onChanged: (_) => controller.toggleTheme(),
                  title: const Text('Dark Mode'),
                  secondary: const Icon(Icons.dark_mode),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: controller.toggleTheme,
                  icon: const Icon(Icons.bolt),
                  label: const Text('Temayi Degistir'),
                ),
              ],
            ),
          ),
          DataCard(
            title: 'Ekstra Moduller',
            icon: Icons.extension,
            child: Column(
              children: const [
                FeatureLine(
                  icon: Icons.backup,
                  title: 'Otomatik yedekleme',
                  status: 'Hazir',
                ),
                FeatureLine(
                  icon: Icons.picture_as_pdf,
                  title: 'PDF rapor',
                  status: 'Baglanti noktasi',
                ),
                FeatureLine(
                  icon: Icons.table_view,
                  title: 'Excel disa aktarim',
                  status: 'Baglanti noktasi',
                ),
                FeatureLine(
                  icon: Icons.print,
                  title: 'Fis yazdirma',
                  status: 'Baglanti noktasi',
                ),
                FeatureLine(
                  icon: Icons.qr_code_scanner,
                  title: 'Kamera barkod okutma',
                  status: 'Baglanti noktasi',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                      ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
            if (controller.isLoading) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
            if (controller.errorMessage != null) ...[
              const SizedBox(height: 12),
              StatusPill(text: controller.errorMessage!, color: Colors.orange),
            ],
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }
}

class HeaderActions extends StatelessWidget {
  const HeaderActions({super.key, required this.controller});

  final MarketController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.filledTonal(
          tooltip: 'Tema degistir',
          onPressed: controller.toggleTheme,
          icon: Icon(
            controller.themeMode == ThemeMode.dark
                ? Icons.light_mode
                : Icons.dark_mode,
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          tooltip: 'API verisini yenile',
          onPressed: controller.isLoading ? null : controller.reloadFromApi,
          icon: const Icon(Icons.sync),
        ),
        const SizedBox(width: 8),
        IconButton.outlined(
          tooltip: 'Cikis',
          onPressed: controller.logout,
          icon: const Icon(Icons.logout),
        ),
      ],
    );
  }
}

class AdaptiveGrid extends StatelessWidget {
  const AdaptiveGrid({super.key, required this.children, this.minWidth = 260});

  final List<Widget> children;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = max(1, constraints.maxWidth ~/ minWidth);
        final spacing = 12.0;
        final width = count == 1
            ? constraints.maxWidth
            : (constraints.maxWidth - (spacing * (count - 1))) / count;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: children
              .map((child) => SizedBox(width: width, child: child))
              .toList(),
        );
      },
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard(this.title, this.value, this.icon, this.color, {super.key});

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 34),
            Text(value, style: Theme.of(context).textTheme.headlineMedium),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}

class DataCard extends StatelessWidget {
  const DataCard({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.actions = const [],
  });

  final String title;
  final IconData icon;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                ...actions,
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class ProductTile extends StatelessWidget {
  const ProductTile({super.key, required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 158,
      height: 118,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.all(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(
              product.type == ProductType.piece
                  ? Icons.shopping_bag
                  : Icons.scale,
              size: 24,
            ),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              '${money(product.salePrice)} ${product.type == ProductType.kilogram ? '/kg' : ''}',
            ),
          ],
        ),
      ),
    );
  }
}

class RecentSalesList extends StatelessWidget {
  const RecentSalesList({super.key, required this.sales});

  final List<Sale> sales;

  @override
  Widget build(BuildContext context) {
    if (sales.isEmpty) {
      return const EmptyState(icon: Icons.receipt, text: 'Satis kaydi yok');
    }
    return Column(
      children: sales
          .map((sale) => SaleRow(sale: sale, compact: true))
          .toList(),
    );
  }
}

class RankList extends StatelessWidget {
  const RankList({
    super.key,
    required this.items,
    this.suffix = '',
    this.moneyValues = false,
  });

  final List<ProductRank> items;
  final String suffix;
  final bool moneyValues;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const EmptyState(
        icon: Icons.bar_chart,
        text: 'Rapor icin veri bekleniyor',
      );
    }
    return Column(
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  item.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                moneyValues
                    ? money(item.value)
                    : '${item.value.toStringAsFixed(2)}$suffix',
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class ProductMiniList extends StatelessWidget {
  const ProductMiniList({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const EmptyState(icon: Icons.verified, text: 'Kritik stok yok');
    }
    return Column(
      children: products.map((product) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  product.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              StatusPill(
                text:
                    '${product.stock.toStringAsFixed(1)} ${product.unitLabel}',
                color: Colors.red,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class StockLogRow extends StatelessWidget {
  const StockLogRow({super.key, required this.log});

  final StockLog log;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(stockIcon(log.action), color: stockColor(log.action)),
      title: Text(
        log.productName,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      subtitle: Text(
        '${dateText(log.createdAt)} | ${stockActionText(log.action)}',
      ),
      trailing: Text(
        '${log.oldStock.toStringAsFixed(2)} -> ${log.newStock.toStringAsFixed(2)}',
      ),
    );
  }
}

class SaleRow extends StatelessWidget {
  const SaleRow({super.key, required this.sale, this.compact = false});

  final Sale sale;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.receipt_long),
      title: Text(
        sale.saleNumber,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      subtitle: Text(
        '${dateText(sale.createdAt)} | ${paymentText(sale.paymentMethod)} | ${sale.cashier}',
      ),
      trailing: Text(
        money(sale.totalAmount),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      onTap: compact
          ? null
          : () => showDialog<void>(
              context: context,
              builder: (_) => SaleDetailDialog(sale: sale),
            ),
    );
  }
}

class SaleDetailDialog extends StatelessWidget {
  const SaleDetailDialog({super.key, required this.sale});

  final Sale sale;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(sale.saleNumber),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...sale.items.map(
              (item) => TotalRow(
                '${item.productName} x ${quantityText(item.quantity, item.unitType)}',
                money(item.totalPrice),
              ),
            ),
            const Divider(),
            TotalRow('Odeme', paymentText(sale.paymentMethod)),
            TotalRow('Kasiyer', sale.cashier),
            TotalRow('Toplam', money(sale.totalAmount), strong: true),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: Navigator.of(context).pop,
          child: const Text('Kapat'),
        ),
      ],
    );
  }
}

class FilterStrip extends StatelessWidget {
  const FilterStrip({super.key, required this.labels});

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: labels
          .map(
            (label) => ActionChip(
              label: Text(label),
              avatar: const Icon(Icons.filter_alt, size: 18),
              onPressed: () {},
            ),
          )
          .toList(),
    );
  }
}

class MiniBars extends StatelessWidget {
  const MiniBars({super.key, required this.values, required this.color});

  final List<double> values;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final maxValue = values.reduce(max);
    return SizedBox(
      height: 132,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: values.map((value) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FractionallySizedBox(
                heightFactor: value / maxValue,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .78),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class RevenueChart extends StatelessWidget {
  const RevenueChart({super.key, required this.points});

  final List<ProductRank> points;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final total = points.fold(0.0, (sum, point) => sum + point.value);
    final average = points.isEmpty ? 0.0 : total / points.length;
    final best = points.isEmpty
        ? const ProductRank('-', 0)
        : points.reduce((a, b) => a.value >= b.value ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            StatChip(
              label: 'Toplam',
              value: money(total),
              color: colors.primary,
            ),
            StatChip(
              label: 'Ortalama',
              value: money(average),
              color: colors.secondary,
            ),
            StatChip(
              label: 'Zirve',
              value: '${best.name} / ${money(best.value)}',
              color: Colors.green,
            ),
          ],
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final chart = SizedBox(
              height: 188,
              child: CustomPaint(
                painter: RevenueChartPainter(
                  points: points,
                  primary: colors.primary,
                  secondary: colors.secondary,
                  grid: colors.outlineVariant,
                  labelColor: colors.onSurfaceVariant,
                ),
              ),
            );
            final list = RevenuePointList(points: points);
            if (constraints.maxWidth < 460) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [chart, const SizedBox(height: 10), list],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: chart),
                const SizedBox(width: 12),
                SizedBox(width: 150, child: list),
              ],
            );
          },
        ),
      ],
    );
  }
}

class RevenuePointList extends StatelessWidget {
  const RevenuePointList({super.key, required this.points});

  final List<ProductRank> points;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: points
          .map(
            (point) => Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest.withValues(alpha: .42),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      point.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                  Text(
                    money(point.value),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: colors.primary,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class StatChip extends StatelessWidget {
  const StatChip({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: .32)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelSmall),
            Text(
              value,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RevenueChartPainter extends CustomPainter {
  RevenueChartPainter({
    required this.points,
    required this.primary,
    required this.secondary,
    required this.grid,
    required this.labelColor,
  });

  final List<ProductRank> points;
  final Color primary;
  final Color secondary;
  final Color grid;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    final chart = Rect.fromLTWH(8, 8, size.width - 16, size.height - 32);
    final gridPaint = Paint()
      ..color = grid.withValues(alpha: .55)
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = chart.top + chart.height * i / 4;
      canvas.drawLine(Offset(chart.left, y), Offset(chart.right, y), gridPaint);
    }
    if (points.isEmpty) return;

    final maxValue = points.fold(
      1.0,
      (current, point) => max(current, point.value),
    );
    final offsets = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? chart.center.dx
          : chart.left + chart.width * i / (points.length - 1);
      final y = chart.bottom - (points[i].value / maxValue) * chart.height;
      offsets.add(Offset(x, y));
    }

    final area = Path()..moveTo(offsets.first.dx, chart.bottom);
    for (final offset in offsets) {
      area.lineTo(offset.dx, offset.dy);
    }
    area.lineTo(offsets.last.dx, chart.bottom);
    area.close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            primary.withValues(alpha: .34),
            secondary.withValues(alpha: .04),
          ],
        ).createShader(chart),
    );

    final line = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (var i = 1; i < offsets.length; i++) {
      final previous = offsets[i - 1];
      final current = offsets[i];
      final controlX = (previous.dx + current.dx) / 2;
      line.cubicTo(
        controlX,
        previous.dy,
        controlX,
        current.dy,
        current.dx,
        current.dy,
      );
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = primary
        ..strokeWidth = 3.4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    for (var i = 0; i < offsets.length; i++) {
      canvas.drawCircle(offsets[i], 4.5, Paint()..color = secondary);
      canvas.drawCircle(
        offsets[i],
        7,
        Paint()
          ..color = primary.withValues(alpha: .13)
          ..style = PaintingStyle.fill,
      );
      final painter = TextPainter(
        text: TextSpan(
          text: points[i].name,
          style: TextStyle(
            color: labelColor,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 44);
      painter.paint(
        canvas,
        Offset(offsets[i].dx - painter.width / 2, chart.bottom + 8),
      );
    }
  }

  @override
  bool shouldRepaint(covariant RevenueChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.primary != primary ||
        oldDelegate.secondary != secondary;
  }
}

class ExportActions extends StatelessWidget {
  const ExportActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: () => _show(
            context,
            'Excel aktarim icin dosya hazirlama noktasi acildi.',
          ),
          icon: const Icon(Icons.table_view),
          label: const Text('Excel Disa Aktar'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _show(
            context,
            'PDF rapor modulu aktif: web tarafinda indirme hazir.',
          ),
          icon: const Icon(Icons.picture_as_pdf),
          label: const Text('PDF Rapor Olustur'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _show(context, 'Fis yazdirma akisi hazirlandi.'),
          icon: const Icon(Icons.print),
          label: const Text('Fis Yazdir'),
        ),
      ],
    );
  }

  void _show(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class FeatureLine extends StatelessWidget {
  const FeatureLine({
    super.key,
    required this.icon,
    required this.title,
    required this.status,
  });

  final IconData icon;
  final String title;
  final String status;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(title),
      trailing: StatusPill(
        text: status,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class TotalRow extends StatelessWidget {
  const TotalRow(this.label, this.value, {super.key, this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong
        ? Theme.of(context).textTheme.titleLarge
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: .32)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 8),
          Text(text, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

double parseMoney(String value) =>
    double.tryParse(value.replaceAll(',', '.')) ?? 0;

String money(double value) => '${value.toStringAsFixed(2)} TL';

String dateText(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

String paymentText(PaymentMethod method) {
  return switch (method) {
    PaymentMethod.cash => 'Nakit',
    PaymentMethod.creditCard => 'Kredi Karti',
    PaymentMethod.debitCard => 'Banka Karti',
    PaymentMethod.mixed => 'Karma Odeme',
  };
}

String stockActionText(StockAction action) {
  return switch (action) {
    StockAction.sale => 'Satis',
    StockAction.manualAdd => 'Manuel ekleme',
    StockAction.manualRemove => 'Manuel dusurme',
  };
}

IconData stockIcon(StockAction action) {
  return switch (action) {
    StockAction.sale => Icons.point_of_sale,
    StockAction.manualAdd => Icons.add_circle,
    StockAction.manualRemove => Icons.remove_circle,
  };
}

Color stockColor(StockAction action) {
  return switch (action) {
    StockAction.sale => Colors.orange,
    StockAction.manualAdd => Colors.green,
    StockAction.manualRemove => Colors.red,
  };
}

String quantityText(double quantity, ProductType type) {
  if (type == ProductType.kilogram && quantity < 1) {
    return '${(quantity * 1000).round()} g';
  }
  return type == ProductType.kilogram
      ? '${quantity.toStringAsFixed(2)} kg'
      : '${quantity.toStringAsFixed(0)} adet';
}
