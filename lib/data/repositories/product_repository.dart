// lib/data/repositories/product_repository.dart
import 'dart:convert';
import '../models/product.dart';
import 'package:miniecommerceapp/data/services/api_services.dart';
import '../../core/constants/api_constants.dart';

class ProductRepository {
  final ApiService _apiService = ApiService();

  Future<List<Product>> getAllProducts() async {
    try {
      final response = await _apiService.get(ApiConstants.products);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching products: $e');
    }
  }

  Future<Product> getProductById(int id) async {
    try {
      final response = await _apiService.get('${ApiConstants.products}/$id');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return Product.fromJson(data);
      } else {
        throw Exception('Failed to load product: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching product: $e');
    }
  }

  Future<List<Product>> getProductsByCategory(String category) async {
    try {
      final response = await _apiService.get('${ApiConstants.products}/category/$category');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load products by category: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching products by category: $e');
    }
  }

  Future<List<String>> getCategories() async {
    try {
      final response = await _apiService.get(ApiConstants.categories);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<String>();
      } else {
        throw Exception('Failed to load categories: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching categories: $e');
    }
  }

  List<Product> searchProducts(List<Product> products, String query) {
    if (query.isEmpty) return products;

    return products.where((product) {
      return product.title.toLowerCase().contains(query.toLowerCase()) ||
          product.description.toLowerCase().contains(query.toLowerCase()) ||
          product.category.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  List<Product> sortProducts(List<Product> products, String sortBy) {
    switch (sortBy) {
      case 'price_low_to_high':
        products.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_high_to_low':
        products.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'name_a_to_z':
        products.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'name_z_to_a':
        products.sort((a, b) => b.title.compareTo(a.title));
        break;
      case 'rating':
        products.sort((a, b) => b.rating.rate.compareTo(a.rating.rate));
        break;
      default:
      // No sorting
        break;
    }
    return products;
  }
}