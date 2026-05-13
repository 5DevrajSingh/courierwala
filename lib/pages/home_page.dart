import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:new_courierwala_partner/provider/driver_home_provider.dart';

import 'package:provider/provider.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      final provider = context.read<DriverHomeProvider>();

      provider.loadDutyStatus(context); // 🔥 ADD THIS
      provider.getCurrentLocation();
    });

    // Future.microtask(() async {
    //   await context.read<OrderProvider>().addOrder(
    //     OrderModel(
    //       userName: "Auto Test",
    //       userPhone: "9999999999",
    //       pickup: "A",
    //       dropAddress: "B",
    //       fare: 100,
    //       pickupTime: "time",
    //       dropTime: "",
    //       status: "complete",
    //       steps: [],
    //     ),
    //   );
    // });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DriverHomeProvider>();

    return Scaffold(
      body: provider.currentLatLng == null
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
        child: Stack(
          children: [

            /// 🗺️ GOOGLE MAP
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: provider.currentLatLng ??
                    const LatLng(28.6139, 77.2090),
                zoom: 14,
              ),
              onMapCreated: (controller) {
                provider.mapController = controller;
                provider.getCurrentLocation();
              },
              markers: provider.markers,
              polylines: provider.polylines,
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
            ),

            /// 🔝 TOP DUTY CARD
            Positioned(
              // top: MediaQuery.of(context).padding.top + 10,
              top: 10,
              left: 10,
              child: _buildDutyCard(provider),
            ),

          ],
        ),
      ),
    );
  }

  /// ================= DUTY CARD =================
  Widget _buildDutyCard(DriverHomeProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [

          /// LEFT SIDE
          Row(
            children: [
              Icon(
                provider.isOnDuty
                    ? Icons.check_circle
                    : Icons.cancel,
                color: provider.isOnDuty
                    ? Colors.green
                    : Colors.red,
              ),
              const SizedBox(width: 10),
              Text(
                provider.isOnDuty
                    ? "You are ON Duty"
                    : "You are OFF Duty",
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          /// RIGHT SWITCH
          Switch(
            value: provider.isOnDuty,
            onChanged: (_) => provider.toggleDuty(context),
            activeColor: Colors.green,
          )
        ],
      ),
    );
  }

  /// ================= BOTTOM TRIP CARD =================
  Widget _buildBottomCard(DriverHomeProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 10)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// TITLE
          const Text(
            "Current Trip",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          /// PICKUP → DROP UI
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// LEFT LINE + DOTS
              Column(
                children: [
                  const Icon(Icons.circle, size: 12, color: Colors.green),

                  Container(
                    width: 2,
                    height: 40,
                    color: Colors.grey,
                  ),

                  const Icon(Icons.location_on,
                      size: 16, color: Colors.red),
                ],
              ),

              const SizedBox(width: 10),

              /// RIGHT TEXT
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      provider.pickupAddress,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      provider.dropAddress,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              )
            ],
          ),

          const SizedBox(height: 10),

          /// DISTANCE + TIME
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                provider.dropDistance,
                style: const TextStyle(fontSize: 12),
              ),
              Text(
                provider.dropDuration,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          )
        ],
      ),
    );
  }
}