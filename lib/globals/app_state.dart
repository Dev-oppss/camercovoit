import 'package:flutter/material.dart';
import 'package:covoit/globals/themes.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:covoit/models/user_profile.dart';
import 'package:covoit/models/ride_offer.dart';
import 'package:covoit/models/ride_request.dart';
import 'package:covoit/models/chat_message.dart';
import 'package:covoit/models/notification_item.dart';
import 'package:provider/provider.dart';

@NowaGenerated()
class AppState extends ChangeNotifier {
  AppState();

  factory AppState.of(BuildContext context, {bool listen = true}) {
    return Provider.of<AppState>(context, listen: listen);
  }

  ThemeData _theme = lightTheme;

  ThemeData get theme {
    return _theme;
  }

  UserProfile user = UserProfile(
    id: '',
    name: '',
    phone: '',
    role: 'passager',
    cniNumber: '',
    isCniUploaded: false,
    isCniVerified: false,
    rating: 5,
    totalTrips: 0,
    vehicleModel: '',
    vehicleColor: '',
    vehiclePlate: '',
    isCarteGriseUploaded: false,
    isDriverVerified: false,
    totalSeats: 3,
  );

  String departureSearch = 'Douala';

  String arrivalSearch = 'Yaoundé';

  String selectedLanguage = 'Français';

  bool isDataSaverEnabled = true;

  RideOffer? activeTrackingRide;

  RideRequest? activeRequest;

  List<RideOffer> rideOffers = [];

  List<RideRequest> rideRequests = [];

  List<ChatMessage> chatMessages = [];

  List<NotificationItem> notifications = [];

  void changeTheme(ThemeData theme) {
    _theme = theme;
    notifyListeners();
  }

  void setUserRole(String newRole) {
    user.role = newRole;
    notifyListeners();
  }

  void updateProfile({
    String? name,
    String? phone,
    String? cniNumber,
    bool? isCniUploaded,
    String? vehicleModel,
    String? vehicleColor,
    String? vehiclePlate,
    int? totalSeats,
  }) {
    if (name != null) {
      user.name = name;
    }
    if (phone != null) {
      user.phone = phone;
    }
    if (cniNumber != null) {
      user.cniNumber = cniNumber;
    }
    if (isCniUploaded != null) {
      user.isCniUploaded = isCniUploaded;
    }
    if (vehicleModel != null) {
      user.vehicleModel = vehicleModel;
    }
    if (vehicleColor != null) {
      user.vehicleColor = vehicleColor;
    }
    if (vehiclePlate != null) {
      user.vehiclePlate = vehiclePlate;
    }
    if (totalSeats != null) {
      user.totalSeats = totalSeats;
    }
    notifyListeners();
  }

  void submitDriverVerification() {
    user.isCarteGriseUploaded = true;
    user.isVerificationPending = true;
    notifyListeners();
  }

  void setSearchLocations(String dep, String arr) {
    departureSearch = dep;
    arrivalSearch = arr;
    notifyListeners();
  }

  void setUser(UserProfile profile) {
    user = profile;
    notifyListeners();
  }

  void setRideOffers(List<RideOffer> offers) {
    rideOffers = offers;
    notifyListeners();
  }

  void setRideRequests(List<RideRequest> requests) {
    rideRequests = requests;
    notifyListeners();
  }

  void setChatMessages(List<ChatMessage> messages) {
    chatMessages = messages;
    notifyListeners();
  }

  void setNotifications(List<NotificationItem> notifs) {
    notifications = notifs;
    notifyListeners();
  }

  void setActiveTrackingRide(RideOffer? ride) {
    activeTrackingRide = ride;
    notifyListeners();
  }

  void setActiveRequest(RideRequest? request) {
    activeRequest = request;
    notifyListeners();
  }

  void createRideOffer({
    required String departure,
    required String arrival,
    required String departureTime,
    required int pricePerSeat,
    required int availableSeats,
  }) {
    final newOffer = RideOffer(
      id: 'ride_${DateTime.now().millisecondsSinceEpoch}',
      driverId: user.id,
      driverName: user.name,
      driverPhoto:
          user.avatarUrl ??
          'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
      driverRating: user.rating,
      driverPhone: user.phone,
      vehicleModel: user.vehicleModel,
      vehicleColor: user.vehicleColor,
      vehiclePlate: user.vehiclePlate,
      departureCity: departure.split(' ').first,
      departurePoint: departure,
      arrivalCity: arrival.split(' ').first,
      arrivalPoint: arrival,
      departureTime: departureTime,
      pricePerSeat: pricePerSeat,
      availableSeats: availableSeats,
      totalSeats: availableSeats,
      matchPercentage: 99,
      distanceKm: 240,
      status: 'active',
    );
    rideOffers.insert(0, newOffer);
    notifyListeners();
  }

  void sendRideRequest(RideOffer ride) {
    final req = RideRequest(
      id: 'req_${DateTime.now().millisecondsSinceEpoch}',
      rideId: ride.id,
      passengerId: user.id,
      passengerName: user.name,
      passengerPhoto:
          user.avatarUrl ??
          'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
      passengerRating: user.rating,
      passengerPhone: user.phone,
      pickupPoint: ride.departurePoint,
      dropoffPoint: ride.arrivalPoint,
      seatsRequested: 1,
      priceTotal: ride.pricePerSeat,
      status: 'accepted',
      timestamp: 'A l\'instant',
    );
    activeRequest = req;
    activeTrackingRide = ride;
    notifications.insert(
      0,
      NotificationItem(
        id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Réservation envoyée',
        message:
            'Votre demande pour le trajet vers ${ride.arrivalPoint} a été acceptée.',
        timeAgo: 'À l\'instant',
        type: 'trip',
      ),
    );
    notifyListeners();
  }

  void acceptRideRequest(RideRequest req) {
    req.status = 'accepted';
    notifications.insert(
      0,
      NotificationItem(
        id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Passager accepté',
        message: 'Vous avez accepté la demande de ${req.passengerName}.',
        timeAgo: 'À l\'instant',
        type: 'request',
      ),
    );
    notifyListeners();
  }

  void rejectRideRequest(RideRequest req) {
    req.status = 'rejected';
    notifyListeners();
  }

  void addChatMessage(String rideId, String text) {
    chatMessages.add(
      ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        rideId: rideId,
        senderId: user.id,
        senderName: user.name,
        text: text,
        time:
            '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
        isMe: true,
      ),
    );
    notifyListeners();
  }

  void markNotificationsRead() {
    for (var n in notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void toggleDataSaver(bool val) {
    isDataSaverEnabled = val;
    notifyListeners();
  }

  void changeLanguage(String lang) {
    selectedLanguage = lang;
    notifyListeners();
  }

  void clearActiveTracking() {
    activeTrackingRide = null;
    activeRequest = null;
    notifyListeners();
  }
}
