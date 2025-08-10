// lib/presentation/providers/product_provider.dart
import 'package:flutter/foundation.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';

class ProductProvider with ChangeNotifier {
  final ProductRepository _productRepository = ProductRepository();

  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  List<String> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _selectedCategory = 'All';
  String _searchQuery = '';
  String _sortBy = 'default';

  // Getters
  List<Product> get products => List.unmodifiable(_filteredProducts);
  List<Product> get allProducts => List.unmodifiable(_products);
  List<String> get categories => List.unmodifiable(_categories);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  String get sortBy => _sortBy;

  // Load all products
  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _productRepository.getAllProducts();
      _applyFiltersAndSort();
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error loading products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load categories
  Future<void> loadCategories() async {
    try {
      final apiCategories = await _productRepository.getCategories();
      _categories = ['All', ...apiCategories];
    } catch (e) {
      _categories = ['All', 'electronics', 'jewelery', 'men\'s clothing', 'women\'s clothing'];
      debugPrint('Error loading categories, using default: $e');
    }
    notifyListeners();
  }

  // Get product by ID
  Future<Product?> getProductById(int id) async {
    try {
      return await _productRepository.getProductById(id);
    } catch (e) {
      debugPrint('Error getting product by ID: $e');
      return null;
    }
  }

  // Search products
  void searchProducts(String query) {
    _searchQuery = query;
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Filter by category
  void filterByCategory(String category) {
    _selectedCategory = category;
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Sort products
  void sortProducts(String sortBy) {
    _sortBy = sortBy;
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Apply filters and sorting
  void _applyFiltersAndSort() {
    List<Product> result = List.from(_products);

    // Apply category filter
    if (_selectedCategory != 'All') {
      result = result.where((product) => product.category == _selectedCategory).toList();
    }

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      result = _productRepository.searchProducts(result, _searchQuery);
    }

    // Apply sorting
    result = _productRepository.sortProducts(result, _sortBy);

    _filteredProducts = result;
  }

  // Clear search
  void clearSearch() {
    _searchQuery = '';
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Reset filters
  void resetFilters() {
    _selectedCategory = 'All';
    _searchQuery = '';
    _sortBy = 'default';
    _applyFiltersAndSort();
    notifyListeners();
  }

  // Refresh products
  Future<void> refreshProducts() async {
    await loadProducts();
  }

  // Get products by category (for API call)
  Future<List<Product>> getProductsByCategory(String category) async {
    try {
      return await _productRepository.getProductsByCategory(category);
    } catch (e) {
      debugPrint('Error getting products by category: $e');
      return [];
    }
  }

  // Get featured products (highest rated)
  List<Product> getFeaturedProducts({int limit = 4}) {
    final sortedProducts = List<Product>.from(_products);
    sortedProducts.sort((a, b) => b.rating.rate.compareTo(a.rating.rate));
    return sortedProducts.take(limit).toList();
  }

  // Get products on sale (mock implementation)
  List<Product> getProductsOnSale({int limit = 4}) {
    return _products.where((product) => product.id % 2 == 0).take(limit).toList();
  }

  // Get related products
  List<Product> getRelatedProducts(Product product, {int limit = 4}) {
    return _products
        .where((p) => p.category == product.category && p.id != product.id)
        .take(limit)
        .toList();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}