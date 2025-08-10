// lib/core/constants/api_constants.dart
class ApiConstants {
  static const String baseUrl = 'https://fakestoreapi.com';

  // Endpoints
  static const String products = '/products';
  static const String categories = '/products/categories';
  static const String users = '/users';
  static const String login = '/auth/login';
  static const String carts = '/carts';

  // Timeout
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Headers
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}