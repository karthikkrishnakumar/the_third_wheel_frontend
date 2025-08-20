import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../providers/auth_provider.dart';
import '../../providers/firebase_chat_provider.dart';
import '../../models/chat.dart';
import '../../utils/theme.dart';

class FirebaseChatListScreen extends StatefulWidget {
  const FirebaseChatListScreen({super.key});

  @override
  State<FirebaseChatListScreen> createState() => _FirebaseChatListScreenState();
}

class _FirebaseChatListScreenState extends State<FirebaseChatListScreen> {
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _chats = [];

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  Future<void> _loadChats() async {
    final chatProvider = context.read<FirebaseChatProvider>();
    final authProvider = context.read<AuthProvider>();
    
    setState(() => _isLoading = true);

    try {
      await chatProvider.updateUserPresence(true);
      
      chatProvider.getUserChatRooms(authProvider.user?.id ?? '').listen((event) {
        if (event.snapshot.value != null) {
          final Map<dynamic, dynamic> chatRooms = event.snapshot.value as Map<dynamic, dynamic>;
          final List<Map<String, dynamic>> chatList = [];
          
          chatRooms.forEach((key, value) {
            if (value != null) {
              chatList.add({'id': key, ...value});
            }
          });
          
          setState(() {
            _chats = chatList;
            _isLoading = false;
          });
        }
      }, onError: (error) {
        setState(() {
          _error = 'Failed to load chats';
          _isLoading = false;
        });
      });
    } catch (e) {
      setState(() {
        _error = 'An error occurred';
        _isLoading = false;
      });
    }
  }

  String _formatTime(dynamic timestamp) {
    if (timestamp == null) return '';
    DateTime dateTime;
    if (timestamp is int) dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    else if (timestamp is Map && timestamp['_seconds'] != null) {
      dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp['_seconds'] * 1000);
    } else return '';
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    
    if (messageDate == today) return DateFormat('h:mm a').format(dateTime);
    return DateFormat('MMM d').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadChats,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _chats.isEmpty
                  ? const Center(child: Text('No chats found'))
                  : ListView.builder(
                      itemCount: _chats.length,
                      itemBuilder: (context, index) {
                        final chat = _chats[index];
                        final participants = chat['participantNames'] ?? {};
                        final currentUserId = context.read<AuthProvider>().user?.id;
                        final otherParticipants = Map<String, String>.from(participants)
                          ..removeWhere((key, _) => key == currentUserId);
                        final title = otherParticipants.values.join(', ');
                        
                        return ListTile(
                          leading: CircleAvatar(child: Text(title[0].toUpperCase())),
                          title: Text(title),
                          subtitle: Text(chat['lastMessage'] ?? 'No messages yet'),
                          trailing: Text(_formatTime(chat['lastMessageTime'])),
                          onTap: () => context.push(
                            '/chat/${chat['id']}',
                            extra: {'title': title},
                          ),
                        );
                      },
                    ),
    );
  }
}
