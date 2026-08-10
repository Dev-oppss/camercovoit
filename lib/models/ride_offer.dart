import 'package:nowa_runtime/nowa_runtime.dart';

@NowaGenerated()
class RideOffer {
  RideOffer({
    required this.id,
    required this.driverId,
    required this.driverName,
    required this.driverPhoto,
    required this.driverRating,
    required this.driverPhone,
    required this.vehicleModel,
    required this.vehicleColor,
    required this.vehiclePlate,
    required this.departureCity,
    required this.departurePoint,
    required this.arrivalCity,
    required this.arrivalPoint,
    required this.departureTime,
    required this.pricePerSeat,
    required this.availableSeats,
    required this.totalSeats,
    required this.matchPercentage,
    required this.distanceKm,
    this.status = 'active',
  });

  factory RideOffer.fromJson(Map<String, dynamic> json) {
    return RideOffer(
      id: json['id'] as String,
      driverId: json['driverId'] as String,
      driverName: json['driverName'] as String,
      driverPhoto: json['driverPhoto'] as String,
      driverRating: (json['driverRating'] as num).toDouble(),
      driverPhone: json['driverPhone'] as String,
      vehicleModel: json['vehicleModel'] as String,
      vehicleColor: json['vehicleColor'] as String,
      vehiclePlate: json['vehiclePlate'] as String,
      departureCity: json['departureCity'] as String,
      departurePoint: json['departurePoint'] as String,
      arrivalCity: json['arrivalCity'] as String,
      arrivalPoint: json['arrivalPoint'] as String,
      departureTime: json['departureTime'] as String,
      pricePerSeat: json['pricePerSeat'] as int,
      availableSeats: json['availableSeats'] as int,
      totalSeats: json['totalSeats'] as int,
      matchPercentage: json['matchPercentage'] as int,
      distanceKm: (json['distanceKm'] as num).toDouble(),
      status: json['status'] as String? ?? 'active',
    );
  }

  final String id;

  final String driverId;

  final String driverName;

  final String driverPhoto;

  final double driverRating;

  final String driverPhone;

  final String vehicleModel;

  final String vehicleColor;

  final String vehiclePlate;

  final String departureCity;

  final String departurePoint;

  final String arrivalCity;

  final String arrivalPoint;

  final String departureTime;

  final int pricePerSeat;

  int availableSeats;

  final int totalSeats;

  final int matchPercentage;

  final double distanceKm;

  String status;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'driverId': driverId,
      'driverName': driverName,
      'driverPhoto': driverPhoto,
      'driverRating': driverRating,
      'driverPhone': driverPhone,
      'vehicleModel': vehicleModel,
      'vehicleColor': vehicleColor,
      'vehiclePlate': vehiclePlate,
      'departureCity': departureCity,
      'departurePoint': departurePoint,
      'arrivalCity': arrivalCity,
      'arrivalPoint': arrivalPoint,
      'departureTime': departureTime,
      'pricePerSeat': pricePerSeat,
      'availableSeats': availableSeats,
      'totalSeats': totalSeats,
      'matchPercentage': matchPercentage,
      'distanceKm': distanceKm,
      'status': status,
    };
  }
}
