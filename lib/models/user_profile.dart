import 'package:nowa_runtime/nowa_runtime.dart';

@NowaGenerated()
class UserProfile {
  UserProfile({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.avatarUrl,
    this.cniNumber,
    this.isCniUploaded = false,
    this.isCniVerified = false,
    this.rating = 4.8,
    this.totalTrips = 12,
    this.vehicleModel = 'Toyota Yaris',
    this.vehicleColor = 'Gris Argent',
    this.vehiclePlate = 'LT 482 AK',
    this.isCarteGriseUploaded = false,
    this.isDriverVerified = false,
    this.isVerificationPending = false,
    this.totalSeats = 3,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      role: json['role'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      cniNumber: json['cniNumber'] as String?,
      isCniUploaded: json['isCniUploaded'] as bool? ?? false,
      isCniVerified: json['isCniVerified'] as bool? ?? false,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      totalTrips: json['totalTrips'] as int? ?? 12,
      vehicleModel: json['vehicleModel'] as String? ?? 'Toyota Yaris',
      vehicleColor: json['vehicleColor'] as String? ?? 'Gris Argent',
      vehiclePlate: json['vehiclePlate'] as String? ?? 'LT 482 AK',
      isCarteGriseUploaded: json['isCarteGriseUploaded'] as bool? ?? false,
      isDriverVerified: json['isDriverVerified'] as bool? ?? false,
      isVerificationPending: json['isVerificationPending'] as bool? ?? false,
      totalSeats: json['totalSeats'] as int? ?? 3,
    );
  }

  factory UserProfile.fromSupabase(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      name: json['nom_complet'] as String? ?? json['name'] as String? ?? '',
      phone: json['telephone'] as String? ?? json['phone'] as String? ?? '',
      role: json['role'] as String? ?? 'passager',
      avatarUrl: json['avatar_url'] as String?,
      cniNumber: json['cni_numero'] as String?,
      isCniUploaded: json['cni_photo_path'] as String? != null,
      isCniVerified: json['is_cni_verified'] as bool? ?? false,
      rating: (json['note_moyenne'] as num?)?.toDouble() ?? 4.8,
      totalTrips: json['total_trips'] as int? ?? 12,
      vehicleModel: json['vehicule_modele'] as String? ?? 'Toyota Yaris',
      vehicleColor: json['vehicule_couleur'] as String? ?? 'Gris Argent',
      vehiclePlate:
          json['vehicule_immatriculation'] as String? ?? 'LT 482 AK',
      isCarteGriseUploaded: json['carte_grise_path'] as String? != null,
      isDriverVerified: json['is_driver_verified'] as bool? ?? false,
      isVerificationPending: json['is_verification_pending'] as bool? ?? false,
      totalSeats: json['total_seats'] as int? ?? 3,
    );
  }

  final String id;

  String name;

  String phone;

  String role;

  String? avatarUrl;

  String? cniNumber;

  bool isCniUploaded;

  bool isCniVerified;

  double rating;

  int totalTrips;

  String vehicleModel;

  String vehicleColor;

  String vehiclePlate;

  bool isCarteGriseUploaded;

  bool isDriverVerified;

  bool isVerificationPending;

  int totalSeats;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'role': role,
      'avatarUrl': avatarUrl,
      'cniNumber': cniNumber,
      'isCniUploaded': isCniUploaded,
      'isCniVerified': isCniVerified,
      'rating': rating,
      'totalTrips': totalTrips,
      'vehicleModel': vehicleModel,
      'vehicleColor': vehicleColor,
      'vehiclePlate': vehiclePlate,
      'isCarteGriseUploaded': isCarteGriseUploaded,
      'isDriverVerified': isDriverVerified,
      'isVerificationPending': isVerificationPending,
      'totalSeats': totalSeats,
    };
  }
}
