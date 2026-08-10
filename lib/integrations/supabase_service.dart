import 'dart:typed_data';

import 'package:latlong2/latlong.dart';
import 'package:geocoding/geocoding.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:covoit/globals/app_constants.dart';
import 'package:covoit/models/chat_message.dart';
import 'package:covoit/models/notification_item.dart';
import 'package:covoit/models/ride_offer.dart';
import 'package:covoit/models/user_profile.dart';

@NowaGenerated()
class SupabaseService {
  SupabaseService._();

  factory SupabaseService() {
    return _instance;
  }

  static final SupabaseService _instance = SupabaseService._();

  Future initialize() async {
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      anonKey: AppConstants.supabaseAnonKey,
    );
  }

  Future<AuthResponse> signIn(String email, String password) async {
    return Supabase.instance.client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signUp(String email, String password) async {
    return Supabase.instance.client.auth.signUp(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await Supabase.instance.client.auth.signOut();
  }

  Future<void> signInWithOtp(String phone) async {
    await Supabase.instance.client.auth.signInWithOtp(phone: phone);
  }

  Future<AuthResponse> signInWithGoogle() async {
    return Supabase.instance.client.auth.signInWithOAuth(
      provider: Provider.google,
      redirectTo: AppConstants.supabaseRedirectUrl,
    );
  }

  Future<AuthResponse> verifyOtp(String phone, String token) async {
    return await Supabase.instance.client.auth.verifyOTP(
      phone: phone,
      token: token,
      type: OtpType.sms,
    );
  }

  User? getCurrentUser() {
    return Supabase.instance.client.auth.currentUser;
  }

  Future<Map<String, dynamic>?> getProfile(String userId) async {
    try {
      final res = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      return res;
    } catch (_) {
      return null;
    }
  }

  Future<UserProfile?> getProfileModel(String userId) async {
    final rawProfile = await getProfile(userId);
    if (rawProfile == null) {
      return null;
    }
    return UserProfile.fromSupabase(rawProfile);
  }

  Future<List<RideOffer>> getTrajetsMatching({
    double departLat = 4.0511,
    double departLng = 9.7679,
    double arriveeLat = 3.848,
    double arriveeLng = 11.5021,
    int rayonMetres = 5000,
  }) async {
    try {
      final res = await Supabase.instance.client.rpc(
        'trajets_matching',
        params: {
          'p_depart': 'POINT(${departLng} ${departLat})',
          'p_arrivee': 'POINT(${arriveeLng} ${arriveeLat})',
          'p_rayon_metres': rayonMetres,
        },
      );
      if (res is List) {
        return res
            .cast<Map<String, dynamic>>()
            .map(RideOffer.fromSupabase)
            .toList();
      }
      return [];
    } catch (_) {
      try {
        final res = await Supabase.instance.client
            .from('trajets')
            .select('*, profiles!chauffeur_id(*)')
            .eq('statut', 'programme');
        return (res as List)
            .cast<Map<String, dynamic>>()
            .map(RideOffer.fromSupabase)
            .toList();
      } catch (_) {
        return [];
      }
    }
  }

  Future<LatLng?> geocodeAddress(String address) async {
    if (address.isEmpty) {
      return null;
    }
    try {
      final locations = await locationFromAddress(address);
      if (locations.isEmpty) {
        return null;
      }
      final location = locations.first;
      return LatLng(location.latitude, location.longitude);
    } catch (_) {
      return null;
    }
  }

  Future<List<RideOffer>> getTrajetsMatchingByAddresses({
    required String departAddress,
    required String arriveeAddress,
    int rayonMetres = 5000,
  }) async {
    final departLocation = await geocodeAddress(departAddress);
    final arriveeLocation = await geocodeAddress(arriveeAddress);

    return getTrajetsMatching(
      departLat: departLocation?.latitude ?? 4.0511,
      departLng: departLocation?.longitude ?? 9.7679,
      arriveeLat: arriveeLocation?.latitude ?? 3.848,
      arriveeLng: arriveeLocation?.longitude ?? 11.5021,
      rayonMetres: rayonMetres,
    );
  }

  Future<List<NotificationItem>> getNotificationsModel(String userId) async {
    try {
      final res = await Supabase.instance.client
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return (res as List)
          .cast<Map<String, dynamic>>()
          .map(NotificationItem.fromSupabase)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<ChatMessage>> getMessagesForRide(String trajetId) async {
    try {
      final currentUserId = getCurrentUser()?.id ?? '';
      final res = await Supabase.instance.client
          .from('messages')
          .select()
          .eq('trajet_id', trajetId)
          .order('created_at', ascending: true);
      return (res as List)
          .cast<Map<String, dynamic>>()
          .map((json) => ChatMessage.fromSupabase(json, currentUserId))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> updateProfile({
    required String userId,
    String? nomComplet,
    String? cniNumero,
    String? cniPhotoPath,
    String? role,
    String? telephone,
  }) async {
    final Map<String, dynamic> updates = {};
    if (nomComplet != null) {
      updates['nom_complet'] = nomComplet;
    }
    if (cniNumero != null) {
      updates['cni_numero'] = cniNumero;
    }
    if (cniPhotoPath != null) {
      updates['cni_photo_path'] = cniPhotoPath;
    }
    if (role != null) {
      updates['role'] = role;
    }
    if (telephone != null) {
      updates['telephone'] = telephone;
    }
    if (updates.isNotEmpty) {
      await Supabase.instance.client
          .from('profiles')
          .update(updates)
          .eq('id', userId);
    }
  }

  Future<String> uploadCniDocument(String userId, List<int> bytes) async {
    final path = '${userId}/cni.jpg';
    await Supabase.instance.client.storage
        .from('cni-documents')
        .uploadBinary(
          path,
          Uint8List.fromList(bytes),
          fileOptions: const FileOptions(upsert: true),
        );
    return Supabase.instance.client.storage
        .from('cni-documents')
        .getPublicUrl(path);
  }

  Future<String> uploadCarteGrise(String userId, List<int> bytes) async {
    final path = '${userId}/carte_grise.jpg';
    await Supabase.instance.client.storage
        .from('vehicule-documents')
        .uploadBinary(
          path,
          Uint8List.fromList(bytes),
          fileOptions: const FileOptions(upsert: true),
        );
    return Supabase.instance.client.storage
        .from('vehicule-documents')
        .getPublicUrl(path);
  }

  Future<Map<String, dynamic>> insertVehicule({
    required String userId,
    required String marqueModele,
    required String couleur,
    required String immatriculation,
    required int nombrePlaces,
    String? carteGrisePath,
  }) async {
    final res = await Supabase.instance.client
        .from('vehicules')
        .insert({
          'chauffeur_id': userId,
          'marque_modele': marqueModele,
          'couleur': couleur,
          'immatriculation': immatriculation,
          'nombre_places': nombrePlaces,
          'carte_grise_path': carteGrisePath,
        })
        .select()
        .single();
    return res;
  }

  Future<Map<String, dynamic>?> getVehicule(String userId) async {
    try {
      final res = await Supabase.instance.client
          .from('vehicules')
          .select()
          .eq('chauffeur_id', userId)
          .maybeSingle();
      return res;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> createTrajet({
    required String chauffeurId,
    required String departNom,
    required String arriveeNom,
    double departLat = 4.0511,
    double departLng = 9.7679,
    double arriveeLat = 3.848,
    double arriveeLng = 11.5021,
    required String dateDepart,
    required int prixParPlace,
    required int placesDisponibles,
    required int placesTotales,
  }) async {
    final res = await Supabase.instance.client
        .from('trajets')
        .insert({
          'chauffeur_id': chauffeurId,
          'depart_nom': departNom,
          'arrivee_nom': arriveeNom,
          'depart': 'POINT(${departLng} ${departLat})',
          'arrivee': 'POINT(${arriveeLng} ${arriveeLat})',
          'date_depart': dateDepart,
          'prix_par_place': prixParPlace,
          'places_disponibles': placesDisponibles,
          'places_totales': placesTotales,
          'statut': 'programme',
        })
        .select()
        .single();
    return res;
  }

  Future<Map<String, dynamic>> createDemande({
    required String trajetId,
    required String passagerId,
    required String pickupPoint,
    required String dropoffPoint,
    required int seatsRequested,
    required int priceTotal,
  }) async {
    final res = await Supabase.instance.client
        .from('demandes')
        .insert({
          'trajet_id': trajetId,
          'passager_id': passagerId,
          'lieu_prise_en_charge': pickupPoint,
          'lieu_depot': dropoffPoint,
          'nombre_places': seatsRequested,
          'prix_total': priceTotal,
          'statut': 'en_attente',
        })
        .select()
        .single();
    return res;
  }

  Future<void> accepterDemande(String demandeId) async {
    try {
      await Supabase.instance.client.rpc(
        'accepter_demande',
        params: {'p_demande_id': demandeId},
      );
    } catch (_) {
      await Supabase.instance.client
          .from('demandes')
          .update({'statut': 'acceptee'})
          .eq('id', demandeId);
    }
  }

  Future<void> refuserDemande(String demandeId) async {
    await Supabase.instance.client
        .from('demandes')
        .update({'statut': 'refusee'})
        .eq('id', demandeId);
  }

  Future<Map<String, dynamic>> createPaiement({
    required String demandeId,
    required int montant,
    required String modePaiement,
  }) async {
    final res = await Supabase.instance.client
        .from('paiements')
        .insert({
          'demande_id': demandeId,
          'montant': montant,
          'mode_paiement': modePaiement,
          'statut': 'en_attente',
        })
        .select()
        .single();
    return res;
  }

  Future<void> insertNotation({
    required String trajetId,
    required String evaluateurId,
    required String evalueId,
    required int note,
    String? commentaire,
  }) async {
    await Supabase.instance.client.from('notations').insert({
      'trajet_id': trajetId,
      'evaluateur_id': evaluateurId,
      'evalue_id': evalueId,
      'note': note,
      'commentaire': commentaire,
    });
  }

  Future<List<Map<String, dynamic>>> getNotifications(String userId) async {
    try {
      final res = await Supabase.instance.client
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(res);
    } catch (_) {
      return [];
    }
  }

  Future<void> markNotificationsRead(String userId) async {
    try {
      await Supabase.instance.client
          .from('notifications')
          .update({'est_lu': true})
          .eq('user_id', userId);
    } catch (_) {}
  }

  Future<List<Map<String, dynamic>>> getMessages(String trajetId) async {
    try {
      final res = await Supabase.instance.client
          .from('messages')
          .select()
          .eq('trajet_id', trajetId)
          .order('created_at', ascending: true);
      return List<Map<String, dynamic>>.from(res);
    } catch (_) {
      return [];
    }
  }

  Future<void> sendMessage({
    required String trajetId,
    required String expediteurId,
    required String text,
  }) async {
    await Supabase.instance.client.from('messages').insert({
      'trajet_id': trajetId,
      'expediteur_id': expediteurId,
      'contenu': text,
    });
  }

  RealtimeChannel subscribeLocationBroadcast(
    void Function(double lat, double lng) onLocation,
  ) {
    final channel = Supabase.instance.client.channel('location_tracking');
    channel.onBroadcast(
      event: 'location',
      callback:
          ((payload) {
                if (payload is Map) {
                  final lat = (payload['lat'] as num?)?.toDouble() ?? 4.0511;
                  final lng = (payload['lng'] as num?)?.toDouble() ?? 9.7679;
                  onLocation(lat, lng);
                }
              })
              as dynamic,
    );
    channel.subscribe();
    return channel;
  }

  Future<void> sendLocationBroadcast(
    RealtimeChannel channel,
    double lat,
    double lng,
  ) async {
    try {
      await channel.sendBroadcastMessage(
        event: 'location',
        payload: {
          'lat': lat,
          'lng': lng,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
    } catch (_) {}
  }
}
