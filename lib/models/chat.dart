import 'user.dart';
import 'message.dart';

class Chat {
  final String id;
  final String roomId;
  final User endUser;
  final User employee;
  final String status;
  final String topic;
  final int stressLevel;
  final List<Message> messages;
  final DateTime lastMessage;
  final DateTime endUserLastSeen;
  final DateTime employeeLastSeen;
  final bool isEndUserTyping;
  final bool isEmployeeTyping;
  final int? rating;
  final String? feedback;
  final DateTime createdAt;
  final DateTime updatedAt;

  Chat({
    required this.id,
    required this.roomId,
    required this.endUser,
    required this.employee,
    required this.status,
    required this.topic,
    required this.stressLevel,
    required this.messages,
    required this.lastMessage,
    required this.endUserLastSeen,
    required this.employeeLastSeen,
    required this.isEndUserTyping,
    required this.isEmployeeTyping,
    this.rating,
    this.feedback,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: json['_id'] ?? json['id'],
      roomId: json['roomId'],
      endUser: User.fromJson(json['endUserId']),
      employee: User.fromJson(json['employeeId']),
      status: json['status'],
      topic: json['topic'],
      stressLevel: json['stressLevel'],
      messages: (json['messages'] as List?)
          ?.map((message) => Message.fromJson(message))
          .toList() ?? [],
      lastMessage: DateTime.parse(json['lastMessage']),
      endUserLastSeen: DateTime.parse(json['endUserLastSeen']),
      employeeLastSeen: DateTime.parse(json['employeeLastSeen']),
      isEndUserTyping: json['isEndUserTyping'] ?? false,
      isEmployeeTyping: json['isEmployeeTyping'] ?? false,
      rating: json['rating'],
      feedback: json['feedback'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'roomId': roomId,
      'endUserId': endUser.toJson(),
      'employeeId': employee.toJson(),
      'status': status,
      'topic': topic,
      'stressLevel': stressLevel,
      'messages': messages.map((message) => message.toJson()).toList(),
      'lastMessage': lastMessage.toIso8601String(),
      'endUserLastSeen': endUserLastSeen.toIso8601String(),
      'employeeLastSeen': employeeLastSeen.toIso8601String(),
      'isEndUserTyping': isEndUserTyping,
      'isEmployeeTyping': isEmployeeTyping,
      'rating': rating,
      'feedback': feedback,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  bool get isActive => status == 'active';
  bool get isPaused => status == 'paused';
  bool get isClosed => status == 'closed';
  
  bool get hasUnreadMessages {
    return messages.any((message) => !message.isRead);
  }

  int get unreadCount {
    return messages.where((message) => !message.isRead).length;
  }

  Message? get lastMessageObj {
    if (messages.isEmpty) return null;
    return messages.last;
  }

  String get displayName {
    return '${endUser.firstName} ${endUser.lastName}';
  }

  String get statusText {
    switch (status) {
      case 'active':
        return 'Active';
      case 'paused':
        return 'Paused';
      case 'closed':
        return 'Closed';
      default:
        return 'Unknown';
    }
  }

  String get topicDisplay {
    return topic.replaceFirst(topic[0], topic[0].toUpperCase());
  }

  Chat copyWith({
    String? id,
    String? roomId,
    User? endUser,
    User? employee,
    String? status,
    String? topic,
    int? stressLevel,
    List<Message>? messages,
    DateTime? lastMessage,
    DateTime? endUserLastSeen,
    DateTime? employeeLastSeen,
    bool? isEndUserTyping,
    bool? isEmployeeTyping,
    int? rating,
    String? feedback,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Chat(
      id: id ?? this.id,
      roomId: roomId ?? this.roomId,
      endUser: endUser ?? this.endUser,
      employee: employee ?? this.employee,
      status: status ?? this.status,
      topic: topic ?? this.topic,
      stressLevel: stressLevel ?? this.stressLevel,
      messages: messages ?? this.messages,
      lastMessage: lastMessage ?? this.lastMessage,
      endUserLastSeen: endUserLastSeen ?? this.endUserLastSeen,
      employeeLastSeen: employeeLastSeen ?? this.employeeLastSeen,
      isEndUserTyping: isEndUserTyping ?? this.isEndUserTyping,
      isEmployeeTyping: isEmployeeTyping ?? this.isEmployeeTyping,
      rating: rating ?? this.rating,
      feedback: feedback ?? this.feedback,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Chat && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Chat(id: $id, roomId: $roomId, status: $status, topic: $topic)';
  }
} 