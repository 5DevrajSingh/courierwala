
import 'package:new_courierwala_partner/database/database_helper.dart';
import 'package:new_courierwala_partner/model/order_model.dart';
import 'package:sqflite/sqflite.dart';

class OrderDao {
  final dbHelper = DatabaseHelper.instance;

  /// INSERT
  Future<int> insertOrder(OrderModel order) async {
    try {
      final db = await dbHelper.database;

      final id = await db.insert(
        "orders",
        order.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      print("🗄️ Insert Success ID: $id"); // 🔥 debug

      return id;
    } catch (e) {
      print("❌ Insert Error: $e"); // 🔥 debug
      return -1;
    }
  }

  /// GET
  Future<List<OrderModel>> getOrders() async {
    try {
      final db = await dbHelper.database;

      final result = await db.query("orders", orderBy: "id DESC");

      print("📦 DB Data: $result"); // 🔥 debug

      return result.map((e) => OrderModel.fromMap(e)).toList();
    } catch (e) {
      print("❌ Fetch Error: $e");
      return [];
    }
  }
}