// lib/presentation/providers/order_provider.dart
import 'package:flutter/foundation.dart';
import '../../data/models/order.dart';
import '../../data/models/cart_item.dart';
import '../../data/repositories/order_repository.dart';

class OrderProvider with ChangeNotifier {
  final OrderRepository _orderRepository = OrderRepository();

  List<Order> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<Order> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Initialize orders
  Future<void> initializeOrders() async {
    await loadOrderHistory();
  }

  // Load order history
  Future<void> loadOrderHistory() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _orders = await _orderRepository.getOrderHistory();
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error loading order history: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create new order
  Future<bool> createOrder({
    required List<CartItem> items,
    required double total,
    String? shippingAddress,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final order = Order(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        items: List.from(items),
        total: total,
        date: DateTime.now(),
        status: 'Processing',
        shippingAddress: shippingAddress,
      );

      await _orderRepository.createOrder(order);
      _orders.insert(0, order);

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error creating order: $e');
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
    }
  }

  // Get order by ID
  Future<Order?> getOrderById(String orderId) async {
    try {
      return await _orderRepository.getOrderById(orderId);
    } catch (e) {
      debugPrint('Error getting order by ID: $e');
      return null;
    }
  }

  // Update order status
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      await _orderRepository.updateOrderStatus(orderId, newStatus);

      // Update local orders list
      final orderIndex = _orders.indexWhere((order) => order.id == orderId);
      if (orderIndex != -1) {
        _orders[orderIndex] = Order(
          id: _orders[orderIndex].id,
          items: _orders[orderIndex].items,
          total: _orders[orderIndex].total,
          date: _orders[orderIndex].date,
          status: newStatus,
          shippingAddress: _orders[orderIndex].shippingAddress,
        );
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error updating order status: $e');
      notifyListeners();
    }
  }

  // Cancel order
  Future<void> cancelOrder(String orderId) async {
    try {
      await _orderRepository.cancelOrder(orderId);
      await loadOrderHistory(); // Reload to get updated status
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error cancelling order: $e');
      notifyListeners();
    }
  }

  // Get orders by status
  List<Order> getOrdersByStatus(String status) {
    return _orders.where((order) => order.status == status).toList();
  }

  // Get pending orders
  List<Order> get pendingOrders => getOrdersByStatus('Pending');

  // Get processing orders
  List<Order> get processingOrders => getOrdersByStatus('Processing');

  // Get shipped orders
  List<Order> get shippedOrders => getOrdersByStatus('Shipped');

  // Get delivered orders
  List<Order> get deliveredOrders => getOrdersByStatus('Delivered');

  // Get cancelled orders
  List<Order> get cancelledOrders => getOrdersByStatus('Cancelled');

  // Get total spent
  Future<double> getTotalSpent() async {
    try {
      return await _orderRepository.getTotalSpent();
    } catch (e) {
      debugPrint('Error getting total spent: $e');
      return 0.0;
    }
  }

  // Get order statistics
  Map<String, int> getOrderStatistics() {
    return {
      'total': _orders.length,
      'pending': pendingOrders.length,
      'processing': processingOrders.length,
      'shipped': shippedOrders.length,
      'delivered': deliveredOrders.length,
      'cancelled': cancelledOrders.length,
    };
  }

  // Clear order history
  Future<void> clearOrderHistory() async {
    try {
      await _orderRepository.clearOrderHistory();
      _orders.clear();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error clearing order history: $e');
      notifyListeners();
    }
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Refresh orders
  Future<void> refreshOrders() async {
    await loadOrderHistory();
  }
}