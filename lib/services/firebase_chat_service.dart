import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/message.dart';
import '../models/chat_room.dart';

class FirebaseChatService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Auth methods
  String? get currentUserId => _auth.currentUser?.uid;
  
  // Chat room methods
  Stream<List<Message>> getMessagesStream(String chatRoomId) {
    return _database
        .child('chatRooms/$chatRoomId/messages')
        .orderByChild('timestamp')
        .onValue
        .map((event) {
      if (event.snapshot.value == null) return <Message>[];
      
      final messages = <Message>[];
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      
      if (data != null) {
        data.forEach((key, value) {
          try {
            final messageData = Map<String, dynamic>.from(value as Map);
            messages.add(Message.fromMap(messageData));
          } catch (e) {
            debugPrint('Error parsing message: $e');
          }
        });
      }
      
      // Sort messages by timestamp
      messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      
      return messages;
    }).handleError((error) {
      debugPrint('Error in getMessagesStream: $error');
      return <Message>[];
    });
  }

  Future<void> sendMessage({
    required String chatRoomId,
    required String senderId,
    required String message,
    required String senderName,
    required String senderType,
    String messageType = 'text',
  }) async {
    final messageRef = _database.child('chatRooms/$chatRoomId/messages').push();
    final messageId = messageRef.key!;
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    
    // Create message data
    final messageData = {
      'id': messageId,
      'chatRoomId': chatRoomId,
      'senderId': senderId,
      'senderName': senderName,
      'senderType': senderType,
      'content': message,
      'messageType': messageType,
      'timestamp': ServerValue.timestamp,
      'status': 'sent',
    };
    
    // Update both messages and chat room in a single transaction
    final updates = <String, dynamic>{
      'chatRooms/$chatRoomId/messages/$messageId': messageData,
      'chatRooms/$chatRoomId/lastMessage': message,
      'chatRooms/$chatRoomId/lastMessageSenderId': senderId,
      'chatRooms/$chatRoomId/lastMessageAt': ServerValue.timestamp,
      'chatRooms/$chatRoomId/updatedAt': ServerValue.timestamp,
    };
    
    await _database.update(updates);
    
    // If it's a file message, update the chat room with the file URL
    if (messageType != 'text') {
      await _database.child('chatRooms/$chatRoomId/lastMessageType').set(messageType);
    }
  }

  // Typing indicators
  Future<void> updateTypingStatus({
    required String chatRoomId,
    required String userId,
    required bool isTyping,
  }) async {
    await _database
        .child('typingStatus/$chatRoomId/$userId')
        .set(isTyping ? ServerValue.timestamp : null);
  }

  Stream<DatabaseEvent> getTypingStatusStream(String chatRoomId) {
    return _database.child('typingStatus/$chatRoomId').onValue;
  }

  // User presence
  Future<void> updatePresence(bool isOnline) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final userStatusRef = _database.child('status/$userId');
    final userStatusDatabaseRef = _database.child('users/$userId/status');

    // Set up presence system
    _database.ref('.info/connected').onValue.listen((event) async {
      if (event.snapshot.value == true) {
        // Set initial status
        await userStatusRef.onDisconnect().set({
          'status': 'offline',
          'lastSeen': ServerValue.timestamp,
        });
        
        await userStatusRef.set({
          'status': isOnline ? 'online' : 'offline',
          'lastSeen': ServerValue.timestamp,
        });
        
        await userStatusDatabaseRef.onDisconnect().set('offline');
        await userStatusDatabaseRef.set('online');
      }
    });
  }

  // Get chat rooms for a user
  Stream<List<ChatRoom>> getUserChatRooms(String userId) {
    return _database
        .child('userChatRooms/$userId')
        .onValue
        .asyncMap((event) async {
      if (event.snapshot.value == null) return <ChatRoom>[];
      
      final chatRoomIds = (event.snapshot.value as Map).keys.cast<String>();
      final chatRooms = <ChatRoom>[];
      
      for (final chatRoomId in chatRoomIds) {
        final chatRoomSnapshot = await _database
            .child('chatRooms/$chatRoomId')
            .get();
            
        if (chatRoomSnapshot.exists) {
          final chatRoomData = Map<String, dynamic>.from(
            chatRoomSnapshot.value as Map,
          )..['id'] = chatRoomId;
          
          chatRooms.add(ChatRoom.fromMap(chatRoomData, chatRoomId));
        }
      }
      
      return chatRooms;
    });
  }

  Future<ChatRoom?> _getChatRoomData(String chatRoomId) async {
    try {
      final snapshot = await _database.child('chatRooms/$chatRoomId').get();
      if (!snapshot.exists) return null;
      
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      data['id'] = chatRoomId;
      
      return ChatRoom.fromMap(data);
    } catch (e) {
      print('Error getting chat room data: $e');
      return null;
    }
  }

  Future<void> createChatRoom({
    required String name,
    required List<String> participantIds,
    required String createdBy,
    String? imageUrl,
  }) async {
    final chatRoomRef = _database.child('chatRooms').push();
    final chatRoomId = chatRoomRef.key!;
    
    final chatRoomData = {
      'name': name,
      'participants': participantIds.asMap().map((_, id) => MapEntry(id, true)),
      'createdBy': createdBy,
      'createdAt': ServerValue.timestamp,
      'updatedAt': ServerValue.timestamp,
      'imageUrl': imageUrl,
    };
    
    await chatRoomRef.set(chatRoomData);
    
    // Add chat room to each participant's list
    final updates = <String, dynamic>{};
    for (final userId in participantIds) {
      updates['userChatRooms/$userId/$chatRoomId'] = true;
    }
    
    await _database.update(updates);
  }

  Future<void> updateChatRoom({
    required String chatRoomId,
    String? name,
    String? imageUrl,
  }) async {
    final updates = <String, dynamic>{
      'updatedAt': ServerValue.timestamp,
    };
    
    if (name != null) updates['name'] = name;
    if (imageUrl != null) updates['imageUrl'] = imageUrl;
    
    await _database.child('chatRooms/$chatRoomId').update(updates);
  }

  Future<void> deleteChatRoom(String chatRoomId) async {
    // Get participants before deleting
    final snapshot = await _database.child('chatRooms/$chatRoomId/participants').get();
    if (!snapshot.exists) return;
    
    final participants = Map<String, dynamic>.from(snapshot.value as Map);
    
    // Delete chat room
    await _database.child('chatRooms/$chatRoomId').remove();
    
    // Remove chat room from each participant's list
    final updates = <String, dynamic>{};
    for (final userId in participants.keys) {
      updates['userChatRooms/$userId/$chatRoomId'] = null;
    }
    
    await _database.update(updates);
  }

  // Add a participant to a chat room
  Future<void> addParticipant(String chatRoomId, String userId) async {
    final updates = <String, dynamic>{
      'chatRooms/$chatRoomId/participants/$userId': true,
      'userChatRooms/$userId/$chatRoomId': true,
      'chatRooms/$chatRoomId/updatedAt': ServerValue.timestamp,
    };
    
    await _database.update(updates);
  }
  
  // Remove a participant from a chat room
  Future<void> removeParticipant(String chatRoomId, String userId) async {
    final updates = <String, dynamic>{
      'chatRooms/$chatRoomId/participants/$userId': null,
      'userChatRooms/$userId/$chatRoomId': null,
      'chatRooms/$chatRoomId/updatedAt': ServerValue.timestamp,
    };
    
    await _database.update(updates);
  }
  
  // Update last message in chat room
  Future<void> updateLastMessage({
    required String chatRoomId,
    required String message,
    required String senderId,
  }) async {
    final updates = <String, dynamic>{
      'lastMessage': message,
      'lastMessageSenderId': senderId,
      'lastMessageAt': ServerValue.timestamp,
      'updatedAt': ServerValue.timestamp,
    };
    
    await _database.child('chatRooms/$chatRoomId').update(updates);
  }
  
  // Get participant IDs for a chat room
  Future<List<String>> getChatRoomParticipants(String chatRoomId) async {
    final snapshot = await _database.child('chatRooms/$chatRoomId/participants').get();
    if (!snapshot.exists) return [];
    
    final participants = Map<String, dynamic>.from(snapshot.value as Map);
    return participants.keys.toList();
  }
  
  // Check if a user is a participant in a chat room
  Future<bool> isUserInChatRoom(String chatRoomId, String userId) async {
    final snapshot = await _database.child('chatRooms/$chatRoomId/participants/$userId').get();
    return snapshot.exists && snapshot.value == true;
  }
  }
  
  // File upload
  Future<String> uploadFile({
    required String path,
    required String filePath,
    required String contentType,
  }) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putData(
        await ref.getData(),
        SettableMetadata(contentType: contentType),
      );
      
      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print('Error uploading file: $e');
      rethrow;
    }
  }
}

// Singleton instance
final firebaseChatService = FirebaseChatService();
