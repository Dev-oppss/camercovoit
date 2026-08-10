import 'package:flutter/material.dart';
import 'dart:async';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:covoit/globals/app_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:covoit/models/chat_message.dart';
import 'package:covoit/integrations/supabase_service.dart';

@NowaGenerated()
class ChatPage extends StatefulWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() {
    return _ChatPageState();
  }
}

@NowaGenerated()
class _ChatPageState extends State<ChatPage> {
  final TextEditingController _msgController = TextEditingController();

  StreamSubscription? _messagesSub;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialMessages();
    _subscribeToMessages();
  }

  @override
  void dispose() {
    _messagesSub?.cancel();
    super.dispose();
  }

  Future<void> _loadInitialMessages() async {
    final appState = AppState.of(context, listen: false);
    final rideId = appState.activeTrackingRide?.id ?? 'ride_1';
    try {
      final messages = await SupabaseService().getMessagesForRide(rideId);
      if (!mounted) {
        return;
      }
      setState(() {
        appState.setChatMessages(messages);
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _subscribeToMessages() {
    try {
      final appState = AppState.of(context, listen: false);
      final rideId = appState.activeTrackingRide?.id ?? 'ride_1';
      _messagesSub = Supabase.instance.client
          .from('messages')
          .select()
          .eq('trajet_id', rideId)
          .stream(primaryKey: ['id'])
          .listen(
            (data) {
              if (!mounted) {
                return;
              }
              final currentUserId = appState.user.id;
              final list = List<Map<String, dynamic>>.from(data)
                  .map((m) => ChatMessage.fromSupabase(m, currentUserId))
                  .toList();
              setState(() {
                appState.setChatMessages(list);
                _isLoading = false;
              });
            },
            onError: (_) {
              if (mounted) {
                setState(() => _isLoading = false);
              }
            },
          );
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _sendMessage(AppState appState) async {
    final text = _msgController.text.trim();
    if (text.isEmpty) {
      return;
    }
    final rideId = appState.activeTrackingRide?.id ?? 'ride_1';
    final user = appState.user;
    _msgController.clear();
    try {
      await SupabaseService().sendMessage(
        trajetId: rideId,
        expediteurId: user.id,
        text: text,
      );
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text('Erreur envoi message: ${e.toString()}'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: const [
            CircleAvatar(
              radius: 16,
              backgroundImage: NetworkImage(
                'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
              ),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Messagerie du trajet',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  'En direct via Supabase Realtime',
                  style: TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: const Color(0xFF534AB7),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 48,
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: const Color(0xFFF1F5F9),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _quickReplyChip(appState, 'Je suis au point de RDV 📍'),
                  _quickReplyChip(appState, 'J\'arrive dans 5 minutes 🏃'),
                  _quickReplyChip(
                    appState,
                    'Pouvez-vous m\'attendre 2 min ? ⏳',
                  ),
                  _quickReplyChip(
                    appState,
                    'Quel est le modèle du véhicule ? 🚗',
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
                  : appState.chatMessages.isEmpty
                  ? const Center(
                      child: Text(
                        'Aucun message pour le moment. Écrivez ci-dessous.',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: appState.chatMessages.length,
                      itemBuilder: (context, index) {
                        final msg = appState.chatMessages[index];
                        return Align(
                          alignment: msg.isMe
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(context).size.width * 0.75,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: msg.isMe
                                  ? const Color(0xFF534AB7)
                                  : Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(16),
                                topRight: const Radius.circular(16),
                                bottomLeft: Radius.circular(msg.isMe ? 16 : 2),
                                bottomRight: Radius.circular(msg.isMe ? 2 : 16),
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (!msg.isMe) ...[
                                  Text(
                                    msg.senderName,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF185FA5),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                ],
                                Text(
                                  msg.text,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: msg.isMe
                                        ? Colors.white
                                        : const Color(0xFF1A1A1A),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Align(
                                  alignment: Alignment.bottomRight,
                                  child: Text(
                                    msg.time,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: msg.isMe
                                          ? Colors.white70
                                          : const Color(0xFF94A3B8),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      decoration: InputDecoration(
                        hintText: 'Écrire un message...',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFFAFAFA),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(appState),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: const Color(0xFF534AB7),
                    child: IconButton(
                      icon: const Icon(
                        Icons.send,
                        color: Colors.white,
                        size: 18,
                      ),
                      onPressed: () => _sendMessage(appState),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickReplyChip(AppState appState, String text) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(text, style: const TextStyle(fontSize: 12)),
        backgroundColor: Colors.white,
        side: const BorderSide(color: Color(0xFFCBD5E1)),
        onPressed: () {
          _msgController.text = text;
          _sendMessage(appState);
        },
      ),
    );
  }
}
