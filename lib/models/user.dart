class User {
  final String id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String userType;
  final String? avatar;
  final bool isOnline;
  final DateTime lastSeen;
  final bool isActive;
  final String? department;
  final int? stressLevel;
  final List<String>? preferredTopics;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.userType,
    this.avatar,
    required this.isOnline,
    required this.lastSeen,
    required this.isActive,
    this.department,
    this.stressLevel,
    this.preferredTopics,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? json['id'],
      username: json['username'],
      email: json['email'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      userType: json['userType'],
      avatar: json['avatar'],
      isOnline: json['isOnline'] ?? false,
      lastSeen: DateTime.parse(json['lastSeen']),
      isActive: json['isActive'] ?? true,
      department: json['department'],
      stressLevel: json['stressLevel'],
      preferredTopics: json['preferredTopics'] != null 
          ? List<String>.from(json['preferredTopics'])
          : null,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'userType': userType,
      'avatar': avatar,
      'isOnline': isOnline,
      'lastSeen': lastSeen.toIso8601String(),
      'isActive': isActive,
      'department': department,
      'stressLevel': stressLevel,
      'preferredTopics': preferredTopics,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  String get fullName => '$firstName $lastName';
  
  String get displayName => firstName.isNotEmpty ? fullName : username;
  
  String get initials {
    if (firstName.isNotEmpty && lastName.isNotEmpty) {
      return '${firstName[0]}${lastName[0]}'.toUpperCase();
    }
    return username.substring(0, 2).toUpperCase();
  }

  bool get isEndUser => userType == 'end_user';
  bool get isEmployee => userType == 'employee';
  bool get isAdmin => userType == 'admin';

  User copyWith({
    String? id,
    String? username,
    String? email,
    String? firstName,
    String? lastName,
    String? userType,
    String? avatar,
    bool? isOnline,
    DateTime? lastSeen,
    bool? isActive,
    String? department,
    int? stressLevel,
    List<String>? preferredTopics,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      userType: userType ?? this.userType,
      avatar: avatar ?? this.avatar,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      isActive: isActive ?? this.isActive,
      department: department ?? this.department,
      stressLevel: stressLevel ?? this.stressLevel,
      preferredTopics: preferredTopics ?? this.preferredTopics,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'User(id: $id, username: $username, fullName: $fullName, userType: $userType)';
  }
} 