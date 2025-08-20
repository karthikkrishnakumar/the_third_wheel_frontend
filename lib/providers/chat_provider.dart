import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/chat.dart';
import '../models/message.dart';
import '../models/user.dart';
import '../utils/constants.dart';
import 'auth_provider.dart';

class ChatProvider extends ChangeNotifier {
  List<Chat> _chats = [];
  Chat? _currentChat;
  bool _isLoading = false;
  String? _error;
  List<User> _employees = [];

  List<Chat> get chats => _chats;
  Chat? get currentChat => _currentChat;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<User> get employees => _employees;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void clearError() {
    _setError(null);
  }

  Future<bool> loadChats() async {
    _setLoading(true);
    _setError(null);

    try {
      final authProvider = AuthProvider();
      final token = authProvider.token;

      if (token == null) {
        _setError(AppConstants.authError);
        _setLoading(false);
        return false;
      }

      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.myChatsEndpoint}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _chats = (data['chats'] as List)
            .map((chat) => Chat.fromJson(chat))
            .toList();
        _setLoading(false);
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        _setError(errorData['error'] ?? AppConstants.serverError);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(AppConstants.networkError);
      _setLoading(false);
      return false;
    }
  }

  Future<bool> loadChat(String chatId) async {
    _setLoading(true);
    _setError(null);

    try {
      final authProvider = AuthProvider();
      final token = authProvider.token;

      if (token == null) {
        _setError(AppConstants.authError);
        _setLoading(false);
        return false;
      }

      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.chatMessagesEndpoint}/$chatId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _currentChat = Chat.fromJson(data['chat']);
        _setLoading(false);
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        _setError(errorData['error'] ?? AppConstants.serverError);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(AppConstants.networkError);
      _setLoading(false);
      return false;
    }
  }

  Future<bool> sendMessage(String content, {String messageType = 'text'}) async {
    if (_currentChat == null) return false;

    try {
      final authProvider = AuthProvider();
      final token = authProvider.token;

      if (token == null) {
        _setError(AppConstants.authError);
        return false;
      }

      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.chatMessagesEndpoint}/${_currentChat!.id}/messages'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'content': content,
          'messageType': messageType,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final newMessage = Message.fromJson(data['messageData']);
        
        // Add message to current chat
        final updatedMessages = List<Message>.from(_currentChat!.messages);
        updatedMessages.add(newMessage);
        
        _currentChat = _currentChat!.copyWith(
          messages: updatedMessages,
          lastMessage: DateTime.now(),
        );

        // Update chat in list
        final chatIndex = _chats.indexWhere((chat) => chat.id == _currentChat!.id);
        if (chatIndex != -1) {
          _chats[chatIndex] = _currentChat!;
        }

        notifyListeners();
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        _setError(errorData['error'] ?? AppConstants.serverError);
        return false;
      }
    } catch (e) {
      _setError(AppConstants.networkError);
      return false;
    }
  }

  Future<bool> createChat(String employeeId, String topic, int stressLevel) async {
    _setLoading(true);
    _setError(null);

    try {
      final authProvider = AuthProvider();
      final token = authProvider.token;

      if (token == null) {
        _setError(AppConstants.authError);
        _setLoading(false);
        return false;
      }

      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.createChatEndpoint}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'employeeId': employeeId,
          'topic': topic,
          'stressLevel': stressLevel,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final newChat = Chat.fromJson(data['chat']);
        _chats.insert(0, newChat);
        _setLoading(false);
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        _setError(errorData['error'] ?? AppConstants.serverError);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(AppConstants.networkError);
      _setLoading(false);
      return false;
    }
  }

  Future<bool> loadEmployees() async {
    _setLoading(true);
    _setError(null);

    try {
      final authProvider = AuthProvider();
      final token = authProvider.token;

      if (token == null) {
        _setError(AppConstants.authError);
        _setLoading(false);
        return false;
      }

      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.employeesEndpoint}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _employees = (data['employees'] as List)
            .map((employee) => User.fromJson(employee))
            .toList();
        _setLoading(false);
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        _setError(errorData['error'] ?? AppConstants.serverError);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(AppConstants.networkError);
      _setLoading(false);
      return false;
    }
  }

  Future<bool> markChatAsRead(String chatId) async {
    try {
      final authProvider = AuthProvider();
      final token = authProvider.token;

      if (token == null) {
        _setError(AppConstants.authError);
        return false;
      }

      final response = await http.put(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.markReadEndpoint}/$chatId/read'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        // Update messages as read in current chat
        if (_currentChat != null && _currentChat!.id == chatId) {
          final updatedMessages = _currentChat!.messages.map((message) {
            return message.copyWith(isRead: true);
          }).toList();
          
          _currentChat = _currentChat!.copyWith(messages: updatedMessages);
        }

        // Update chat in list
        final chatIndex = _chats.indexWhere((chat) => chat.id == chatId);
        if (chatIndex != -1) {
          final chat = _chats[chatIndex];
          final updatedMessages = chat.messages.map((message) {
            return message.copyWith(isRead: true);
          }).toList();
          
          _chats[chatIndex] = chat.copyWith(messages: updatedMessages);
        }

        notifyListeners();
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        _setError(errorData['error'] ?? AppConstants.serverError);
        return false;
      }
    } catch (e) {
      _setError(AppConstants.networkError);
      return false;
    }
  }

  void addMessageToCurrentChat(Message message) {
    if (_currentChat != null) {
      final updatedMessages = List<Message>.from(_currentChat!.messages);
      updatedMessages.add(message);
      
      _currentChat = _currentChat!.copyWith(
        messages: updatedMessages,
        lastMessage: DateTime.now(),
      );

      // Update chat in list
      final chatIndex = _chats.indexWhere((chat) => chat.id == _currentChat!.id);
      if (chatIndex != -1) {
        _chats[chatIndex] = _currentChat!;
      }

      notifyListeners();
    }
  }

  void setCurrentChat(Chat? chat) {
    _currentChat = chat;
    notifyListeners();
  }

  void updateChatStatus(String chatId, String status) {
    final chatIndex = _chats.indexWhere((chat) => chat.id == chatId);
    if (chatIndex != -1) {
      _chats[chatIndex] = _chats[chatIndex].copyWith(status: status);
      
      if (_currentChat?.id == chatId) {
        _currentChat = _currentChat!.copyWith(status: status);
      }
      
      notifyListeners();
    }
  }

  void clearCurrentChat() {
    _currentChat = null;
    notifyListeners();
  }
} 