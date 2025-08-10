// lib/presentation/providers/cart_provider.dart
import 'package:flutter/foundation.dart';
import '../../data/models/cart_item.dart';
import '../../data/models/product.dart';
import 'package:miniecommerceapp/data/services/storage_services.dart';
import '../../core/constants/app_constants.dart';

class CartProvider with ChangeNotifier {
  final StorageService _storageService = StorageService();

  List<CartItem> _items = [];
  bool _isLoading = false;

  // Getters
  List<CartItem> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;

  int get itemCount {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  double get subtotal {
    return _items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  double get tax {
    return subtotal * 0.08; // 8% tax
  }

  double get shipping {
    return subtotal > 100 ? 0.0 : 10.0; // Free shipping over $100
  }

  double get total {
    return subtotal + tax + shipping;
  }

  bool get isEmpty => _items.isEmpty;

  // Initialize cart from storage
  Future<void> initializeCart() async {
    _isLoading = true;
    notifyListeners();

    try {
      final cartData = _storageService.getList(AppConstants.keyCartItems);
      if (cartData != null) {
        _items = cartData.map((json) => CartItem.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint('Error loading cart: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Save cart to storage
  Future<void> _saveCart() async {
    try {
      final cartData = _items.map((item) => item.toJson()).toList();
      await _storageService.saveList(AppConstants.keyCartItems, cartData);
    } catch (e) {
      debugPrint('Error saving cart: $e');
    }
  }

  // Add item to cart
  Future<void> addItem(Product product, {int quantity = 1}) async {
    final existingIndex = _items.indexWhere(
          (item) => item.product.id == product.id,
    );

    if (existingIndex >= 0) {
      _items[existingIndex].quantity += quantity;
    } else {
      _items.add(CartItem(product: product, quantity: quantity));
    }

    await _saveCart();
    notifyListeners();
  }

  // Remove item from cart
  Future<void> removeItem(int productId) async {
    _items.removeWhere((item) => item.product.id == productId);
    await _saveCart();
    notifyListeners();
  }

  // Update item quantity
  Future<void> updateQuantity(int productId, int quantity) async {
    final index = _items.indexWhere((item) => item.product.id == productId);

    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index].quantity = quantity;
      }
      await _saveCart();
      notifyListeners();
    }
  }

  // Increase quantity
  Future<void> increaseQuantity(int productId) async {
    final item = _items.firstWhere((item) => item.product.id == productId);
    await updateQuantity(productId, item.quantity + 1);
  }

  // Decrease quantity
  Future<void> decreaseQuantity(int productId) async {
    final item = _items.firstWhere((item) => item.product.id == productId);
    await updateQuantity(productId, item.quantity - 1);
  }

  // Clear cart
  Future<void> clear() async {
    _items.clear();
    await _saveCart();
    notifyListeners();
  }

  // Check if product is in cart
  bool isInCart(int productId) {
    return _items.any((item) => item.product.id == productId);
  }

  // Get item quantity
  int getItemQuantity(int productId) {
    final item = _items.firstWhere(
          (item) => item.product.id == productId,
      orElse: () => CartItem(product: Product(
          id: 0, title: '', price: 0, description: '',
          category: '', image: '', rating: Rating(rate: 0, count: 0)
      ), quantity: 0),
    );
    return item.quantity;
  }

  // Get cart item by product ID
  CartItem? getCartItem(int productId) {
    try {
      return _items.firstWhere((item) => item.product.id == productId);
    } catch (e) {
      return null;
    }
  }
}