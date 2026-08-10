import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:covoit/globals/app_state.dart';
import 'package:covoit/integrations/supabase_service.dart';
import 'dart:typed_data';
import 'package:go_router/go_router.dart';

@NowaGenerated({'auto-width': 389, 'auto-height': 808})
class ProfileCompletionPage extends StatefulWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const ProfileCompletionPage({super.key});

  @override
  State<ProfileCompletionPage> createState() {
    return _ProfileCompletionPageState();
  }
}

@NowaGenerated()
class _ProfileCompletionPageState extends State<ProfileCompletionPage> {
  final TextEditingController _nameController = TextEditingController(
    text: 'Samuel Eto\'o',
  );

  final TextEditingController _cniController = TextEditingController(
    text: '10849204921',
  );

  bool _isCniUploaded = false;

  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    final isDriver = appState.user.role == 'chauffeur';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complétion du profil'),
        backgroundColor: const Color(0xFF534AB7),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Informations personnelles',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Ces informations garantissent la sécurité et la confiance sur le réseau.',
                style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 28),
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: const Color(
                        0xFF534AB7,
                      ).withValues(alpha: 0.1),
                      backgroundImage: const NetworkImage(
                        'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Color(0xFF534AB7),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom et Prénom (comme sur la CNI)',
                  hintText: 'Ex: Samuel Eto\'o',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _cniController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Numéro de Carte Nationale d\'Identité (CNI)',
                  hintText: 'Ex: 10849204921',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _isCniUploaded
                        ? const Color(0xFF10B981)
                        : const Color(0xFFE2E8F0),
                    width: _isCniUploaded ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _isCniUploaded
                            ? const Color(0xFF10B981).withValues(alpha: 0.1)
                            : const Color(0xFF534AB7).withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isCniUploaded ? Icons.check_circle : Icons.upload_file,
                        color: _isCniUploaded
                            ? const Color(0xFF10B981)
                            : const Color(0xFF534AB7),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isCniUploaded
                                ? 'Photo de la CNI téléversée'
                                : 'Uploader la photo de CNI',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _isCniUploaded
                                ? 'Document recto/verso bien lisible'
                                : 'Format JPG, PNG ou PDF (Max 5Mo)',
                            style: const TextStyle(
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
                          _isCniUploaded = !_isCniUploaded;
                        });
                      },
                      child: Text(
                        _isCniUploaded ? 'Modifier' : 'Ajouter',
                        style: TextStyle(
                          color: _isCniUploaded
                              ? const Color(0xFF64748B)
                              : const Color(0xFF534AB7),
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
                  onPressed: _isLoading ? null : _saveProfile,
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          isDriver
                              ? 'Étape suivante (Véhicule)'
                              : 'Valider mon profil',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void>? _saveProfile() async {
    final name = _nameController.text.trim();
    final cni = _cniController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez entrer votre nom et prénom.')),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      final currentUser = SupabaseService().getCurrentUser();
      final userId =
          currentUser?.id ?? 'user_${DateTime.now().millisecondsSinceEpoch}';
      String cniPhotoPath = '';
      if (_isCniUploaded) {
        final sampleBytes = Uint8List.fromList(
          List.generate(100, (i) => i % 256),
        );
        cniPhotoPath = await SupabaseService().uploadCniDocument(
          userId,
          sampleBytes,
        );
      }
      final appState = AppState.of(context, listen: false);
      final isDriver = appState.user.role == 'chauffeur';
      await SupabaseService().updateProfile(
        userId: userId,
        nomComplet: name,
        cniNumero: cni,
        cniPhotoPath: cniPhotoPath,
        role: isDriver ? 'chauffeur' : 'passager',
      );
      if (!mounted) {
        return;
      }
      appState.updateProfile(
        name: name,
        cniNumber: cni,
        isCniUploaded: _isCniUploaded,
      );
      setState(() => _isLoading = false);
      if (isDriver) {
        GoRouter.of(context).push('/driver-completion');
      } else {
        GoRouter.of(context).go('/main');
      }
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text('Erreur lors de la mise à jour: ${e.toString()}'),
        ),
      );
    }
  }
}
