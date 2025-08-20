import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

import '../models/message.dart';
import '../utils/constants.dart';

class SocketProvider extends ChangeNotifier {
  IO.Socket? _socket;
  bool _isConnected = false;
  String? _currentRoomId;
  bool _isTyping = false;
  String? _typingUser;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  final int _maxReconnectAttempts = 5;
  
  // Message handling
  final List<Message> _receivedMessages = [];
  final StreamController<Message> _messageController = StreamController<Message>.broadcast();

  IO.Socket? get socket => _socket;
  bool get isConnected => _isConnected;
  String? get currentRoomId => _currentRoomId;
  bool get isTyping => _isTyping;
  String? get typingUser => _typingUser;
  List<Message> get receivedMessages => List.unmodifiable(_receivedMessages);
  Stream<Message> get messageStream => _messageController.stream;

  void initializeSocket(String token) {
    if (_socket != null) {
      disconnect();
    }

    _socket = IO.io(AppConstants.socketUrl, <String, dynamic>{
      'transports': ['websocket', 'polling'],
      'autoConnect': false,
      'auth': {
        'token': token,
      },
      'timeout': 20000,
      'forceNew': true,
    });

    _setupSocketListeners();
    _socket!.connect();
  }

  void _setupSocketListeners() {
    _socket!.onConnect((_) {
      debugPrint('Socket connected successfully');
      _isConnected = true;
      _reconnectAttempts = 0;
      _cancelReconnectTimer();
      notifyListeners();
    });

    _socket!.onDisconnect((_) {
      debugPrint('Socket disconnected');
      _isConnected = false;
      _isTyping = false;
      _typingUser = null;
      notifyListeners();
      
      // Attempt to reconnect
      _scheduleReconnect();
    });

    _socket!.onConnectError((error) {
      debugPrint('Socket connection error: $error');
      _isConnected = false;
      notifyListeners();
      
      // Attempt to reconnect
      _scheduleReconnect();
    });

    _socket!.onConnectTimeout((_) {
      debugPrint('Socket connection timeout');
      _isConnected = false;
      notifyListeners();
      
      // Attempt to reconnect
      _scheduleReconnect();
    });

    _socket!.on('receive_message', (data) {
      try {
        final message = Message.fromJson(data);
        _receivedMessages.add(message);
        _messageController.add(message);
        debugPrint('Received message: ${message.content}');
        notifyListeners();
      } catch (e) {
        debugPrint('Error parsing received message: $e');
      }
    });

    _socket!.on('user_typing', (data) {
      _isTyping = true;
      _typingUser = data['userName'];
      debugPrint('User typing: ${data['userName']}');
      notifyListeners();
    });

    _socket!.on('user_stop_typing', (data) {
      _isTyping = false;
      _typingUser = null;
      debugPrint('User stopped typing: ${data['userId']}');
      notifyListeners();
    });

    _socket!.on('error', (error) {
      debugPrint('Socket error: $error');
    });

    _socket!.on('reconnect', (attemptNumber) {
      debugPrint('Socket reconnected after $attemptNumber attempts');
      _isConnected = true;
      _reconnectAttempts = 0;
      notifyListeners();
    });

    _socket!.on('reconnect_attempt', (attemptNumber) {
      debugPrint('Socket reconnection attempt: $attemptNumber');
      _reconnectAttempts = attemptNumber;
    });

    _socket!.on('reconnect_error', (error) {
      debugPrint('Socket reconnection error: $error');
    });

    _socket!.on('reconnect_failed', () {
      debugPrint('Socket reconnection failed after $_maxReconnectAttempts attempts');
      _isConnected = false;
      notifyListeners();
    });
  }

  void _scheduleReconnect() {
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      debugPrint('Max reconnection attempts reached');
      return;
    }

    _cancelReconnectTimer();
    _reconnectTimer = Timer(Duration(seconds: _reconnectAttempts + 1), () {
      if (_socket != null && !_isConnected) {
        debugPrint('Attempting to reconnect...');
        _socket!.connect();
      }
    });
  }

  void _cancelReconnectTimer() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
  }

  void joinRoom(String roomId, String userId, String userType) {
    if (_socket != null && _isConnected) {
      _socket!.emit('join_room', {
        'roomId': roomId,
        'userId': userId,
        'userType': userType,
      });
      _currentRoomId = roomId;
      debugPrint('Joined room: $roomId');
      notifyListeners();
    } else {
      debugPrint('Cannot join room: Socket not connected');
    }
  }

  void leaveRoom() {
    if (_socket != null && _currentRoomId != null) {
      _socket!.emit('leave_room', {
        'roomId': _currentRoomId,
      });
      _currentRoomId = null;
      _isTyping = false;
      _typingUser = null;
      debugPrint('Left room: $_currentRoomId');
      notifyListeners();
    }
  }

  void sendMessage(String message, String senderId, String senderName, String senderType) {
    if (_socket != null && _isConnected && _currentRoomId != null) {
      final messageData = {
        'roomId': _currentRoomId,
        'message': message,
        'senderId': senderId,
        'senderName': senderName,
        'senderType': senderType,
        'timestamp': DateTime.now().toIso8601String(),
      };
      
      _socket!.emit('send_message', messageData);
      debugPrint('Sent message: $message');
    } else {
      debugPrint('Cannot send message: Socket not connected or no room joined');
    }
  }

  void startTyping(String userId, String userName) {
    if (_socket != null && _isConnected && _currentRoomId != null) {
      _socket!.emit('typing', {
        'roomId': _currentRoomId,
        'userId': userId,
        'userName': userName,
      });
      debugPrint('Started typing');
    }
  }

  void stopTyping(String userId) {
    if (_socket != null && _isConnected && _currentRoomId != null) {
      _socket!.emit('stop_typing', {
        'roomId': _currentRoomId,
        'userId': userId,
      });
      debugPrint('Stopped typing');
    }
  }

  void clearReceivedMessages() {
    _receivedMessages.clear();
    notifyListeners();
  }

  void disconnect() {
    _cancelReconnectTimer();
    if (_socket != null) {
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
    }
    _isConnected = false;
    _currentRoomId = null;
    _isTyping = false;
    _typingUser = null;
    _receivedMessages.clear();
    debugPrint('Socket disconnected');
    notifyListeners();
  }

  @override
  void dispose() {
    disconnect();
    _messageController.close();
    super.dispose();
  }
} 