import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:new_courierwala_partner/utility/AppStrings.dart';
import 'package:new_courierwala_partner/utility/SlideToStartButton.dart';
import 'package:path/path.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../database/order_dao.dart';
import '../model/TripStepModel.dart';
import '../model/order_model.dart';
import '../utility/pref_service.dart';
import 'order_provider.dart';

enum ParcelFlowType {
  pickup,     // Loading
  drop,       // Unloading
}
enum TripStep {
  requestReceived,
  requestAccepted,
  reachedPickup,
  loadingStarted,
  loadingCompleted,
  rideStarted,
  reachedDrop,
  unloadingStarted,
  unloadingCompleted,
  paymentCompleted,
}
class DriverHomeProvider extends ChangeNotifier {
  GoogleMapController? mapController;
  final String googleApiKey = "${AppStrings.googleMapKey}";

  List<TripStepModel> currentSteps = [];
  OrderModel? currentOrder;

  bool isLoadingStarted = false;
  bool isRouteDrawn = false;


  bool isPickupStarted = false;
  bool isDropStarted = false;

  LatLng? currentLatLng;
  Set<Marker> markers = {};
  Set<Polyline> polylines = {};
  bool showRidePopup = false;

  bool isOnDuty = false;
  LatLng? pickupLatLng;
  LatLng? dropLatLng;



  String pickupDistance = "";
  String pickupDuration = "";

  String dropDistance = "";
  String dropDuration = "";

  String pickupAddress = "";
  String dropAddress = "";

  String pickupAddressTime = "";
  String dropAddressTime = "";

  String distance = "";
  String duration = "";


  String getCurrentTime() {
    return DateFormat('dd/MM/yyyy hh:mm a').format(DateTime.now());
  }

  void startPickup() {
    isPickupStarted = true;
    notifyListeners();
  }

  void startDrop() {
    isDropStarted = true;
    notifyListeners();
  }

  void resetPickup() {
    isPickupStarted = false;
    notifyListeners();
  }

  void resetDrop() {
    isDropStarted = false;
    notifyListeners();
  }

  void startLoading() {
    isLoadingStarted = true;
    notifyListeners();
  }

  void setRouteDrawn() {
    isRouteDrawn = true;
    notifyListeners();
  }

  void reset() {
    isLoadingStarted = false;
    isRouteDrawn = false;
    notifyListeners();
  }

  void resetLoading() {
    isLoadingStarted = false;
    notifyListeners();
  }

  void addStep(TripStep step) async{
    currentSteps.add(
      TripStepModel(
        step: step,
        time: DateFormat('dd/MM/yyyy hh:mm a').format(DateTime.now()),
      ),
    );

    await saveSteps();

    notifyListeners();
  }
  Future<void> enableCompleteAfterDelay() async {
    await Future.delayed(const Duration(seconds: 5)); // ⏱️ adjust kar lo
    notifyListeners(); // UI refresh
  }

  Future<void> prepareRideData() async {
    if (currentLatLng == null) return;

    /// set pickup & drop (testing ke liye)
    pickupLatLng = LatLng(
      currentLatLng!.latitude + 0.01,
      currentLatLng!.longitude + 0.01,
    );

    dropLatLng = LatLng(
      currentLatLng!.latitude + 0.02,
      currentLatLng!.longitude + 0.02,
    );

    /// addresses
    pickupAddress = await getAddressFromLatLng(
      pickupLatLng!.latitude,
      pickupLatLng!.longitude,
    );

    dropAddress = await getAddressFromLatLng(
      dropLatLng!.latitude,
      dropLatLng!.longitude,
    );

    /// distance & time
    final result = await getDistanceAndTime(
      pickupLatLng!,
      dropLatLng!,
    );

    distance = result["distance"];
    duration = result["duration"];

    /// Driver → Pickup
    final pickupResult = await getDistanceAndTime(
      currentLatLng!,
      pickupLatLng!,
    );

    pickupDistance = pickupResult["distance"];
    pickupDuration = pickupResult["duration"];

    /// Pickup → Drop
    final dropResult = await getDistanceAndTime(
      pickupLatLng!,
      dropLatLng!,
    );

    dropDistance = dropResult["distance"];
    dropDuration = dropResult["duration"];

    notifyListeners();
  }

  void loadDutyStatus(BuildContext context) async {
    isOnDuty = PrefService.getBool(AppStrings.isOnDutyKey) ?? false;

    if (!isOnDuty) {
      _clearMapForOffDuty();
      notifyListeners();
      return;
    }

    /// 🔥 Load saved steps (IMPORTANT)
    await loadSavedSteps();

    /// 🔥 Check last step
    final lastStep = getLastStep();

    if (lastStep == null) {
      /// 🆕 No previous trip → start new flow
      _simulateRideRequest(context);
    } else {
      /// 🔁 Resume previous flow
      resumeFlow(context);
    }

    notifyListeners();
  }

  Future<void> saveSteps() async {
    final data = currentSteps.map((e) => e.toJson()).toList();
    await PrefService.setString("trip_steps", jsonEncode(data));
  }

  Future<void> loadSavedSteps() async {
    final jsonString = PrefService.getString("trip_steps");

    if (jsonString == null || jsonString.isEmpty) return;

    final List data = jsonDecode(jsonString);

    currentSteps = data
        .map((e) => TripStepModel.fromJson(e))
        .toList();
  }



  /// Toggle Duty
  void toggleDuty(BuildContext context) {
    isOnDuty = !isOnDuty;

    /// 💾 SAVE STATE
    PrefService.setBool(AppStrings.isOnDutyKey, isOnDuty);

    if (!isOnDuty) {
      ///  OFF DUTY → clear everything except driver marker
      _clearMapForOffDuty();
    } else {
      /// 🟢 ON DUTY → start listening / simulate request
      _simulateRideRequest(context);
    }

    notifyListeners();
  }
  void _clearMapForOffDuty() {
    /// Remove all markers except driver
    markers.removeWhere((m) => m.markerId.value != "driver");

    /// Remove all routes
    polylines.clear();

    /// Hide bottom sheet flag (if using)
    showRidePopup = false;

    notifyListeners();
  }

  _simulateRideRequest(BuildContext context) async {
    await Future.delayed(Duration(seconds: 5));

    await prepareRideData();

    /// open bottom sheet
    showRideBottomSheet(context);
  }

  /// Get Current Location
  Future<void> getCurrentLocation() async {

    LocationPermission permission = await Geolocator.requestPermission();

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      print(" Location permission denied");
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    currentLatLng = LatLng(position.latitude, position.longitude);

    /// Add driver marker
    markers.removeWhere((m) => m.markerId.value == "driver");

    markers.add(
      Marker(
        markerId: MarkerId("driver"),
        position: currentLatLng!,
        infoWindow: InfoWindow(title: "You"),
      ),
    );

    /// Move camera
    mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(currentLatLng!, 15),
    );

    notifyListeners();
  }


  /// Show Route (Driver → Client)
  Future<void> showRoute(LatLng pickup) async {
    if (!isOnDuty) return;

    if (currentLatLng == null) return;

    try {
      PolylinePoints polylinePoints = PolylinePoints();

      PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
        googleApiKey: googleApiKey,
        request: PolylineRequest(
          origin: PointLatLng(
            currentLatLng!.latitude,
            currentLatLng!.longitude,
          ),
          destination: PointLatLng(
            pickup.latitude,
            pickup.longitude,
          ),
          mode: TravelMode.driving,
        ),
      );

      if (result.points.isEmpty) {
        print(" No route found");
        return;
      }

      /// Convert points
      List<LatLng> routePoints = result.points
          .map((e) => LatLng(e.latitude, e.longitude))
          .toList();

      /// Clear old data
      polylines.clear();
      markers.removeWhere((m) => m.markerId.value == "pickup");

      /// Add polyline
      polylines.add(
        Polyline(
          polylineId: const PolylineId("route"),
          points: routePoints,
          width: 6,
          color: Colors.blue, //  important for visibility
        ),
      );

      /// Add pickup marker
      markers.add(
        Marker(
          markerId: const MarkerId("pickup"),
          position: pickup,
        ),
      );

      /// Move camera to fit route
      _fitMapToPolyline(routePoints);

      notifyListeners();
    } catch (e) {
      print(" Route error: $e");
    }
  }



  void _fitMapToPolyline(List<LatLng> points) {
    if (mapController == null || points.isEmpty) return;

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (var p in points) {
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
      if (p.longitude < minLng) minLng = p.longitude;
    }

    mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        80, // padding
      ),
    );
  }

  Future<Map<String, dynamic>> getDistanceAndTime(
      LatLng origin,
      LatLng destination,
      ) async {

    String url =
        "https://maps.googleapis.com/maps/api/directions/json?"
        "origin=${origin.latitude},${origin.longitude}"
        "&destination=${destination.latitude},${destination.longitude}"
        "&key=$googleApiKey";

    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);

    if (data["routes"].isNotEmpty) {
      final leg = data["routes"][0]["legs"][0];

      return {
        "distance": leg["distance"]["text"],
        "duration": leg["duration"]["text"],
      };
    }

    return {"distance": "0 km", "duration": "0 mins"};
  }

  Future<String> getAddressFromLatLng(double lat, double lng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);

      Placemark place = placemarks.first;

      return "${place.street}, ${place.subLocality}, ${place.locality}, ${place.postalCode}";
    } catch (e) {
      return "Address not found";
    }
  }



  void showRideBottomSheet(BuildContext parentContext) async{
    debugPrint("Address..pick location  $pickupAddress");

    showModalBottomSheet(
      context: parentContext,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true, // 👈 full height control
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20), // 👈 rounded top
        ),
      ),
      builder: (context) {
        addStep(TripStep.requestReceived);
        return Container(
          width: double.infinity, // 👈 full width
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Drag handle
              Center(
                child: Container(
                  height: 5,
                  width: 50,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              /// 👤 User Name
              const Text(
                "Rahul Sharma",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              /// 📞 Phone
              Row(
                children: const [
                  Icon(Icons.phone, size: 18, color: Colors.green),
                  SizedBox(width: 8),
                  Text(
                    "+91 9876543210",
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              /// 📍 Pickup Address
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:  [
                  Icon(Icons.location_on, size: 18, color: Colors.red),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Pickup: ${pickupAddress}",
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              /// 💰 Fare
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      "Fare",
                      style: TextStyle(fontSize: 14),
                    ),
                    Text(
                      "₹250",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async{
                    if (!isOnDuty || currentLatLng == null) return;

                    LatLng pickup = LatLng(
                      currentLatLng!.latitude + 0.01,
                      currentLatLng!.longitude + 0.01,
                    );

                    await showRoute(pickup);

                    /// 2️⃣ Order create karo (dynamic data use karo)
                    final order = OrderModel(
                      userName: "Rahul Sharma",
                      userPhone: "9876543210",
                      pickup: "Sector 62, Noida",
                      dropAddress: "Connaught Place, Delhi",
                      fare: 250,
                      pickupTime: DateTime.now().toString(),
                      dropTime: "",
                      status: "ongoing",
                      steps: [],
                    );
                    currentOrder = order;

                    // await context.read<OrderProvider>().addOrder(order);

                    print("✅ Order Inserted");
                    addStep(TripStep.requestAccepted);
                    Navigator.pop(context); // close sheet
                    _gotoPickUpLocation(parentContext);
                  },
                  child: const Text("Accept"),

                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _gotoPickUpLocation(BuildContext parentContext) async {
    await Future.delayed(const Duration(milliseconds: 800));
    showModalBottomSheet(
      context: parentContext,
      isDismissible: false, // ❌ outside tap se close nahi hoga
      enableDrag: false,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (context) {
        return WillPopScope(child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Drag handle
              Center(
                child: Container(
                  height: 5,
                  width: 50,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              /// 🟡 Status
              const Text(
                "Going to Pickup Location",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              /// 📍 Pickup Address
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:  [
                  Icon(Icons.location_on, color: Colors.red),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "$pickupAddress",
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),


              /// 🚕 Distance / ETA
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Distance: ${pickupDistance}"),
                  Text("ETA: ${pickupDuration}"),
                ],
              ),

              const SizedBox(height: 20),

              Center(
                child: SlideToStartButton(
                  text: "Slide to Start Pickup",
                  onComplete: () async {
                    print("✅ Pickup Started");
                    addStep(TripStep.reachedPickup);
                    Navigator.pop(context);
                    await Future.delayed(Duration(milliseconds: 400));
                    _loadStartComplete(parentContext);

                  },
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),   onWillPop: () async => false,);
      },
    );
  }

  void _loadStartComplete(BuildContext parentContext) async{
    _clearMapForOffDuty();
    pickupAddressTime = DateFormat('dd/MM/yyyy hh:mm a')
        .format(DateTime.now());
    showModalBottomSheet(
        context: parentContext,
        isDismissible: false, // ❌ outside tap se close nahi hoga
        enableDrag: false,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (context){
          return WillPopScope(child: Consumer<DriverHomeProvider>(
              builder: (context, driverHomeProvider, child){
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// Drag handle
                      Center(
                        child: Container(
                          height: 5,
                          width: 50,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),

                      /// 🟡 Status
                      const Text(
                        "Start Load Parcel",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 50,
                              child: ElevatedButton(
                                onPressed: driverHomeProvider.isLoadingStarted
                                    ? null
                                    : () async {
                                  await Future.delayed(const Duration(milliseconds: 300));
                                  driverHomeProvider.startLoading();
                                  addStep(TripStep.loadingStarted);
                                  print("📦 Loading Started");
                                },
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                                child: const Text("Loading Start",
                                  style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: SizedBox(
                              height: 50,
                              child: ElevatedButton(
                                onPressed: (driverHomeProvider.isLoadingStarted)
                                    ? () async {
                                  print("✅ Loading Completed");

                                  ///  route draw
                                  LatLng drop = LatLng(
                                    currentLatLng!.latitude + 0.02,
                                    currentLatLng!.longitude + 0.02,
                                  );

                                  await showRoute(drop);
                                  addStep(TripStep.loadingCompleted);
                                  Navigator.pop(context);
                                  await Future.delayed(const Duration(milliseconds: 300));
                                  _startRide(parentContext);
                                }
                                    : null,
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                child: const Text("Loading Done",
                                  style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                );
              }), onWillPop: () async => false);
        });
  }

  void _startRide(BuildContext parentContext) async{

    showModalBottomSheet(
      context: parentContext,
      isDismissible: false, // ❌ outside tap se close nahi hoga
      enableDrag: false,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        addStep(TripStep.rideStarted);
        return WillPopScope(child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// Drag handle
              Center(
                child: Container(
                  height: 5,
                  width: 50,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 10,),
              const Text(
                "Courier Picked Up 🚕",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),

              const SizedBox(height: 20),

              SlideToStartButton(
                text: "Slide to Start Ride",
                onComplete: () {
                  print("🚀 Ride Started");

                  Navigator.pop(context);
                  _reachDropLocation(parentContext);
                },
              ),

              const SizedBox(height: 20),
            ],
          ),
        ), onWillPop: () async => false);
      },
    );
  }

  void _reachDropLocation(BuildContext parentContext) async{
    await Future.delayed(Duration(milliseconds: 300));

    showModalBottomSheet(
        context: parentContext,
        isDismissible: false, // ❌ outside tap se close nahi hoga
        enableDrag: false,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (context){
          addStep(TripStep.reachedDrop);
          return WillPopScope(child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Drag handle
                Center(
                  child: Container(
                    height: 5,
                    width: 50,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 10,),

                /// 🟡 Status
                const Text(
                  "Drop Location reached",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                /// 📍 Drop Address
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children:  [
                    Icon(Icons.location_on, color: Colors.red),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "$pickupAddress",
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                /// 🚕 Distance / ETA
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Distance: ${dropDistance}"),
                    Text("ETA: ${dropDuration}"),
                  ],
                ),

                const SizedBox(height: 20),

                Center(
                  child: SlideToStartButton(
                    text: "Drop location reached",
                    onComplete: () async {
                      print("✅ Reached on drop location");

                      final ctx = parentContext;

                      Navigator.pop(context);

                      await Future.delayed(const Duration(milliseconds: 400));

                      dropAddressTime =  DateFormat('dd/MM/yyyy hh:mm a')
                          .format(DateTime.now());
                      showParcelProcessSheet(ctx, ParcelFlowType.drop);
                    },
                  ),
                ),

                const SizedBox(height: 20),

              ],
            ),
          ), onWillPop: () async => false);
    });
  }

  // reusable function
  void showParcelProcessSheet(BuildContext parentContext, ParcelFlowType type) {
    showModalBottomSheet(
      context: parentContext,
      isDismissible: false, // ❌ outside tap se close nahi hoga
      enableDrag: false,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return WillPopScope(child: Consumer<DriverHomeProvider>(
          builder: (context, provider, child) {

            final isPickup = type == ParcelFlowType.pickup;

            /// ✅ IMPORTANT STATE
            final isStarted = isPickup
                ? provider.isPickupStarted
                : provider.isDropStarted;

            final title = isPickup
                ? "Start Load Parcel"
                : "Start Unload Parcel";

            final startBtnText = isPickup
                ? "Loading Start"
                : "Unloading Start";

            final doneBtnText = isPickup
                ? "Loading Done"
                : "Unloading Done";

            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /// Drag handle
                  Center(
                    child: Container(
                      height: 5,
                      width: 50,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  /// Title
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [

                      /// 🔶 START BUTTON
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: !isStarted
                                ? () async {

                              if (isPickup) {
                                provider.startPickup();
                              } else {
                                provider.startDrop();
                                addStep(TripStep.unloadingStarted);
                              }

                              print(isPickup
                                  ? "📦 Loading Started"
                                  : "📦 Unloading Started");

                              await provider.enableCompleteAfterDelay();
                            }
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                            ),
                            child: Text(
                              startBtnText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      /// 🟢 DONE BUTTON
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: isStarted
                                ? () async {

                              print(isPickup
                                  ? "✅ Loading Completed"
                                  : "✅ Unloading Completed");

                              Navigator.pop(context);

                              await Future.delayed(const Duration(milliseconds: 300));

                              if (isPickup) {
                                provider.resetPickup();

                                await showRoute(dropLatLng!);
                                _startRide(parentContext);
                              } else {
                                provider.resetDrop();
                                addStep(TripStep.unloadingCompleted);
                                print("🎉 Ride Completed");
                                provider.reset();
                                Navigator.pushReplacementNamed(parentContext, '/paymentPage',
                                  arguments: currentOrder,);
                              }
                            }
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                            child: Text(
                              doneBtnText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ), onWillPop: () async => false);
      },
    );
  }


  TripStep? getLastStep() {
    if (currentSteps.isEmpty) return null;
    return currentSteps.last.step;
  }

  void resumeFlow(BuildContext context) {
    final lastStep = getLastStep();

    switch (lastStep) {
      case TripStep.requestAccepted:
        _gotoPickUpLocation(context);
        break;

      case TripStep.loadingCompleted:
        _startRide(context);
        break;

      case TripStep.rideStarted:
        _reachDropLocation(context);
        break;

      case TripStep.reachedDrop:
        showParcelProcessSheet(context, ParcelFlowType.drop);
        break;

      default:
        break;
    }
  }

  void clearTripData() {
    pickupAddress = "";
    dropAddress = "";
    dropDistance = "";
    dropDuration = "";

    _clearMapForOffDuty();
    getCurrentLocation();
    notifyListeners();
  }

  Future<void> clearSteps() async {
    currentSteps.clear();
    await PrefService.setString("trip_steps", "");
  }
}