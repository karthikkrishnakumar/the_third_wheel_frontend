import 'package:firebase_auth/firebase_auth.dart';
import '../models/message.dart';
import '../models/chat_room.dart';
import 'firebase_chat_service.dart';

class ChatService {
  final FirebaseChatService _firebaseService = firebaseChatService;
  
  // Stream of messages for a chat room
  Stream<List<Message>> getMessagesStream(String chatRoomId) {
    return _firebaseService
        .getMessagesStream(chatRoomId)
        .map((event) {
          if (event.snapshot.value == null) return [];
          
          final Map<dynamic, dynamic> messages = 
              event.snapshot.value as Map<dynamic, dynamic>;
          
          return messages.entries.map((entry) {
            return Message.fromJson({
              'id': entry.key,
              ...entry.value,
            });
          }).toList()
            ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
        });
  }

  // Send a message
  Future<void> sendMessage({
    required String chatRoomId,
    required String message,
    String? senderName,
    String? senderType = 'user',
    String? messageType = 'text',
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('User not authenticated');

    await _firebaseService.sendMessage(
      chatRoomId: chatRoomId,
      senderId: user.uid,
      message: message,
      senderName: senderName ?? user.displayName ?? 'Anonymous',
      senderType: senderType ?? 'user',
      messageType: messageType ?? 'text',
    );
  }

  // Update typing status
  Future<void> updateTypingStatus({
    required String chatRoomId,
    required String userId,
    required bool isTyping,
  }) async {
    await _firebaseService.updateTypingStatus(
      chatRoomId: chatRoomId,
      userId: userId,
      isTyping: isTyping,
    );
  }

  // Get typing status stream
  Stream<Map<String, bool>> getTypingStatusStream(String chatRoomId) {
    return _firebaseService.getTypingStatusStream(chatRoomId);
  }

  // Get user presence status
  Stream<bool> getUserPresence(String userId) {
    return _firebaseService.getUserPresence(userId);
  }

  // Update user presence
  Future<void> updatePresence(bool isOnline) async {
    await _firebaseService.updatePresence(isOnline);
  }

  // Get chat rooms for current user
  Stream<List<ChatRoom>> getChatRooms() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Stream.error(Exception('User not authenticated'));
    }
    
    return _firebaseService.getUserChatRooms(user.uid).handleError((error) {
      debugPrint('Error getting chat rooms: $error');
      throw error;
    });
  }
  
  // Get a single chat room by ID
  Future<ChatRoom?> getChatRoom(String chatRoomId) async {
    try {
      final rooms = await getChatRooms().first;
      return rooms.firstWhereOrNull((room) => room.id == chatRoomId);
    } catch (e) {
      debugPrint('Error getting chat room: $e');
      rethrow;
    }
  }

  // Create a new chat room
  Future<ChatRoom> createChatRoom({
    required String name,
    required List<String> participantIds,
    String? imageUrl,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('User not authenticated');
      
      // Ensure current user is in the participants
      final participants = Set<String>.from(participantIds)..add(user.uid);
      
      await _firebaseService.createChatRoom(
        name: name,
        participantIds: participants.toList(),
        createdBy: user.uid,
        imageUrl: imageUrl,
      );
      
      // Return the newly created chat room
      final rooms = await getChatRooms().first;
      return rooms.firstWhere((room) => 
        room.name == name && 
        Set<String>.from(room.participantIds).containsAll(participants)
      );
    } catch (e) {
      debugPrint('Error creating chat room: $e');
      rethrow;
    }
  }
  
  // Update chat room
  Future<void> updateChatRoom({
    required String chatRoomId,
    String? name,
    String? imageUrl,
  }) async {
    try {
      await _firebaseService.updateChatRoom(
        chatRoomId: chatRoomId,
        name: name,
        imageUrl: imageUrl,
      );
    } catch (e) {
      debugPrint('Error updating chat room: $e');
      rethrow;
    }
  }
  
  // Delete chat room
  Future<void> deleteChatRoom(String chatRoomId) async {
    try {
      await _firebaseService.deleteChatRoom(chatRoomId);
    } catch (e) {
      debugPrint('Error deleting chat room: $e');
      rethrow;
    }
  }
  
  // Add participant to chat room
  Future<void> addParticipant(String chatRoomId, String userId) async {
    try {
      await _firebaseService.addParticipant(chatRoomId, userId);
    } catch (e) {
      debugPrint('Error adding participant: $e');
      rethrow;
    }
  }
  
  // Remove participant from chat room
  Future<void> removeParticipant(String chatRoomId, String userId) async {
    try {
      await _firebaseService.removeParticipant(chatRoomId, userId);
    } catch (e) {
      debugPrint('Error removing participant: $e');
      rethrow;
    }
  }

  // Delete a chat room
  Future<void> deleteChatRoom(String chatRoomId) async {
    await _firebaseService.deleteChatRoom(chatRoomId);
  }

  // Add participant to chat room
  Future<void> addParticipant(String chatRoomId, String userId) async {
    await _firebaseService.addParticipant(chatRoomId, userId);
  }

  // Remove participant from chat room
  Future<void> removeParticipant(String chatRoomId, String userId) async {
    await _firebaseService.removeParticipant(chatRoomId, userId);
  }
}

  // Get typing status stream
  Stream<Map<String, dynamic>> getTypingStatusStream(String chatRoomId) {
    return _firebaseService
        .getTypingStatusStream(chatRoomId)
        .map((event) {
          if (event.snapshot.value == null) return {};
          
          final Map<dynamic, dynamic> typingData = 
              event.snapshot.value as Map<dynamic, dynamic>;
          
          return typingData.map((key, value) => MapEntry(key.toString(), value));
        });
  }

  // Mark messages as read
  Future<void> markMessagesAsRead(String chatRoomId) async {
    final userId = _firebaseService.currentUserId;
    if (userId == null) return;

    await _firebaseService.markMessagesAsRead(
      chatRoomId: chatRoomId,
      userId: userId,
    );
  }

  // Get user chat rooms
  Stream<List<Map<String, dynamic>>> getUserChatRooms() {
    final userId = _firebaseService.currentUserId;
    if (userId == null) return const Stream.empty();

    return _firebaseService.getUserChatRooms(userId).map((event) {
      if (event.snapshot.value == null) return [];
      
      final Map<dynamic, dynamic> chatRooms = 
          event.snapshot.value as Map<dynamic, dynamic>;
      
      return chatRooms.entries.map((entry) {
        return {
          'id': entry.key,
          ...entry.value,
        };
      }).toList()
        ..sort((a, b) => 
          (b['updatedAt'] ?? 0).compareTo(a['updatedAt'] ?? 0)
        );
    });
  }

  // Create a new chat room
  Future<String> createChatRoom({
    required List<String> participantIds,
    required Map<String, String> participantNames,
    required Map<String, String> participantTypes,
  }) async {
    return await _firebaseService.createChatRoom(
      participantIds: participantIds,
      participantNames: participantNames,
      participantTypes: participantTypes,
    );
  }

  // Update user presence
  Future<void> updateUserPresence(bool isOnline) async {
    await _firebaseService.updateUserPresence(isOnline);
  }
}

// Singleton instance
final chatService = ChatService();
