import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:covoit/integrations/supabase_service.dart';
import 'package:covoit/globals/app_state.dart';
import 'package:go_router/go_router.dart';

@NowaGenerated()
class AuthPage extends StatefulWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() {
    return _AuthPageState();
  }
}

@NowaGenerated()
class _AuthPageState extends State<AuthPage> {
  final TextEditingController _phoneController = TextEditingController(
    text: '6 95 12 34 56',
  );

  final TextEditingController _otpController = TextEditingController();

  bool _codeSent = false;

  bool _isLoading = false;

  Future<void>? _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final response = await SupabaseService().signInWithGoogle();
      final user = response.user ?? SupabaseService().getCurrentUser();
      if (user != null && mounted) {
        final profile = await SupabaseService().getProfileModel(user.id);
        final appState = AppState.of(context, listen: false);
        if (profile != null) {
          appState.setUser(profile);
          appState.setUserRole(profile.role);
          if (profile.name.isNotEmpty) {
            GoRouter.of(context).go('/main');
            return;
          }
        }

        if (user.userMetadata != null) {
          appState.updateProfile(
            name: user.userMetadata['full_name'] as String? ??
                user.userMetadata['name'] as String? ??
                appState.user.name,
            phone: appState.user.phone,
          );
        }
        GoRouter.of(context).push('/role-select');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red.shade700,
            content: Text('Connexion Google échouée: ${e.toString()}'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void>? _sendOtp() async {
    final rawPhone = _phoneController.text.trim();
    if (rawPhone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez entrer un numéro de téléphone valide.'),
        ),
      );
      return;
    }
    final fullPhone = rawPhone.startsWith('+') ? rawPhone : '+237${rawPhone}';
    setState(() {
      _isLoading = true;
    });
    try {
      await SupabaseService().signInWithOtp(fullPhone);
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
        _codeSent = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Code SMS envoyé au ${fullPhone}')),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text('Échec de l\'envoi SMS: ${e.toString()}'),
        ),
      );
    }
  }

  Future<void>? _verifyOtp() async {
    final rawPhone = _phoneController.text.trim();
    final fullPhone = rawPhone.startsWith('+') ? rawPhone : '+237${rawPhone}';
    final code = _otpController.text.trim();
    if (code.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez entrer un code à 6 chiffres.')),
      );
      return;
    }
    setState(() {
      _isLoading = true;
    });
    try {
      final response = await SupabaseService().verifyOtp(fullPhone, code);
      if (!mounted) {
        return;
      }
      final user = response.user ?? SupabaseService().getCurrentUser();
      if (user != null) {
        final profile = await SupabaseService().getProfileModel(user.id);
        if (!mounted) {
          return;
        }
        final appState = AppState.of(context, listen: false);
        appState.updateProfile(phone: fullPhone);
        if (profile != null) {
          appState.setUser(profile);
          appState.setUserRole(profile.role);
          if (profile.name.isNotEmpty) {
            GoRouter.of(context).go('/main');
            return;
          }
        }
        GoRouter.of(context).push('/role-select');
      }
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text('Code incorrect ou expiré: ${e.toString()}'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connexion / Inscription'),
        backgroundColor: const Color(0xFF534AB7),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: const Color(0xFF534AB7).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.phone_android,
                  size: 36,
                  color: Color(0xFF534AB7),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _codeSent ? 'Vérification du code' : 'Entrez votre numéro',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _codeSent
                    ? 'Un code à 6 chiffres a été envoyé par SMS au +237 ${_phoneController.text}'
                    : 'Un code de confirmation SMS vous sera envoyé pour sécuriser votre compte.',
                style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 28),
              if (!_codeSent) ...[
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 15,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Row(
                        children: const [
                          Text('🇨🇲', style: TextStyle(fontSize: 20)),
                          SizedBox(width: 6),
                          Text(
                            '+237',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          hintText: '6 XX XX XX XX',
                          labelText: 'Numéro de téléphone',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Row(
                  children: const [
                    Icon(
                      Icons.lock_outline,
                      size: 16,
                      color: Color(0xFF64748B),
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Vos données sont protégées et ne sont jamais partagées',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _sendOtp,
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Recevoir le code SMS'),
                  ),
                ),
              ] else ...[
                TextField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 6,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 8,
                  ),
                  decoration: const InputDecoration(
                    hintText: '123456',
                    labelText: 'Code de confirmation',
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _codeSent = false;
                    });
                  },
                  child: const Text('Changer de numéro de téléphone'),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _verifyOtp,
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Continuer'),
                  ),
                ),
              ],
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    foregroundColor: const Color(0xFF1F2937),
                    backgroundColor: Colors.white,
                  ),
                  icon: const Icon(
                    Icons.g_mobiledata,
                    size: 24,
                    color: Color(0xFF1F2937),
                  ),
                  label: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Color(0xFF1F2937),
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Se connecter avec Google',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                  onPressed: _isLoading ? null : _signInWithGoogle,
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(
                      Icons.play_circle_outline,
                      size: 16,
                      color: Color(0xFF534AB7),
                    ),
                    label: const Text(
                      'Mode démo (Aperçu du design)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    onPressed: () {
                      final appState = AppState.of(context, listen: false);
                      appState.updateProfile(
                        name: 'Passager Démo',
                        phone: '+237 695 12 34 56',
                      );
                      appState.setUserRole('passager');
                      GoRouter.of(context).go('/main');
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
