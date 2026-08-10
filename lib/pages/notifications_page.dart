import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:covoit/globals/app_state.dart';
import 'package:covoit/integrations/supabase_service.dart';
import 'package:covoit/models/notification_item.dart';

@NowaGenerated()
class NotificationsPage extends StatefulWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() {
    return _NotificationsPageState();
  }
}

@NowaGenerated()
class _NotificationsPageState extends State<NotificationsPage> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    final appState = AppState.of(context, listen: false);
    final user = appState.user;
    try {
      final currentUser = SupabaseService().getCurrentUser();
      final userId = currentUser?.id ?? user.id;
      final rawList = await SupabaseService().getNotifications(userId);
      if (!mounted) {
        return;
      }
      final notifs = rawList
          .map(
            (n) => NotificationItem(
              id: n['id'].toString() ?? '',
              title:
                  n['titre'] as String? ??
                  n['title'] as String? ??
                  'Notification',
              message: n['message'] as String? ?? n['contenu'] as String? ?? '',
              timeAgo: 'Récemment',
              isRead: n['est_lu'] as bool? ?? n['isRead'] as bool? ?? false,
              type: n['type'] as String? ?? 'system',
            ),
          )
          .toList();
      setState(() {
        appState.notifications = notifs;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _markAllRead(AppState appState) async {
    final currentUser = SupabaseService().getCurrentUser();
    final userId = currentUser?.id ?? appState.user.id;
    try {
      await SupabaseService().markNotificationsRead(userId);
      if (!mounted) {
        return;
      }
      appState.markNotificationsRead();
      setState(() {});
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: const Color(0xFF534AB7),
        actions: [
          TextButton(
            onPressed: () => _markAllRead(appState),
            child: const Text(
              'Tout marquer comme lu',
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF534AB7)),
              )
            : appState.notifications.isEmpty
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(
                      Icons.notifications_off_outlined,
                      size: 48,
                      color: Color(0xFF94A3B8),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Aucune notification dans Supabase pour le moment',
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: appState.notifications.length,
                itemBuilder: (context, index) {
                  final notif = appState.notifications[index];
                  IconData icon = Icons.notifications_active;
                  Color iconBg = const Color(0xFF534AB7);
                  if (notif.type == 'trip') {
                    icon = Icons.directions_car;
                    iconBg = const Color(0xFF10B981);
                  } else if (notif.type == 'request') {
                    icon = Icons.person_add_alt_1;
                    iconBg = const Color(0xFFD85A30);
                  } else if (notif.type == 'payment') {
                    icon = Icons.account_balance_wallet;
                    iconBg = const Color(0xFF185FA5);
                  }
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: notif.isRead
                          ? Colors.white
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: notif.isRead
                            ? const Color(0xFFE2E8F0)
                            : const Color(0xFF534AB7).withValues(alpha: 0.3),
                        width: notif.isRead ? 1 : 1.5,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: iconBg.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(icon, color: iconBg, size: 20),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    notif.title,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: notif.isRead
                                          ? FontWeight.w600
                                          : FontWeight.bold,
                                      color: const Color(0xFF1A1A1A),
                                    ),
                                  ),
                                  Text(
                                    notif.timeAgo,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                notif.message,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF64748B),
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!notif.isRead) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF534AB7),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
