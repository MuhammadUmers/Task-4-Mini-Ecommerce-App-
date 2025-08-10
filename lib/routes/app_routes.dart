// lib/routes/app_routes.dart
import 'package:flutter/material.dart';
import '../presentations/screen/auth/login_screen.dart';
import '../presentations/screen/home/home_screen.dart';
import '../presentations/screen/home/productdetail_screen.dart';
import '../presentations/screen/carts/cart_screen.dart';
import '../presentations/screen/carts/checkout_screen.dart';
import '../presentations/screen/orders/order_history_screen.dart';
import '../data/models/product.dart';

class AppRoutes {
  static const String login = '/login';
  static const String home = '/home';
  static const String productDetail = '/product-detail';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orderHistory = '/order-history';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(
          builder: (_) => LoginScreen(),
          settings: settings,
        );

      case home:
        return MaterialPageRoute(
          builder: (_) => HomeScreen(),
          settings: settings,
        );

      case productDetail:
        final product = settings.arguments as Product;
        return MaterialPageRoute(
          builder: (_) => ProductDetailScreen(product: product),
          settings: settings,
        );

      case cart:
        return MaterialPageRoute(
          builder: (_) => CartScreen(),
          settings: settings,
        );

      case checkout:
        return MaterialPageRoute(
          builder: (_) => CheckoutScreen(),
          settings: settings,
        );

      case orderHistory:
        return MaterialPageRoute(
          builder: (_) => OrderHistoryScreen(),
          settings: settings,
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }

  static Future<void> navigateToLogin(BuildContext context) async {
    await Navigator.of(context).pushNamedAndRemoveUntil(
      login,
          (route) => false,
    );
  }

  static Future<void> navigateToHome(BuildContext context) async {
    await Navigator.of(context).pushNamedAndRemoveUntil(
      home,
          (route) => false,
    );
  }

  static Future<void> navigateToProductDetail(BuildContext context, Product product) async {
    await Navigator.of(context).pushNamed(
      productDetail,
      arguments: product,
    );
  }

  static Future<void> navigateToCart(BuildContext context) async {
    await Navigator.of(context).pushNamed(cart);
  }

  static Future<void> navigateToCheckout(BuildContext context) async {
    await Navigator.of(context).pushNamed(checkout);
  }

  static Future<void> navigateToOrderHistory(BuildContext context) async {
    await Navigator.of(context).pushNamed(orderHistory);
  }
}