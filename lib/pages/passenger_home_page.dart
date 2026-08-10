import 'package:flutter/material.dart';
import 'package:covoit/models/ride_offer.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:covoit/integrations/supabase_service.dart';
import 'package:covoit/globals/app_state.dart';
import 'package:go_router/go_router.dart';

@NowaGenerated()
class PassengerHomePage extends StatefulWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const PassengerHomePage({super.key});

  @override
  State<PassengerHomePage> createState() {
    return _PassengerHomePageState();
  }
}

@NowaGenerated()
class _PassengerHomePageState extends State<PassengerHomePage> {
  final TextEditingController _departureController = TextEditingController(
    text: 'Douala - Akwa',
  );

  final TextEditingController _arrivalController = TextEditingController(
    text: 'Yaoundé - Bastos',
  );

  bool _isLoading = true;

  String? _errorMessage;

  List<RideOffer> _matchingOffers = [];

  @override
  void initState() {
    super.initState();
    _fetchMatchingTrajets();
  }

  Future<void> _fetchMatchingTrajets() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final rawList = await SupabaseService().getTrajetsMatching();
      if (!mounted) {
        return;
      }
      final offers = rawList.map((data) {
        final chauffeur = data['profiles'] as Map<String, dynamic>? ?? {};
        return RideOffer(
          id: data['id'].toString() ?? '',
          driverId: data['chauffeur_id'].toString() ?? '',
          driverName: chauffeur['nom_complet'] as String? ?? 'Chauffeur',
          driverPhoto:
              chauffeur['avatar_url'] as String? ??
              'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
          driverRating: (chauffeur['note_moyenne'] as num?)?.toDouble() ?? 4.9,
          driverPhone: chauffeur['telephone'] as String? ?? '+237 600000000',
          vehicleModel: 'Véhicule vérifié',
          vehicleColor: '',
          vehiclePlate: '',
          departureCity: (data['depart_nom'] as String? ?? 'Douala')
              .split(' ')
              .first,
          departurePoint: data['depart_nom'] as String? ?? 'Douala - Akwa',
          arrivalCity: (data['arrivee_nom'] as String? ?? 'Yaoundé')
              .split(' ')
              .first,
          arrivalPoint: data['arrivee_nom'] as String? ?? 'Yaoundé - Bastos',
          departureTime: data['date_depart'] as String? ?? 'Aujourd\'hui',
          pricePerSeat: (data['prix_par_place'] as num?)?.toInt() ?? 3500,
          availableSeats: (data['places_disponibles'] as num?)?.toInt() ?? 1,
          totalSeats: (data['places_totales'] as num?)?.toInt() ?? 4,
          matchPercentage: 98,
          distanceKm: 240,
          status: data['statut'] as String? ?? 'active',
        );
      }).toList();
      setState(() {
        _matchingOffers = offers;
        _isLoading = false;
      });
      final appState = AppState.of(context, listen: false);
      appState.rideOffers = offers;
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = 'Erreur lors du chargement: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _orderDriver(RideOffer offer) async {
    final appState = AppState.of(context, listen: false);
    final user = appState.user;
    try {
      final currentUser = SupabaseService().getCurrentUser();
      final passengerId = currentUser?.id ?? user.id;
      await SupabaseService().createDemande(
        trajetId: offer.id,
        passagerId: passengerId,
        pickupPoint: offer.departurePoint,
        dropoffPoint: offer.arrivalPoint,
        seatsRequested: 1,
        priceTotal: offer.pricePerSeat,
      );
      if (!mounted) {
        return;
      }
      appState.sendRideRequest(offer);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF534AB7),
          content: Text(
            'Demande enregistrée dans Supabase pour ${offer.driverName} !',
          ),
          action: SnackBarAction(
            label: 'Voir suivi',
            textColor: Colors.white,
            onPressed: () {
              GoRouter.of(context).push('/trip-tracking');
            },
          ),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text('Échec de la commande: ${e.toString()}'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    final displayedOffers = _matchingOffers;
    final hasOffers = displayedOffers.isNotEmpty;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFF534AB7),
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
                            radius: 18,
                            backgroundImage: NetworkImage(
                              'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bonjour, ${appState.user.name.split(' ').first}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const Text(
                                'Passager vérifié CNI 🇨🇲',
                                style: TextStyle(
                                  fontSize: 11,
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
                            Icon(Icons.verified, color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Text(
                              'Mode Passager',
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
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.my_location,
                              color: Color(0xFF534AB7),
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _departureController,
                                decoration: const InputDecoration(
                                  hintText: 'Lieu de départ',
                                  isDense: true,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                                onSubmitted: (_) => _fetchMatchingTrajets(),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 16, thickness: 0.8),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: Color(0xFFD85A30),
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _arrivalController,
                                decoration: const InputDecoration(
                                  hintText: 'Destination',
                                  isDense: true,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                                onSubmitted: (_) => _fetchMatchingTrajets(),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.swap_vert,
                                color: Color(0xFF534AB7),
                              ),
                              onPressed: () {
                                final temp = _departureController.text;
                                _departureController.text =
                                    _arrivalController.text;
                                _arrivalController.text = temp;
                                _fetchMatchingTrajets();
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (_errorMessage != null)
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: Colors.red.shade800, fontSize: 13),
                ),
              ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: hasOffers
                    ? const Color(0xFF10B981).withValues(alpha: 0.1)
                    : const Color(0xFFF59E0B).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: hasOffers
                      ? const Color(0xFF10B981).withValues(alpha: 0.3)
                      : const Color(0xFFF59E0B).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    hasOffers ? Icons.navigation : Icons.search,
                    color: hasOffers
                        ? const Color(0xFF10B981)
                        : const Color(0xFFB45309),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      hasOffers
                          ? '${displayedOffers.length} chauffeurs trouvés via trajets_matching.'
                          : 'Aucun chauffeur disponible sur cet itinéraire direct.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: hasOffers
                            ? const Color(0xFF065F46)
                            : const Color(0xFFB45309),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh, size: 18),
                    onPressed: _fetchMatchingTrajets,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Chauffeurs sur votre route',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  Text(
                    '${displayedOffers.length} trouvés',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF534AB7),
                      ),
                    )
                  : !hasOffers
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF534AB7,
                              ).withValues(alpha: 0.08),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.directions_car_outlined,
                              size: 54,
                              color: Color(0xFF534AB7),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Aucun chauffeur sur cet itinéraire pour l\'instant',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Aucun conducteur n\'a encore publié de départ correspondant à votre recherche dans Supabase.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF64748B),
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 28),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD85A30),
                              ),
                              icon: const Icon(Icons.refresh, size: 18),
                              label: const Text('Actualiser la recherche'),
                              onPressed: _fetchMatchingTrajets,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: displayedOffers.length,
                      itemBuilder: (context, index) {
                        final offer = displayedOffers[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(
                              color: Color(0xFFE2E8F0),
                              width: 0.8,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 22,
                                      backgroundImage: NetworkImage(
                                        offer.driverPhoto,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                offer.driverName,
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF1A1A1A),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              const Icon(
                                                Icons.verified,
                                                size: 14,
                                                color: Color(0xFF534AB7),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.star,
                                                size: 14,
                                                color: Color(0xFFF59E0B),
                                              ),
                                              const SizedBox(width: 2),
                                              Text(
                                                '${offer.driverRating}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF1A1A1A),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFF10B981,
                                        ).withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '${offer.matchPercentage}% trajet',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF047857),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                const Divider(height: 1),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.schedule,
                                      size: 16,
                                      color: Color(0xFF64748B),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      offer.departureTime,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '${offer.availableSeats} ${offer.availableSeats > 1 ? 'places dispo' : 'place disponible'}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF475569),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.place_outlined,
                                      size: 16,
                                      color: Color(0xFF534AB7),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        '${offer.departurePoint} ➔ ${offer.arrivalPoint}',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF334155),
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${offer.pricePerSeat} FCFA',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF534AB7),
                                          ),
                                        ),
                                        const Text(
                                          'par passager',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFFD85A30,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 10,
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.send_rounded,
                                        size: 16,
                                      ),
                                      label: const Text('Commander'),
                                      onPressed: () => _orderDriver(offer),
                                    ),
                                  ],
                                ),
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
