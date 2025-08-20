class Message {
  final String id;
  final String senderId;
  final String senderName;
  final String senderType;
  final String content;
  final String messageType;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? metadata;

  Message({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderType,
    required this.content,
    this.messageType = 'text',
    this.isRead = false,
    this.readAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.metadata,
  }) : 
    createdAt = createdAt ?? DateTime.now(),
    updatedAt = updatedAt ?? DateTime.now();

  // Helper to parse Firebase timestamps
  static DateTime _parseTimestamp(dynamic timestamp) {
    if (timestamp == null) return DateTime.now();
    if (timestamp is int) {
      return DateTime.fromMillisecondsSinceEpoch(timestamp);
    } else if (timestamp is String) {
      return DateTime.parse(timestamp);
    } else if (timestamp is Map) {
      // Handle Firebase ServerValue timestamps
      if (timestamp['_seconds'] != null) {
        return DateTime.fromMillisecondsSinceEpoch(
          (timestamp['_seconds'] as int) * 1000,
          isUtc: true,
        ).toLocal();
      }
      // Handle other map formats if needed
    } else if (timestamp is DateTime) {
      return timestamp;
    }
    return DateTime.now();
  }

  // Convert to JSON for Firebase
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'senderName': senderName,
      'senderType': senderType,
      'content': content,
      'messageType': messageType,
      'isRead': isRead,
      'readAt': readAt?.toUtc().toIso8601String(),
      'createdAt': createdAt.toUtc().toIso8601String(),
      'updatedAt': updatedAt.toUtc().toIso8601String(),
      if (metadata != null) ...metadata!,
    };
  }

  // Create from Firebase snapshot
  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] ?? json['_id'] ?? '',
      senderId: json['senderId'] ?? '',
      senderName: json['senderName'] ?? 'Unknown',
      senderType: json['senderType'] ?? 'user',
      content: json['content'] ?? json['message'] ?? '',
      messageType: json['messageType'] ?? 'text',
      isRead: json['isRead'] == true || json['isRead'] == 1,
      readAt: json['readAt'] != null ? _parseTimestamp(json['readAt']) : null,
      createdAt: _parseTimestamp(json['createdAt'] ?? json['timestamp']),
      updatedAt: _parseTimestamp(json['updatedAt'] ?? json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'senderName': senderName,
      'senderType': senderType,
      'content': content,
      'messageType': messageType,
      'isRead': isRead,
      'readAt': readAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  bool get isText => messageType == 'text';
  bool get isImage => messageType == 'image';
  bool get isFile => messageType == 'file';

  Message copyWith({
    String? id,
    String? senderId,
    String? senderName,
    String? senderType,
    String? content,
    String? messageType,
    bool? isRead,
    DateTime? readAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Message(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderType: senderType ?? this.senderType,
      content: content ?? this.content,
      messageType: messageType ?? this.messageType,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Message && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Message(id: $id, sender: $senderName, content: ${content.length > 20 ? '${content.substring(0, 20)}...' : content})';
  }
} 