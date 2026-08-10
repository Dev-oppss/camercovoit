import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:covoit/integrations/supabase_service.dart';
import 'dart:typed_data';
import 'package:covoit/globals/app_state.dart';
import 'package:go_router/go_router.dart';

@NowaGenerated()
class DriverCompletionPage extends StatefulWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const DriverCompletionPage({super.key});

  @override
  State<DriverCompletionPage> createState() {
    return _DriverCompletionPageState();
  }
}

@NowaGenerated()
class _DriverCompletionPageState extends State<DriverCompletionPage> {
  final TextEditingController _modelController = TextEditingController(
    text: 'Toyota Yaris Sedan',
  );

  final TextEditingController _colorController = TextEditingController(
    text: 'Gris Argent',
  );

  final TextEditingController _plateController = TextEditingController(
    text: 'LT 482 AK',
  );

  int _seats = 3;

  bool _isCarteGriseUploaded = true;

  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Chauffeur'),
        backgroundColor: const Color(0xFF185FA5),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF185FA5).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF185FA5).withValues(alpha: 0.3),
                  ),
                ),
                child: const Row(
                  children: const [
                    Icon(Icons.hourglass_top_rounded, color: Color(0xFF185FA5)),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Statut : En attente de vérification',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF185FA5),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Vos documents seront vérifiés par l\'équipe sous 24h. Vous pouvez déjà publier des trajets.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Informations du véhicule',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _modelController,
                decoration: const InputDecoration(
                  labelText: 'Marque et Modèle du véhicule',
                  hintText: 'Ex: Toyota Yaris, Hyundai Accent',
                  prefixIcon: Icon(Icons.directions_car_outlined),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _colorController,
                      decoration: const InputDecoration(
                        labelText: 'Couleur',
                        hintText: 'Ex: Gris',
                        prefixIcon: Icon(Icons.color_lens_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _plateController,
                      decoration: const InputDecoration(
                        labelText: 'Immatriculation',
                        hintText: 'Ex: LT 482 AK',
                        prefixIcon: Icon(Icons.pin_outlined),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Nombre de places disponibles habituellement',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(4, (index) {
                  final seatCount = index + 1;
                  final isSelected = _seats == seatCount;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _seats = seatCount;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 70,
                      height: 50,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF185FA5)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF185FA5)
                              : const Color(0xFFCBD5E1),
                          width: leavesSelectedWidth(isSelected),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${seatCount} ${seatCount == 1 ? 'place' : 'places'}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF1A1A1A),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _isCarteGriseUploaded
                        ? const Color(0xFF10B981)
                        : const Color(0xFFE2E8F0),
                    width: _isCarteGriseUploaded ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _isCarteGriseUploaded
                            ? const Color(0xFF10B981).withValues(alpha: 0.1)
                            : const Color(0xFF185FA5).withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isCarteGriseUploaded
                            ? Icons.check_circle
                            : Icons.file_present_outlined,
                        color: _isCarteGriseUploaded
                            ? const Color(0xFF10B981)
                            : const Color(0xFF185FA5),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isCarteGriseUploaded
                                ? 'Carte Grise téléversée'
                                : 'Uploader la Carte Grise',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Papiers officiels du véhicule',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _isCarteGriseUploaded = !_isCarteGriseUploaded;
                        });
                      },
                      child: Text(
                        _isCarteGriseUploaded ? 'Modifier' : 'Ajouter',
                        style: TextStyle(
                          color: _isCarteGriseUploaded
                              ? const Color(0xFF64748B)
                              : const Color(0xFF185FA5),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD85A30),
                  ),
                  onPressed: _isLoading ? null : _saveVehicle,
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Finaliser et accéder à l\'accueil'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double leavesSelectedWidth(bool isSelected) {
    return isSelected ? 2 : 1;
  }

  Future<void>? _saveVehicle() async {
    final model = _modelController.text.trim();
    final color = _colorController.text.trim();
    final plate = _plateController.text.trim();
    if (model.isEmpty || plate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez remplir les informations du véhicule.'),
        ),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      final currentUser = SupabaseService().getCurrentUser();
      final userId =
          currentUser?.id ?? 'user_${DateTime.now().millisecondsSinceEpoch}';
      String carteGrisePath = '';
      if (_isCarteGriseUploaded) {
        final sampleBytes = Uint8List.fromList(
          List.generate(100, (i) => i % 256),
        );
        carteGrisePath = await SupabaseService().uploadCarteGrise(
          userId,
          sampleBytes,
        );
      }
      await SupabaseService().insertVehicule(
        userId: userId,
        marqueModele: model,
        couleur: color,
        immatriculation: plate,
        nombrePlaces: _seats,
        carteGrisePath: carteGrisePath,
      );
      if (!mounted) {
        return;
      }
      final appState = AppState.of(context, listen: false);
      appState.updateProfile(
        vehicleModel: model,
        vehicleColor: color,
        vehiclePlate: plate,
        totalSeats: _seats,
      );
      appState.submitDriverVerification();
      setState(() => _isLoading = false);
      GoRouter.of(context).go('/main');
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text('Erreur enregistrement véhicule: ${e.toString()}'),
        ),
      );
    }
  }
}
