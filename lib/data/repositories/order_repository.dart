// lib/data/repositories/order_repository.dart
import '../models/order.dart';
import 'package:miniecommerceapp/data/services/storage_services.dart';
import '../../core/constants/app_constants.dart';

class OrderRepository {
  final StorageService _storageService = StorageService();

  Future<void> createOrder(Order order) async {
    try {
      final orders = await getOrderHistory();
      orders.insert(0, order);

      final orderJsonList = orders.map((order) => order.toJson()).toList();
      await _storageService.saveList(AppConstants.keyOrderHistory, orderJsonList);
    } catch (e) {
      throw Exception('Error creating order: $e');
    }
  }

  Future<List<Order>> getOrderHistory() async {
    try {
      final orderJsonList = _storageService.getList(AppConstants.keyOrderHistory);

      if (orderJsonList != null) {
        return orderJsonList.map((json) => Order.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Error fetching order history: $e');
    }
  }

  Future<Order?> getOrderById(String orderId) async {
    try {
      final orders = await getOrderHistory();
      return orders.firstWhere(
            (order) => order.id == orderId,
        orElse: () => throw Exception('Order not found'),
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      final orders = await getOrderHistory();
      final orderIndex = orders.indexWhere((order) => order.id == orderId);

      if (orderIndex != -1) {
        final updatedOrder = Order(
          id: orders[orderIndex].id,
          items: orders[orderIndex].items,
          total: orders[orderIndex].total,
          date: orders[orderIndex].date,
          status: newStatus,
          shippingAddress: orders[orderIndex].shippingAddress,
        );

        orders[orderIndex] = updatedOrder;

        final orderJsonList = orders.map((order) => order.toJson()).toList();
        await _storageService.saveList(AppConstants.keyOrderHistory, orderJsonList);
      }
    } catch (e) {
      throw Exception('Error updating order status: $e');
    }
  }

  Future<void> cancelOrder(String orderId) async {
    await updateOrderStatus(orderId, AppConstants.orderStatusCancelled);
  }

  Future<List<Order>> getOrdersByStatus(String status) async {
    try {
      final orders = await getOrderHistory();
      return orders.where((order) => order.status == status).toList();
    } catch (e) {
      throw Exception('Error fetching orders by status: $e');
    }
  }

  // Fixed getTotalSpent method
  Future<double> getTotalSpent() async {
    try {
      final orders = await getOrderHistory();
      final completedOrders = orders.where(
            (order) => order.status == AppConstants.orderStatusDelivered,
      );

      // Since order.total is FutureOr<double>, we need to handle it properly
      double totalSum = 0.0;
      for (final order in completedOrders) {
        // Await the total to ensure we get the actual double value
        final orderTotal = await order.total;
        totalSum += orderTotal;
      }
      return totalSum;

    } catch (e) {
      return 0.0;
    }
  }

  Future<void> clearOrderHistory() async {
    await _storageService.remove(AppConstants.keyOrderHistory);
  }
}