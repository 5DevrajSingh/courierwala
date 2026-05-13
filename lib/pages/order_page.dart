import 'package:flutter/material.dart';
import 'package:new_courierwala_partner/provider/order_provider.dart';
import 'package:provider/provider.dart';
class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<OrderProvider>().fetchOrders();
    });
  }


  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrderProvider>();

    return Scaffold(
      appBar: AppBar(title: Text("My Orders")),
      body: provider.orders.isEmpty
          ? Center(child: Text("No Orders"))
          : ListView.builder(
        itemCount: provider.orders.length,
        itemBuilder: (context, index) {
          final order = provider.orders[index];

          return Card(
            margin: EdgeInsets.all(10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 3,
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /// 👤 NAME + STATUS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        order.userName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: order.status == "completed"
                              ? Colors.green
                              : order.status == "failed"
                              ? Colors.red
                              : Colors.orange,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          order.status.toUpperCase(),
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 6),

                  /// 📞 PHONE
                  Text("📞 ${order.userPhone}"),

                  SizedBox(height: 10),

                  /// 📍 PICKUP → DROP (TIMELINE STYLE)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      /// LEFT DOT + LINE
                      Column(
                        children: [
                          Icon(Icons.circle, size: 12, color: Colors.green),
                          Container(
                            width: 2,
                            height: 40,
                            color: Colors.grey,
                          ),
                          Icon(Icons.location_on, size: 16, color: Colors.red),
                        ],
                      ),

                      SizedBox(width: 10),

                      /// RIGHT TEXT
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(order.pickup,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),

                            SizedBox(height: 10),

                            Text(order.dropAddress,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 10),

                  /// 💰 FARE
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Fare"),
                      Text(
                        "₹${order.fare}",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green),
                      ),
                    ],
                  ),

                  SizedBox(height: 10),

                  /// 🕒 TIME
                  Text("Pickup: ${order.pickupTime}"),
                  Text("Drop: ${order.dropTime}"),

                  SizedBox(height: 10),

                  /// 🔥 STEP TIMELINE (MOST IMPORTANT)
                  if (order.steps.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Divider(),
                        Text("Trip Timeline",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14)),

                        SizedBox(height: 6),

                        ...order.steps.map((step) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                Icon(Icons.circle, size: 8, color: Colors.blue),
                                SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    "${step.step.name} - ${step.time}",
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
