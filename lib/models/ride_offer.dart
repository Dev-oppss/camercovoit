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

  factory RideOffer.fromSupabase(Map<String, dynamic> json) {
    final chauffeur = json['profiles'] as Map<String, dynamic>? ?? {};
    return RideOffer(
      id: json['id']?.toString() ?? '',
      driverId: json['chauffeur_id']?.toString() ?? '',
      driverName: chauffeur['nom_complet'] as String? ?? 'Chauffeur',
      driverPhoto: chauffeur['avatar_url'] as String? ??
          'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
      driverRating: (chauffeur['note_moyenne'] as num?)?.toDouble() ?? 4.8,
      driverPhone: chauffeur['telephone'] as String? ?? '+237 600000000',
      vehicleModel: json['vehicule_modele'] as String? ?? 'Véhicule vérifié',
      vehicleColor: json['vehicule_couleur'] as String? ?? '',
      vehiclePlate: json['vehicule_immatriculation'] as String? ?? '',
      departureCity: (json['depart_nom'] as String? ?? 'Douala').split(' ').first,
      departurePoint: json['depart_nom'] as String? ?? 'Douala - Akwa',
      arrivalCity: (json['arrivee_nom'] as String? ?? 'Yaoundé').split(' ').first,
      arrivalPoint: json['arrivee_nom'] as String? ?? 'Yaoundé - Bastos',
      departureTime: json['date_depart'] as String? ?? 'Aujourd\'hui',
      pricePerSeat: (json['prix_par_place'] as num?)?.toInt() ?? 3500,
      availableSeats: (json['places_disponibles'] as num?)?.toInt() ?? 1,
      totalSeats: (json['places_totales'] as num?)?.toInt() ?? 1,
      matchPercentage: 98,
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 0.0,
      status: json['statut'] as String? ?? 'active',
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
