// lib/core/constants/app_constants.dart
class AppConstants {
  // App Info
  static const String appName = 'Mini Ecommerce';
  static const String appVersion = '1.0.0';

  // Storage Keys
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyUsername = 'username';
  static const String keyUserId = 'user_id';
  static const String keyCartItems = 'cart_items';
  static const String keyOrderHistory = 'order_history';

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 8.0;

  // Product Categories
  static const List<String> categories = [
    'All',
    'electronics',
    'jewelery',
    'men\'s clothing',
    'women\'s clothing',
  ];

  // Order Status
  static const String orderStatusPending = 'Pending';
  static const String orderStatusProcessing = 'Processing';
  static const String orderStatusShipped = 'Shipped';
  static const String orderStatusDelivered = 'Delivered';
  static const String orderStatusCancelled = 'Cancelled';
}