import '../provider/driver_home_provider.dart';

class TripStepModel {
  final TripStep step;
  final String time;

  TripStepModel({
    required this.step,
    required this.time,
  });

  Map<String, dynamic> toJson() => {
    "step": step.name,
    "time": time,
  };

  factory TripStepModel.fromJson(Map<String, dynamic> json) {
    return TripStepModel(
      step: TripStep.values.firstWhere(
            (e) => e.name == json["step"],
      ),
      time: json["time"],
    );
  }
}