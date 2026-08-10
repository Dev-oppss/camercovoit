import 'package:flutter/material.dart';
import 'dart:async';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:covoit/integrations/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:covoit/models/ride_request.dart';
import 'package:covoit/globals/app_state.dart';
import 'package:go_router/go_router.dart';

@NowaGenerated()
class DriverHomePage extends StatefulWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const DriverHomePage({super.key});

  @override
  State<DriverHomePage> createState() {
    return _DriverHomePageState();
  }
}

@NowaGenerated()
class _DriverHomePageState extends State<DriverHomePage> {
  StreamSubscription? _demandesSubscription;

  @override
  void initState() {
    super.initState();
    _subscribeToDemandes();
  }

  @override
  void dispose() {
    _demandesSubscription?.cancel();
    super.dispose();
  }

  void _subscribeToDemandes() {
    final currentUser = SupabaseService().getCurrentUser();
    if (currentUser == null) {
      return;
    }
    try {
      _demandesSubscription = Supabase.instance.client
          .from('demandes')
          .stream(primaryKey: ['id'])
          .listen((data) {
            if (!mounted) {
              return;
            }
            final requests = List<Map<String, dynamic>>.from(data)
                .map(RideRequest.fromSupabase)
                .toList();
            final appState = AppState.of(context, listen: false);
            setState(() {
              appState.setRideRequests(requests);
            });
          }, onError: (_) {});
    } catch (_) {}
  }

  void _showPublishRideModal(BuildContext context) {
    final departureController = TextEditingController(
      text: 'Douala - Rond-point Akwa',
    );
    final arrivalController = TextEditingController(
      text: 'Yaoundé - Carrefour Bastos',
    );
    final timeController = TextEditingController(text: 'Aujourd\'hui à 15h00');
    final priceController = TextEditingController(text: '3500');
    int selectedSeats = 3;
    bool isPublishing = false;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Démarrer un nouveau trajet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: departureController,
                decoration: const InputDecoration(
                  labelText: 'Point de départ (GPS réel)',
                  prefixIcon: Icon(Icons.my_location, color: Color(0xFF185FA5)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: arrivalController,
                decoration: const InputDecoration(
                  labelText: 'Destination finale',
                  prefixIcon: Icon(Icons.location_on, color: Color(0xFFD85A30)),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: timeController,
                      decoration: const InputDecoration(
                        labelText: 'Heure de départ',
                        prefixIcon: Icon(Icons.access_time),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Prix / place (FCFA)',
                        prefixIcon: Icon(Icons.monetization_on_outlined),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Places disponibles dans votre véhicule :',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(4, (index) {
                  final seatVal = index + 1;
                  final isSelected = selectedSeats == seatVal;
                  return ChoiceChip(
                    label: Text(
                      '${seatVal} ${seatVal == 1 ? 'place' : 'places'}',
                    ),
                    selected: isSelected,
                    selectedColor: const Color(0xFF185FA5),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF1A1A1A),
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (val) {
                      if (val) {
                        setModalState(() => selectedSeats = seatVal);
                      }
                    },
                  );
                }),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF185FA5),
                  ),
                  icon: isPublishing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.directions_car),
                  label: Text(
                    isPublishing ? 'Publication...' : 'Publier mon trajet',
                  ),
                  onPressed: isPublishing
                      ? null
                      : () async {
                          setModalState(() => isPublishing = true);
                          final departure = departureController.text.trim();
                          final arrival = arrivalController.text.trim();
                          final time = timeController.text.trim();
                          final price =
                              int.tryParse(priceController.text.trim()) ?? 3500;
                          final appState = AppState.of(context, listen: false);
                          final currentUser = SupabaseService().getCurrentUser();
                          final driverId = currentUser?.id ?? appState.user.id;
                          try {
                            final departCoordinates = await SupabaseService()
                                .geocodeAddress(departure);
                            final arriveeCoordinates = await SupabaseService()
                                .geocodeAddress(arrival);

                            if (departCoordinates == null || arriveeCoordinates == null) {
                              setModalState(() => isPublishing = false);
                              if (!context.mounted) {
                                return;
                              }
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: Colors.red.shade700,
                                  content: const Text(
                                    'Impossible de géocoder le départ ou la destination. Vérifiez l’adresse.',
                                  ),
                                ),
                              );
                              return;
                            }

                            await SupabaseService().createTrajet(
                              chauffeurId: driverId,
                              departNom: departure,
                              arriveeNom: arrival,
                              departLat: departCoordinates.latitude,
                              departLng: departCoordinates.longitude,
                              arriveeLat: arriveeCoordinates.latitude,
                              arriveeLng: arriveeCoordinates.longitude,
                              dateDepart: time,
                              prixParPlace: price,
                              placesDisponibles: selectedSeats,
                              placesTotales: selectedSeats,
                            );
                            appState.createRideOffer(
                              departure: departure,
                              arrival: arrival,
                              departureTime: time,
                              pricePerSeat: price,
                              availableSeats: selectedSeats,
                            );
                            if (!context.mounted) {
                              return;
                            }
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                backgroundColor: Color(0xFF185FA5),
                                content: Text(
                                  'Votre trajet est publié dans Supabase !',
                                ),
                              ),
                            );
                          } catch (e) {
                            setModalState(() => isPublishing = false);
                            if (!context.mounted) {
                              return;
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.red.shade700,
                                content: Text(
                                  'Erreur de publication: ${e.toString()}',
                                ),
                              ),
                            );
                          }
                        },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFF185FA5),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 20,
                            backgroundImage: NetworkImage(
                              'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                appState.user.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                '${appState.user.vehicleModel} • ${appState.user.vehiclePlate}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          children: const [
                            Icon(
                              Icons.directions_car,
                              color: Colors.white,
                              size: 14,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Mode Chauffeur',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD85A30),
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(
                        Icons.add_location_alt_rounded,
                        size: 22,
                      ),
                      label: const Text(
                        'Démarrer un trajet',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () => _showPublishRideModal(context),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Demandes reçues en temps réel',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD85A30).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${appState.rideRequests.where((r) => r.status == 'pending').length} en attente',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFD85A30),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: appState.rideRequests.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(
                            Icons.inbox_outlined,
                            size: 48,
                            color: Color(0xFF94A3B8),
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Aucune demande reçue pour le moment.',
                            style: TextStyle(color: Color(0xFF64748B)),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Démarrez un trajet pour être visible des passagers.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: appState.rideRequests.length,
                      itemBuilder: (context, index) {
                        final req = appState.rideRequests[index];
                        final isAccepted =
                            req.status == 'accepted' ||
                            req.status == 'acceptee';
                        final isRejected =
                            req.status == 'rejected' || req.status == 'refusee';
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundImage: NetworkImage(
                                        req.passengerPhoto,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            req.passengerName,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.star,
                                                size: 14,
                                                color: Color(0xFFF59E0B),
                                              ),
                                              const SizedBox(width: 2),
                                              Text(
                                                '${req.passengerRating}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                '• CNI Vérifiée',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.green.shade700,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '${req.priceTotal} FCFA',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF185FA5),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFAFAFA),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: const Color(0xFFF1F5F9),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.gps_fixed,
                                        size: 16,
                                        color: Color(0xFFD85A30),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Lieu de prise en charge (GPS) :',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                            Text(
                                              req.pickupPoint,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                if (isAccepted) ...[
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFF10B981,
                                      ).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.check_circle,
                                          color: Color(0xFF10B981),
                                          size: 18,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Demande acceptée — Position GPS transmise',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.green.shade800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ] else if (isRejected) ...[
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Center(
                                      child: Text(
                                        'Demande refusée',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ),
                                ] else ...[
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor:
                                                Colors.red.shade700,
                                            side: BorderSide(
                                              color: Colors.red.shade300,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 10,
                                            ),
                                          ),
                                          onPressed: () async {
                                            try {
                                              await SupabaseService()
                                                  .refuserDemande(req.id);
                                              if (!mounted) {
                                                return;
                                              }
                                              appState.rejectRideRequest(req);
                                            } catch (e) {
                                              if (!mounted) {
                                                return;
                                              }
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  backgroundColor:
                                                      Colors.red.shade700,
                                                  content: Text(
                                                    'Erreur refus: ${e.toString()}',
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                          child: const Text('Refuser'),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(
                                              0xFF10B981,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 10,
                                            ),
                                          ),
                                          onPressed: () async {
                                            try {
                                              await SupabaseService()
                                                  .accepterDemande(req.id);
                                              if (!mounted) {
                                                return;
                                              }
                                              appState.acceptRideRequest(req);
                                              GoRouter.of(
                                                context,
                                              ).push('/trip-tracking');
                                            } catch (e) {
                                              if (!mounted) {
                                                return;
                                              }
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  backgroundColor:
                                                      Colors.red.shade700,
                                                  content: Text(
                                                    'Erreur acceptation: ${e.toString()}',
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                          child: const Text('Accepter'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
