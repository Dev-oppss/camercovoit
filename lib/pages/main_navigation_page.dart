import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:covoit/globals/app_state.dart';
import 'package:covoit/pages/driver_home_page.dart';
import 'package:covoit/pages/passenger_home_page.dart';
import 'package:covoit/pages/trip_tracking_page.dart';
import 'package:covoit/pages/chat_page.dart';
import 'package:covoit/pages/notifications_page.dart';
import 'package:covoit/pages/profile_page.dart';

@NowaGenerated()
class MainNavigationPage extends StatefulWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() {
    return _MainNavigationPageState();
  }
}

@NowaGenerated()
class _MainNavigationPageState extends State<MainNavigationPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    final isDriver = appState.user.role == 'chauffeur';
    final List<Widget> pages = [
      isDriver ? const DriverHomePage() : const PassengerHomePage(),
      const TripTrackingPage(),
      const ChatPage(),
      const NotificationsPage(),
      const ProfilePage(),
    ];
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: isDriver
              ? const Color(0xFF185FA5)
              : const Color(0xFF534AB7),
          unselectedItemColor: const Color(0xFF94A3B8),
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.explore_outlined),
              activeIcon: Icon(Icons.explore),
              label: 'Accueil',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.navigation_outlined),
              activeIcon: Icon(Icons.navigation),
              label: 'Suivi',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline),
              activeIcon: Icon(Icons.chat_bubble),
              label: 'Messages',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.notifications_none),
              activeIcon: Icon(Icons.notifications),
              label: 'Notifs',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
