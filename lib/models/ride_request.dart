import 'package:nowa_runtime/nowa_runtime.dart';

@NowaGenerated()
class RideRequest {
  RideRequest({
    required this.id,
    required this.rideId,
    required this.passengerId,
    required this.passengerName,
    required this.passengerPhoto,
    required this.passengerRating,
    required this.passengerPhone,
    required this.pickupPoint,
    required this.dropoffPoint,
    required this.seatsRequested,
    required this.priceTotal,
    this.status = 'pending',
    required this.timestamp,
  });

  factory RideRequest.fromJson(Map<String, dynamic> json) {
    return RideRequest(
      id: json['id'] as String,
      rideId: json['rideId'] as String,
      passengerId: json['passengerId'] as String,
      passengerName: json['passengerName'] as String,
      passengerPhoto: json['passengerPhoto'] as String,
      passengerRating: (json['passengerRating'] as num).toDouble(),
      passengerPhone: json['passengerPhone'] as String,
      pickupPoint: json['pickupPoint'] as String,
      dropoffPoint: json['dropoffPoint'] as String,
      seatsRequested: json['seatsRequested'] as int,
      priceTotal: json['priceTotal'] as int,
      status: json['status'] as String? ?? 'pending',
      timestamp: json['timestamp'] as String,
    );
  }

  factory RideRequest.fromSupabase(Map<String, dynamic> json) {
    final passager = json['profiles'] as Map<String, dynamic>? ?? {};
    return RideRequest(
      id: json['id']?.toString() ?? '',
      rideId: json['trajet_id']?.toString() ?? '',
      passengerId: json['passager_id']?.toString() ?? '',
      passengerName: passager['nom_complet'] as String? ?? 'Passager',
      passengerPhoto: passager['avatar_url'] as String? ??
          'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
      passengerRating: (passager['note_moyenne'] as num?)?.toDouble() ?? 4.8,
      passengerPhone: passager['telephone'] as String? ?? '+237 600000000',
      pickupPoint: json['lieu_prise_en_charge'] as String? ?? 'Départ',
      dropoffPoint: json['lieu_depot'] as String? ?? 'Arrivée',
      seatsRequested: (json['nombre_places'] as num?)?.toInt() ?? 1,
      priceTotal: (json['prix_total'] as num?)?.toInt() ?? 0,
      status: json['statut'] as String? ?? 'pending',
      timestamp: json['timestamp'] as String? ?? 'En direct',
    );
  }

  final String id;

  final String rideId;

  final String passengerId;

  final String passengerName;

  final String passengerPhoto;

  final double passengerRating;

  final String passengerPhone;

  final String pickupPoint;

  final String dropoffPoint;

  final int seatsRequested;

  final int priceTotal;

  String status;

  final String timestamp;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rideId': rideId,
      'passengerId': passengerId,
      'passengerName': passengerName,
      'passengerPhoto': passengerPhoto,
      'passengerRating': passengerRating,
      'passengerPhone': passengerPhone,
      'pickupPoint': pickupPoint,
      'dropoffPoint': dropoffPoint,
      'seatsRequested': seatsRequested,
      'priceTotal': priceTotal,
      'status': status,
      'timestamp': timestamp,
    };
  }
}
