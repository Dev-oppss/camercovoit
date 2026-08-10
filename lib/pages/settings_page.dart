import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:covoit/globals/app_state.dart';
import 'package:covoit/integrations/supabase_service.dart';
import 'package:go_router/go_router.dart';

@NowaGenerated()
class SettingsPage extends StatefulWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() {
    return _SettingsPageState();
  }
}

@NowaGenerated()
class _SettingsPageState extends State<SettingsPage> {
  bool _pushNotifs = true;

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
        backgroundColor: const Color(0xFF534AB7),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Préférences de l\'application',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.language, color: Color(0xFF534AB7)),
                title: const Text('Langue / Language'),
                subtitle: Text(appState.selectedLanguage),
                trailing: DropdownButton<String>(
                  value: appState.selectedLanguage,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(
                      value: 'Français',
                      child: Text('Français 🇫🇷'),
                    ),
                    DropdownMenuItem(
                      value: 'English',
                      child: Text('English 🇬🇧'),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      appState.changeLanguage(val!);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: SwitchListTile(
                secondary: const Icon(
                  Icons.data_saver_on,
                  color: Color(0xFF10B981),
                ),
                title: const Text('Mode Économie de Données'),
                subtitle: const Text(
                  'Compresser les cartes et images pour connexions faibles (3G/2G)',
                ),
                value: appState.isDataSaverEnabled,
                activeTrackColor: const Color(0xFF10B981),
                onChanged: (val) {
                  appState.toggleDataSaver(val);
                },
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: SwitchListTile(
                secondary: const Icon(
                  Icons.notifications_active_outlined,
                  color: Color(0xFF185FA5),
                ),
                title: const Text('Notifications Push'),
                subtitle: const Text(
                  'Rappels de trajet, demandes et messages instantanés',
                ),
                value: _pushNotifs,
                activeTrackColor: const Color(0xFF185FA5),
                onChanged: (val) {
                  setState(() {
                    _pushNotifs = val;
                  });
                },
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Sécurité & Légal',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.security, color: Color(0xFF534AB7)),
                title: const Text('Charte de Sécurité CamerCovoit'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Vérification systématique de CNI et traçabilité GPS des trajets.',
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.help_outline,
                  color: Color(0xFF534AB7),
                ),
                title: const Text('Centre d\'aide & Support WhatsApp'),
                subtitle: const Text('+237 6 95 00 00 00'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Ouverture du support WhatsApp CamerCovoit...',
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  side: BorderSide(color: Colors.red.shade300),
                ),
                icon: const Icon(Icons.logout),
                label: const Text('Se déconnecter'),
                onPressed: () async {
                  await SupabaseService().signOut();
                  if (context.mounted) {
                    GoRouter.of(context).go('/splash');
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
