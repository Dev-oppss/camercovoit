import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:covoit/globals/app_state.dart';
import 'package:go_router/go_router.dart';

@NowaGenerated()
class RoleSelectPage extends StatefulWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const RoleSelectPage({super.key});

  @override
  State<RoleSelectPage> createState() {
    return _RoleSelectPageState();
  }
}

@NowaGenerated()
class _RoleSelectPageState extends State<RoleSelectPage> {
  String _selectedRole = 'passager';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choix du profil'),
        backgroundColor: const Color(0xFF534AB7),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Comment souhaitez-vous utiliser CamerCovoit ?',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Vous pourrez facilement basculer entre les modes plus tard depuis vos paramètres.',
                style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 32),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedRole = 'passager';
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _selectedRole == 'passager'
                          ? const Color(0xFF534AB7)
                          : const Color(0xFFE2E8F0),
                      width: _selectedRole == 'passager' ? 2 : 1,
                    ),
                    boxShadow: _selectedRole == 'passager'
                        ? [
                            BoxShadow(
                              color: const Color(
                                0xFF534AB7,
                              ).withValues(alpha: 0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF534AB7).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person_search,
                          color: Color(0xFF534AB7),
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Je suis Passager',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A1A),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Je cherche un trajet et je souhaite réserver une ou plusieurs places.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _selectedRole == 'passager'
                                ? const Color(0xFF534AB7)
                                : const Color(0xFFCBD5E1),
                            width: 2,
                          ),
                          color: _selectedRole == 'passager'
                              ? const Color(0xFF534AB7)
                              : Colors.transparent,
                        ),
                        child: _selectedRole == 'passager'
                            ? const Icon(
                                Icons.check,
                                size: 16,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedRole = 'chauffeur';
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _selectedRole == 'chauffeur'
                          ? const Color(0xFF185FA5)
                          : const Color(0xFFE2E8F0),
                      width: _selectedRole == 'chauffeur' ? 2 : 1,
                    ),
                    boxShadow: _selectedRole == 'chauffeur'
                        ? [
                            BoxShadow(
                              color: const Color(
                                0xFF185FA5,
                              ).withValues(alpha: 0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF185FA5).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.time_to_leave,
                          color: Color(0xFF185FA5),
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Je suis Chauffeur',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A1A),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'J\'ai un véhicule et je souhaite partager mes places sur mon trajet.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _selectedRole == 'chauffeur'
                                ? const Color(0xFF185FA5)
                                : const Color(0xFFCBD5E1),
                            width: 2,
                          ),
                          color: _selectedRole == 'chauffeur'
                              ? const Color(0xFF185FA5)
                              : Colors.transparent,
                        ),
                        child: _selectedRole == 'chauffeur'
                            ? const Icon(Icons.check, size: 16, color: Colors.white)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedRole == 'chauffeur'
                        ? const Color(0xFF185FA5)
                        : const Color(0xFFD85A30),
                  ),
                  onPressed: () {
                    final appState = AppState.of(context, listen: false);
                    appState.setUserRole(_selectedRole);
                    GoRouter.of(context).push('/profile-completion');
                  },
                  child: const Text('Continuer'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
