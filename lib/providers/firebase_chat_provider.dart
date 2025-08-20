import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/chat_service.dart';
import '../models/message.dart';
import '../models/chat_room.dart';
import 'package:collection/collection.dart';

class FirebaseChatProvider with ChangeNotifier {
  final ChatService _chatService = ChatService();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Current chat state
  String? _currentChatRoomId;
  List<Message> _messages = [];
  final Map<String, bool> _typingUsers = {};
  bool _isLoading = false;
  String? _error;
  
  // Stream subscriptions
  StreamSubscription<List<Message>>? _messagesSubscription;
  StreamSubscription<Map<String, bool>>? _typingSubscription;
  
  // Getters
  String? get currentChatRoomId => _currentChatRoomId;
  List<Message> get messages => _messages;
  Map<String, bool> get typingUsers => _typingUsers;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  @override
  void dispose() {
    _messagesSubscription?.cancel();
    _typingSubscription?.cancel();
    super.dispose();
  }
  
  // Initialize chat room
  void initializeChatRoom(String chatRoomId) {
    if (_currentChatRoomId == chatRoomId) return;
    
    // Clean up previous subscriptions
    _messagesSubscription?.cancel();
    _typingSubscription?.cancel();
    
    _currentChatRoomId = chatRoomId;
    _messages = [];
    _typingUsers.clear();
    _error = null;
    
    // Load messages
    _loadMessages();
    // Listen for typing indicators
    _listenForTyping();
    // Update presence
    _updatePresence(true);
    
    notifyListeners();
  }
  
  // Load messages
  void _loadMessages() {
    if (_currentChatRoomId == null) return;
    
    _isLoading = true;
    notifyListeners();
    
    _messagesSubscription = _chatService
        .getMessagesStream(_currentChatRoomId!)
        .listen((messages) {
      // Sort messages by timestamp
      messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      
      _messages = messages;
      _isLoading = false;
      notifyListeners();
      
      // Mark messages as read
      _markMessagesAsRead();
    }, onError: (error) {
      _error = 'Failed to load messages: ${error.toString()}';
      _isLoading = false;
      notifyListeners();
    });
  }
  
  // Listen for typing indicators
  void _listenForTyping() {
    if (_currentChatRoomId == null) return;
    
    _typingSubscription = _chatService
        .getTypingStatusStream(_currentChatRoomId!)
        .listen((typingStatus) {
      _typingUsers.clear();
      typingStatus.forEach((userId, isTyping) {
        if (isTyping is bool && isTyping) {
          _typingUsers[userId] = true;
        } else if (isTyping is Map && isTyping['isTyping'] == true) {
          _typingUsers[userId] = true;
        }
      });
      notifyListeners();
    });
  }
  
  // Update typing status
  Future<void> updateTypingStatus(bool isTyping) async {
    if (_currentChatRoomId == null) return;
    
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    
    await _chatService.updateTypingStatus(
      chatRoomId: _currentChatRoomId!,
      userId: userId,
      isTyping: isTyping,
    );
  }
  
  // Mark messages as read
  Future<void> _markMessagesAsRead() async {
    // TODO: Implement message read receipts
  }
  
  // Update user presence
  Future<void> _updatePresence(bool isOnline) async {
    await _chatService.updatePresence(isOnline);
  }
  
  // Send a message
  Future<void> sendMessage(String content) async {
    if (_currentChatRoomId == null) return;
    
    final user = _auth.currentUser;
    if (user == null) {
      _error = 'User not authenticated';
      notifyListeners();
      return;
    }
    
    try {
      await _chatService.sendMessage(
        chatRoomId: _currentChatRoomId!,
        message: content,
        senderName: user.displayName,
        senderType: 'user',
      );
    } catch (e) {
      _error = 'Failed to send message: $e';
      notifyListeners();
      rethrow;
    }
  }
  
  // Create a new chat room
  Future<void> createChatRoom({
    required String name,
    required List<String> participantIds,
    String? imageUrl,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();
      
      // Ensure current user is in participants
      final userId = _auth.currentUser?.uid;
      if (userId == null) throw Exception('User not authenticated');
      
      final allParticipants = Set<String>.from(participantIds)..add(userId);
      
      await _chatService.createChatRoom(
        name: name,
        participantIds: allParticipants.toList(),
        imageUrl: imageUrl,
      );
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to create chat room: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }
  
  // Get chat room by ID
  Future<ChatRoom?> getChatRoom(String chatRoomId) async {
    try {
      final rooms = await _chatService.getChatRooms().first;
      return rooms.firstWhereOrNull((room) => room.id == chatRoomId);
    } catch (e) {
      _error = 'Failed to get chat room: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }
  
  // Get chat rooms for current user
  Stream<List<ChatRoom>> getUserChatRooms() {
    return _chatService.getChatRooms().map((rooms) {
      // Sort by last message timestamp (newest first)
      rooms.sort((a, b) => (b.lastMessageAt ?? DateTime(1970))
          .compareTo(a.lastMessageAt ?? DateTime(1970)));
      return rooms;
    });
  }
    });
  }
        _typingUsers[data['userName'] ?? 'Someone'] = true;
      });
      notifyListeners();
    }, onError: (error) {
      debugPrint('Error listening for typing: $error');
    });
  }
  
  // Mark messages as read
  Future<void> _markMessagesAsRead() async {
    if (_currentChatRoomId == null) return;
    
    try {
      await _chatService.markMessagesAsRead(_currentChatRoomId!);
    } catch (e) {
      debugPrint('Error marking messages as read: $e');
    }
  }
  
  // Send a message
  Future<void> sendMessage(String content, String senderName, String senderType) async {
    if (_currentChatRoomId == null) return;
    
    try {
      await _chatService.sendMessage(
        chatRoomId: _currentChatRoomId!,
        message: content,
        senderName: senderName,
        senderType: senderType,
      );
    } catch (e) {
      _error = 'Failed to send message: $e';
      notifyListeners();
      rethrow;
    }
  }
  
  // Update typing status
  void updateTypingStatus(bool isTyping, String userName) {
    if (_currentChatRoomId == null) return;
    
    _chatService.updateTypingStatus(
      chatRoomId: _currentChatRoomId!,
      userName: userName,
      isTyping: isTyping,
    );
  }
  
  // Update user presence
  Future<void> updateUserPresence(bool isOnline) async {
    await _chatService.updateUserPresence(isOnline);
  }
  
  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
  
  // Dispose
  @override
  void dispose() {
    super.dispose();
  }
}

// Create a provider instance
final firebaseChatProvider = FirebaseChatProvider();
