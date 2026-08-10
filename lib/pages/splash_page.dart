import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:covoit/integrations/supabase_service.dart';
import 'package:covoit/globals/app_state.dart';
import 'package:go_router/go_router.dart';

@NowaGenerated()
class SplashPage extends StatefulWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() {
    return _SplashPageState();
  }
}

@NowaGenerated()
class _SplashPageState extends State<SplashPage> {
  final PageController _pageController = PageController();

  int _currentPage = 0;

  final List<Map<String, String>> _slides = [
    {
      'title': 'Covoiturage Sécurisé au Cameroun',
      'desc':
          'Identité des chauffeurs et passagers vérifiée avec la CNI. Voyagez l\'esprit tranquille.',
      'icon': 'shield',
    },
    {
      'title': 'Partagez Vos Trajets & Économisez',
      'desc':
          'Plusieurs passagers sur la même direction (ex: Douala - Yaoundé). Tarifs réduits et conviviaux.',
      'icon': 'directions_car',
    },
    {
      'title': 'Paiement Mobile Money Simplifié',
      'desc':
          'Payez facilement votre course via Orange Money, MTN Mobile Money ou en espèces à l\'arrivée.',
      'icon': 'account_balance_wallet',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF534AB7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.directions_car_filled,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'CamerCovoit',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF534AB7),
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: _slides.length,
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  IconData slideIcon = Icons.shield_outlined;
                  if (slide['icon'] == 'directions_car') {
                    slideIcon = Icons.directions_car_outlined;
                  } else if (slide['icon'] == 'account_balance_wallet') {
                    slideIcon = Icons.account_balance_wallet_outlined;
                  }
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF534AB7,
                            ).withValues(alpha: 0.08),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            slideIcon,
                            size: 60,
                            color: const Color(0xFF534AB7),
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          slide['title']!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          slide['desc']!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF64748B),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _slides.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? const Color(0xFF534AB7)
                        : const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD85A30),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () async {
                    if (_currentPage < _slides.length - 1) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                      );
                    } else {
                      final user = SupabaseService().getCurrentUser();
                      if (user != null) {
                        final profile = await SupabaseService().getProfile(
                          user.id,
                        );
                        if (mounted) {
                          if (profile != null &&
                              (profile?['nom_complet'] as String? ?? '')
                                  .isNotEmpty) {
                            final appState = AppState.of(
                              context,
                              listen: false,
                            );
                            appState.user.name = profile['nom_complet'];
                            appState.user.phone =
                                profile['telephone'] ?? user.phone ?? '';
                            appState.setUserRole(profile['role'] ?? 'passager');
                            GoRouter.of(context).go('/main');
                            return;
                          }
                        }
                      }
                      GoRouter.of(context).push('/auth');
                    }
                  },
                  child: Text(
                    _currentPage == _slides.length - 1
                        ? 'Commencer'
                        : 'Suivant',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
