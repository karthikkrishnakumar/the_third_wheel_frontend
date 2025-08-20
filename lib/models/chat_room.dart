class ChatRoom {
  final String id;
  final String name;
  final Map<String, bool> participants;
  final String? createdBy;
  final DateTime? createdAt;
  final String? lastMessage;
  final String? lastMessageSenderId;
  final DateTime? lastMessageAt;
  final String? imageUrl;

  ChatRoom({
    required this.id,
    required this.name,
    required this.participants,
    this.createdBy,
    this.createdAt,
    this.lastMessage,
    this.lastMessageSenderId,
    this.lastMessageAt,
    this.imageUrl,
  });

  // Parse timestamp from Firebase
  static DateTime? _parseTimestamp(dynamic timestamp) {
    if (timestamp == null) return null;
    if (timestamp is int) return DateTime.fromMillisecondsSinceEpoch(timestamp);
    if (timestamp is String) return DateTime.tryParse(timestamp);
    if (timestamp is Map && timestamp['_seconds'] != null) {
      return DateTime.fromMillisecondsSinceEpoch(
        (timestamp['_seconds'] as int) * 1000,
        isUtc: true,
      ).toLocal();
    }
    return null;
  }

  // Create from Firebase data
  factory ChatRoom.fromMap(Map<String, dynamic> map, [String? id]) {
    // Handle participants as Map or List
    final participants = map['participants'] is Map
        ? Map<String, bool>.from(map['participants'] as Map)
        : (map['participants'] is List
            ? Map.fromIterable(
                map['participants'] as List,
                key: (item) => item.toString(),
                value: (_) => true,
              )
            : <String, bool>{});

    return ChatRoom(
      id: id ?? map['id'] ?? '',
      name: map['name']?.toString() ?? 'Unnamed Chat',
      participants: participants,
      createdBy: map['createdBy']?.toString(),
      createdAt: _parseTimestamp(map['createdAt']),
      lastMessage: map['lastMessage']?.toString(),
      lastMessageSenderId: map['lastMessageSenderId']?.toString(),
      lastMessageAt: _parseTimestamp(map['lastMessageAt'] ?? map['lastMessageTimestamp']),
      imageUrl: map['imageUrl']?.toString(),
    );
  }

  // Convert to JSON for Firebase
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'participants': participants,
      if (createdBy != null) 'createdBy': createdBy,
      if (createdAt != null) 'createdAt': createdAt!.toUtc().toIso8601String(),
      if (lastMessage != null) 'lastMessage': lastMessage,
      if (lastMessageSenderId != null) 'lastMessageSenderId': lastMessageSenderId,
      if (lastMessageAt != null) 'lastMessageAt': lastMessageAt!.toUtc().toIso8601String(),
      if (imageUrl != null) 'imageUrl': imageUrl,
    };
  }

  // Get list of participant IDs
  List<String> get participantIds => participants.keys.toList();

  // Check if user is a participant
  bool isParticipant(String userId) => participants[userId] == true;

  // Check if chat is a group
  bool get isGroupChat => participants.length > 2;

  ChatRoom copyWith({
    String? id,
    String? name,
    Map<String, bool>? participants,
    String? createdBy,
    DateTime? createdAt,
    String? lastMessage,
    String? lastMessageSenderId,
    DateTime? lastMessageAt,
    String? imageUrl,
  }) {
    return ChatRoom(
      id: id ?? this.id,
      name: name ?? this.name,
      participants: participants ?? Map.from(this.participants),
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageSenderId: lastMessageSenderId ?? this.lastMessageSenderId,
    );
  }
}
