import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:covoit/integrations/supabase_service.dart';
import 'package:covoit/globals/app_state.dart';
import 'package:go_router/go_router.dart';

@NowaGenerated()
class TripTrackingPage extends StatefulWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const TripTrackingPage({super.key});

  @override
  State<TripTrackingPage> createState() {
    return _TripTrackingPageState();
  }
}

@NowaGenerated()
class _TripTrackingPageState extends State<TripTrackingPage> {
  RealtimeChannel? _locationChannel;
  StreamSubscription<Position>? _positionSubscription;
  final MapController _mapController = MapController();

  double _driverLat = 4.0511;
  double _driverLng = 9.7679;
  bool _locationPermissionGranted = false;

  @override
  void initState() {
    super.initState();
    _initBroadcastChannel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initLocationTracking();
    });
  }

  Future<void> _initLocationTracking() async {
    final appState = AppState.of(context);
    final isDriver = appState.user.role == 'chauffeur';
    if (!isDriver) {
      return;
    }

    final granted = await _ensureLocationPermission();
    if (!mounted) {
      return;
    }

    setState(() {
      _locationPermissionGranted = granted;
    });

    if (!granted) {
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );
      _updateLocation(position.latitude, position.longitude, recenter: true);
    } catch (_) {}

    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 10,
      ),
    ).listen((position) {
      _updateLocation(position.latitude, position.longitude, recenter: true);
    }, onError: (_) {});
  }

  Future<bool> _ensureLocationPermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  void _updateLocation(double lat, double lng, {bool recenter = false}) {
    if (!mounted) {
      return;
    }

    setState(() {
      _driverLat = lat;
      _driverLng = lng;
    });

    if (recenter) {
      _mapController.move(LatLng(lat, lng), _mapController.zoom);
    }

    if (_locationChannel != null) {
      SupabaseService().sendLocationBroadcast(
        _locationChannel!,
        lat,
        lng,
      );
    }
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    if (_locationChannel != null) {
      Supabase.instance.client.removeChannel(_locationChannel!);
    }
    super.dispose();
  }

  void _broadcastCurrentPosition() async {
    if (!await _ensureLocationPermission()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Autorisez la localisation pour diffuser votre position en direct.',
            ),
          ),
        );
      }
      return;
    }

    if (_locationChannel != null) {
      SupabaseService().sendLocationBroadcast(
        _locationChannel!,
        _driverLat,
        _driverLng,
      );
    }
  }

  void _shareTripLink(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: const [
                Icon(Icons.share, color: Color(0xFF534AB7)),
                SizedBox(width: 10),
                Text(
                  'Partager le suivi en direct',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Vos proches pourront suivre votre position GPS en temps réel pendant le trajet.',
              style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Row(
                children: const [
                  Expanded(
                    child: Text(
                      'https://camercovoit.cm/track/tr_982410',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF534AB7),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Icon(Icons.copy, size: 18, color: Color(0xFF534AB7)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                    ),
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: const Text('WhatsApp'),
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Lien de suivi copié et prêt pour WhatsApp !',
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.sms_outlined),
                    label: const Text('SMS'),
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Lien envoyé par SMS à votre contact de sécurité.',
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    final isDriver = appState.user.role == 'chauffeur';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Suivi du trajet en cours (Realtime Broadcast)'),
        backgroundColor: const Color(0xFF534AB7),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareTripLink(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        center: LatLng(_driverLat, _driverLng),
                        zoom: 13,
                        minZoom: 3,
                        maxZoom: 18,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                          subdomains: const ['a', 'b', 'c'],
                          userAgentPackageName: 'cm.covoit.app',
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(_driverLat, _driverLng),
                              width: 52,
                              height: 52,
                              builder: (context) => const Icon(
                                Icons.location_on,
                                color: Color(0xFFD85A30),
                                size: 40,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 140,
                    left: 120,
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF534AB7),
                                  shape: BoxShape.circle,
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 8,
                                      offset: Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.directions_car,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                margin: const EdgeInsets.only(top: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  isDriver
                                      ? 'Moi (Diffusion Realtime)'
                                      : 'Chauffeur (Broadcast)',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          top: 240,
                          right: 110,
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFD85A30),
                                  shape: BoxShape.circle,
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 8,
                                      offset: Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.person_pin_circle,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                margin: const EdgeInsets.only(top: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Prise en charge GPS',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          top: 16,
                          left: 16,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFF10B981,
                                        ).withOpacity(0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.timer_outlined,
                                        color: Color(0xFF10B981),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Position GPS diffusée en direct',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF1A1A1A),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            isDriver
                                                ? 'Appuyez pour émettre votre position aux passagers'
                                                : 'Position reçue en temps réel via Supabase Broadcast',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Color(0xFF64748B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (isDriver)
                                      IconButton(
                                        icon: const Icon(
                                          Icons.my_location,
                                          color: Color(0xFF534AB7),
                                        ),
                                        onPressed: _broadcastCurrentPosition,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Coordonnées : ${_driverLat.toStringAsFixed(5)}, ${_driverLng.toStringAsFixed(5)}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF475569),
                                        ),
                                      ),
                                    ),
                                    if (isDriver && !_locationPermissionGranted)
                                      const Icon(
                                        Icons.warning_amber_rounded,
                                        color: Color(0xFFF97316),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isDriver && !_locationPermissionGranted)
                    Positioned(
                      bottom: 24,
                      left: 24,
                      right: 24,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFF59E0B)),
                        ),
                        child: const Text(
                          'Veuillez autoriser la localisation pour partager votre position GPS en direct.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundImage: NetworkImage(
                          isDriver
                              ? 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150'
                              : 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isDriver
                                  ? 'Passager : Aline Kamden'
                                  : 'Chauffeur : Emmanuel Nkoum',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isDriver
                                  ? '1 place réservée • Akwa Nord'
                                  : 'Toyota Yaris sedan • LT 302 BC',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(
                            0xFF534AB7,
                          ).withValues(alpha: 0.1),
                        ),
                        icon: const Icon(Icons.phone, color: Color(0xFF534AB7)),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Appel téléphonique vers le contact...',
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(
                            0xFF185FA5,
                          ).withValues(alpha: 0.1),
                        ),
                        icon: const Icon(
                          Icons.message,
                          color: Color(0xFF185FA5),
                        ),
                        onPressed: () {
                          GoRouter.of(context).push('/chat');
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.share, size: 18),
                          label: const Text('Partager'),
                          onPressed: () => _shareTripLink(context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD85A30),
                          ),
                          icon: const Icon(
                            Icons.check_circle_outline,
                            size: 18,
                          ),
                          label: const Text('Terminer le trajet'),
                          onPressed: () {
                            GoRouter.of(context).push('/trip-finish');
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
