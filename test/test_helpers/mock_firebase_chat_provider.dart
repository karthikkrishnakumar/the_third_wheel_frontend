import 'package:flutter/foundation.dart';
import 'package:the_third_wheel_frontend/models/message.dart';
import 'package:the_third_wheel_frontend/models/chat_room.dart';
import 'package:uuid/uuid.dart';

class MockFirebaseChatProvider with ChangeNotifier {
  final Map<String, List<Message>> _messages = {};
  final Map<String, bool> _typingStatus = {};
  final Map<String, bool> _presenceStatus = {};
  
  // Mock data for testing
  final List<ChatRoom> mockChatRooms = [
    ChatRoom(id: '1', name: 'Test Room 1', participants: ['user1', 'user2']),
    ChatRoom(id: '2', name: 'Test Room 2', participants: ['user1', 'user3']),
  ];

  // Mock methods
  Stream<List<Message>> getMessages(String chatRoomId) {
    final messages = _messages[chatRoomId] ?? [];
    // Sort messages by createdAt timestamp in ascending order
    messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return Stream.value(messages);
  }

  Future<void> sendMessage({
    required String chatRoomId,
    required String senderId,
    required String content,
    String senderName = 'Test User',
    String senderType = 'user',
    String messageType = 'text',
  }) async {
    final message = Message(
      id: const Uuid().v4(),
      senderId: senderId,
      senderName: senderName,
      senderType: senderType,
      content: content,
      messageType: messageType,
      isRead: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    _messages.putIfAbsent(chatRoomId, () => []).add(message);
    notifyListeners();
  }

  void setTypingStatus(String chatRoomId, String userId, bool isTyping) {
    _typingStatus['$chatRoomId-$userId'] = isTyping;
    notifyListeners();
  }

  bool isTyping(String chatRoomId, String userId) {
    return _typingStatus['$chatRoomId-$userId'] ?? false;
  }

  void setPresence(String userId, bool isOnline) {
    _presenceStatus[userId] = isOnline;
    notifyListeners();
  }

  bool isUserOnline(String userId) {
    return _presenceStatus[userId] ?? false;
  }

  Future<List<ChatRoom>> getChatRooms(String userId) async {
    return mockChatRooms
        .where((room) => room.participants.contains(userId))
        .toList();
  }

  // Helper methods for testing
  void addMockMessages(String chatRoomId, List<Message> messages) {
    _messages[chatRoomId] = [...messages];
  }
  
  void clear() {
    _messages.clear();
    _typingStatus.clear();
    _presenceStatus.clear();
  }
}
