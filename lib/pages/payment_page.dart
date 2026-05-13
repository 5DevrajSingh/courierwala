import 'package:flutter/material.dart';
import 'package:new_courierwala_partner/database/order_dao.dart';
import 'package:new_courierwala_partner/model/order_model.dart';
import 'package:new_courierwala_partner/provider/driver_home_provider.dart';
import 'package:new_courierwala_partner/utility/SlideToStartButton.dart';
import 'package:provider/provider.dart';

import '../provider/order_provider.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  TextEditingController commentController = TextEditingController();
  bool isPaymentDone = false;
  double rating = 0;

  @override
  Widget build(BuildContext context) {
    return Consumer<DriverHomeProvider>(
      builder: (context, mapProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text("Trip Summary"),
            backgroundColor: Colors.white,
            elevation: 0,
          ),
          body: SafeArea(
            child: isPaymentDone
                ? _buildRatingView()
                : _buildPaymentView(mapProvider),
          ),
        );
      },
    );
  }

  /// ---------------- PAYMENT VIEW ----------------
  Widget _buildPaymentView(DriverHomeProvider mapProvider) {
    final order = mapProvider.currentOrder;

    if (order == null) {
      return Center(child: Text("No Order Found"));
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          /// RECEIPT CARD
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                /// HEADER
                Center(
                  child: Column(
                    children: [
                      Icon(Icons.receipt_long, size: 40, color: Colors.black54),
                      SizedBox(height: 5),
                      Text("Trip Receipt",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),

                SizedBox(height: 20),
                Divider(),

                /// USER INFO
                _rowItem("Name", "Shivam Kumar"),
                _rowItem("Phone", "9988775544"),

                SizedBox(height: 15),
                Divider(),

                /// PICK → DROP TIMELINE
                _buildTimeline(mapProvider),

                SizedBox(height: 15),
                Divider(),

                /// DISTANCE + TIME
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _smallText("Distance: ${mapProvider.dropDistance}"),
                    _smallText("Time: ${mapProvider.dropDuration}"),
                  ],
                ),

                SizedBox(height: 15),
                Divider(),

                /// TOTAL
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Total Fare",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    Text("₹450",
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green)),
                  ],
                ),
              ],
            ),
          ),

          Spacer(),

          /// SLIDE BUTTON
          SlideToStartButton(
            text: "Pay ₹450",
            onComplete: () async {

              /// 🔥 1. STEP ADD
              mapProvider.addStep(TripStep.paymentCompleted);

              /// 🔥 2. GET UPDATED STEPS
              final updatedSteps = [...mapProvider.currentSteps];

              /// 🔥 3. UPDATE ORDER
              final updatedOrder = OrderModel(
                id: order.id,
                userName: order.userName,
                userPhone: order.userPhone,
                pickup: order.pickup,
                dropAddress: order.dropAddress,
                fare: order.fare,
                pickupTime: order.pickupTime,
                dropTime: DateTime.now().toString(),
                status: "completed",
                steps: updatedSteps,
              );

              /// 🔥 4. SAVE USING PROVIDER
              await context.read<OrderProvider>().addOrder(updatedOrder);

              /// 🔥 5. CLEAR STEPS
              await mapProvider.clearSteps();

              /// 🔥 6. UI CHANGE
              setState(() {
                isPaymentDone = true;
              });
            },
          )
        ],
      ),
    );
  }

  /// ---------------- RATING VIEW ----------------
  Widget _buildRatingView() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle, color: Colors.green, size: 80),
          SizedBox(height: 10),

          Text(
            "Payment Successful",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          SizedBox(height: 30),

          Text(
            "Rate Your Experience",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),

          SizedBox(height: 20),

          /// ⭐ STAR RATING
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return IconButton(
                onPressed: () {
                  setState(() {
                    rating = index + 1.0;
                  });
                },
                icon: Icon(
                  Icons.star,
                  color: rating > index ? Colors.orange : Colors.grey,
                  size: 30,
                ),
              );
            }),
          ),

          SizedBox(height: 20),

          /// ✍️ COMMENT FIELD
          TextField(
            controller: commentController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: "Write your comment...",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding: EdgeInsets.all(10),
            ),
          ),

          SizedBox(height: 20),

          /// ✅ SUBMIT BUTTON
          ElevatedButton(
            onPressed: () {
              final mapProvider =
              Provider.of<DriverHomeProvider>(context, listen: false);

              print("Rating: $rating");
              print("Comment: ${commentController.text}");

              /// 🔥 CLEAR PROVIDER DATA
              mapProvider.clearTripData(); // 👈 method create karna padega

              /// 🔄 REDIRECT TO HOME PAGE
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/dashboard', (route) => false,
              );
            },
            child: Text("Submit"),
          )
        ],
      ),
    );
  }

  /// ---------------- COMMON UI ----------------
  Widget _sectionTitle(String title) {
    return Text(title,
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black));
  }

  Widget _infoText(String title, String value) {
    return Padding(
      padding:  EdgeInsets.symmetric(vertical: 4),
      child: Text("$title: $value",
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87)),
    );
  }

  Widget _smallText(String text) {
    return Text(text,
        style: TextStyle(fontSize: 12, color: Colors.black54));
  }

  Widget _buildTimeline(DriverHomeProvider mapProvider) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        /// LEFT SIDE (DOTS + LINE)
        Column(
          children: [
            Icon(Icons.circle, size: 14, color: Colors.green),

            Container(
              width: 2,
              height: 50,
              color: Colors.grey.shade400,
            ),

            Icon(Icons.location_on, size: 18, color: Colors.red),
          ],
        ),

        SizedBox(width: 10),

        /// RIGHT SIDE (TEXT)
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// PICKUP
              Text(mapProvider.pickupAddress,
                  style: TextStyle(fontWeight: FontWeight.w600)),
              SizedBox(height: 3),
              _smallText("Pickup: ${mapProvider.pickupAddressTime}"),

              SizedBox(height: 20),

              /// DROP
              Text(mapProvider.dropAddress,
                  style: TextStyle(fontWeight: FontWeight.w600)),
              SizedBox(height: 3),
              _smallText("Drop: ${mapProvider.dropAddressTime}"),
            ],
          ),
        )
      ],
    );
  }

  Widget _rowItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(color: Colors.black54)),
          Text(value, style: TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }


}
