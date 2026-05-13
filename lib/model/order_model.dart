import 'dart:convert';
import 'package:new_courierwala_partner/model/TripStepModel.dart';

class OrderModel {
  final int? id;
  final String userName;
  final String userPhone;
  final String pickup;
  final String dropAddress;
  final double fare;
  final String pickupTime;
  final String dropTime;
  final String status;
  final List<TripStepModel> steps;

  OrderModel({
    this.id,
    required this.userName,
    required this.userPhone,
    required this.pickup,
    required this.dropAddress,
    required this.fare,
    required this.pickupTime,
    required this.dropTime,
    required this.status,
    required this.steps,
  });

  /// Convert to Map (for DB)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userName': userName,
      'userPhone': userPhone,
      'pickup': pickup,
      'dropAddress': dropAddress,
      'fare': fare,
      'pickupTime': pickupTime,
      'dropTime': dropTime,
      'status': status,
      'steps': jsonEncode(steps.map((e) => e.toJson()).toList()),
    };
  }

  /// From DB
  factory OrderModel.fromMap(Map<String, dynamic> map) {
    List<TripStepModel> parsedSteps = [];

    if (map['steps'] != null && map['steps'].toString().isNotEmpty) {
      final List decoded = jsonDecode(map['steps']);
      parsedSteps = decoded
          .map((e) => TripStepModel.fromJson(e))
          .toList();
    }

    return OrderModel(
      id: map['id'],
      userName: map['userName'],
      userPhone: map['userPhone'],
      pickup: map['pickup'],
      dropAddress: map['dropAddress'],
      fare: (map['fare'] as num).toDouble(), // 🔥 safe conversion
      pickupTime: map['pickupTime'],
      dropTime: map['dropTime'],
      status: map['status'],
      steps: parsedSteps,
    );
  }
}