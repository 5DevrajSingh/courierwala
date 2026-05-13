import 'package:flutter/material.dart';
import 'package:new_courierwala_partner/database/order_dao.dart';

import '../model/order_model.dart';

class OrderProvider extends ChangeNotifier {
  List<OrderModel> orders = [];

  /// Load from DB
  Future<void> fetchOrders() async {
    orders = await OrderDao().getOrders();
    notifyListeners();
  }

  /// Add new order
  Future<void> addOrder(OrderModel order) async {
    final id = await OrderDao().insertOrder(order);

    if (id == -1) {
      print("❌ Order insert failed");
      return;
    }

    print("✅ Order inserted: $id");

    await fetchOrders();
  }
}