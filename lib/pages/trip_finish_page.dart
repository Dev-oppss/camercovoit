import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:covoit/globals/app_state.dart';
import 'package:covoit/integrations/supabase_service.dart';
import 'package:go_router/go_router.dart';

@NowaGenerated()
class TripFinishPage extends StatefulWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const TripFinishPage({super.key});

  @override
  State<TripFinishPage> createState() {
    return _TripFinishPageState();
  }
}

@NowaGenerated()
class _TripFinishPageState extends State<TripFinishPage> {
  String _selectedPaymentMethod = 'momo';

  bool _isPaid = false;

  bool _isSubmittingPayment = false;

  bool _isSubmittingRating = false;

  int _rating = 5;

  final TextEditingController _commentController = TextEditingController();

  final List<String> _selectedTags = [];

  final List<String> _availableTags = [
    'Conduite prudente 🚗',
    'Véhicule très propre ✨',
    'Ponctuel ⏰',
    'Chauffeur sympathique 😊',
    'Axe direct 🛣️',
  ];

  Future<void> _processPayment(AppState appState) async {
    setState(() => _isSubmittingPayment = true);
    try {
      final demandeId = appState.activeRequest?.id ?? 'dem_1';
      await SupabaseService().createPaiement(
        demandeId: demandeId,
        montant: 3500,
        modePaiement: _selectedPaymentMethod,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmittingPayment = false;
        _isPaid = true;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _isSubmittingPayment = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text('Erreur création paiement: ${e.toString()}'),
        ),
      );
    }
  }

  Future<void> _submitRating(AppState appState) async {
    setState(() => _isSubmittingRating = true);
    try {
      final user = appState.user;
      final rideId = appState.activeTrackingRide?.id ?? 'trajet_1';
      final driverId = appState.activeTrackingRide?.driverId ?? 'drv_1';
      final comment = _selectedTags.isNotEmpty
          ? '${_selectedTags.join(', ')} | ${_commentController.text.trim()}'
          : _commentController.text.trim();
      await SupabaseService().insertNotation(
        trajetId: rideId,
        evaluateurId: user.id,
        evalueId: driverId,
        note: _rating,
        commentaire: comment,
      );
      if (!mounted) {
        return;
      }
      appState.clearActiveTracking();
      GoRouter.of(context).go('/main');
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _isSubmittingRating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text('Erreur envoi avis: ${e.toString()}'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fin de trajet'),
        backgroundColor: const Color(0xFF534AB7),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: !_isPaid
                ? _buildPaymentSection(appState)
                : _buildRatingSection(appState),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentSection(AppState appState) {
    return Column(
      key: const ValueKey('payment'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Récapitulatif du paiement',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Choisissez votre moyen de paiement préféré (enregistré avec statut en_attente dans Supabase).',
          style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Trajet Douala ➔ Yaoundé',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '1 place',
                    style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                  ),
                ],
              ),
              const Divider(height: 24),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Montant de la course',
                    style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                  ),
                  Text(
                    '3,500 FCFA',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Frais de service CamerCovoit',
                    style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                  ),
                  Text(
                    '0 FCFA (Offre de lancement)',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF10B981),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Total à régler',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  Text(
                    '3,500 FCFA',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF534AB7),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          'Moyen de paiement',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 12),
        _buildPaymentOptionTile(
          id: 'momo',
          title: 'MTN Mobile Money',
          subtitle: 'Paiement direct via USSD (*126#)',
          iconText: '🟡 MoMo',
        ),
        const SizedBox(height: 10),
        _buildPaymentOptionTile(
          id: 'orange',
          title: 'Orange Money',
          subtitle: 'Paiement sécurisé (*150#)',
          iconText: '🟠 OM',
        ),
        const SizedBox(height: 10),
        _buildPaymentOptionTile(
          id: 'cash',
          title: 'Espèces (Cash)',
          subtitle: 'Remise en mains propres au chauffeur',
          iconText: '💵 Cash',
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD85A30),
            ),
            onPressed: _isSubmittingPayment
                ? null
                : () => _processPayment(appState),
            child: _isSubmittingPayment
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text('Confirmer et Payer 3,500 FCFA'),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentOptionTile({
    required String id,
    required String title,
    required String subtitle,
    required String iconText,
  }) {
    final isSelected = _selectedPaymentMethod == id;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = id;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF534AB7)
                : const Color(0xFFE2E8F0),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                iconText,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF534AB7)
                      : const Color(0xFFCBD5E1),
                  width: 2,
                ),
                color: isSelected
                    ? const Color(0xFF534AB7)
                    : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingSection(AppState appState) {
    return Column(
      key: const ValueKey('rating'),
      children: [
        const SizedBox(height: 10),
        Container(
          width: 80,
          height: 80,
          decoration: const BoxDecoration(
            color: Color(0xFF10B981),
            shape: BoxShape.circle,
            boxShadow: const [
              BoxShadow(
                color: Color(0x3310B981),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(Icons.check_rounded, color: Colors.white, size: 48),
        ),
        const SizedBox(height: 20),
        const Text(
          'Demande de paiement enregistrée !',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Statut en_attente. Merci d\'avoir voyagé avec CamerCovoit. Évaluez votre expérience.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            final starNumber = index + 1;
            return IconButton(
              iconSize: 36,
              icon: Icon(
                starNumber <= _rating
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                color: const Color(0xFFF59E0B),
              ),
              onPressed: () {
                setState(() {
                  _rating = starNumber;
                });
              },
            );
          }),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: _availableTags.map((tag) {
            final isSelected = _selectedTags.contains(tag);
            return FilterChip(
              label: Text(tag),
              selected: isSelected,
              selectedColor: const Color(0xFF534AB7).withValues(alpha: 0.15),
              checkmarkColor: const Color(0xFF534AB7),
              labelStyle: TextStyle(
                color: isSelected
                    ? const Color(0xFF534AB7)
                    : const Color(0xFF334155),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              onSelected: (val) {
                setState(() {
                  if (val) {
                    _selectedTags.add(tag);
                  } else {
                    _selectedTags.remove(tag);
                  }
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _commentController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Ajoutez un commentaire sur le trajet (optionnel)...',
          ),
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF534AB7),
            ),
            onPressed: _isSubmittingRating
                ? null
                : () => _submitRating(appState),
            child: _isSubmittingRating
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text('Envoyer mon avis et retourner à l\'accueil'),
          ),
        ),
      ],
    );
  }
}
