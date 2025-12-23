class UserModel {
  final String userId;
  final String name;
  final String email;
  final String? password;
  final String? profileImage;
  final String? bio;
  final double rating;
  final int swapsCompleted;
  final DateTime createdAt;

  UserModel({
    required this.userId,
    required this.name,
    required this.email,
    this.password,
    this.profileImage,
    this.bio,
    this.rating = 0.0,
    this.swapsCompleted = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'name': name,
      'email': email,
      'password': password,
      'profile_image': profileImage,
      'bio': bio,
      'rating': rating,
      'swaps_completed': swapsCompleted,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      userId: map['user_id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      password: map['password'],
      profileImage: map['profile_image'],
      bio: map['bio'],
      rating: (map['rating'] ?? 0.0).toDouble(),
      swapsCompleted: map['swaps_completed'] ?? 0,
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  @override
  String toString() => 'UserModel(userId: $userId, name: $name)';
}

// ============================================
// 2. SKILL MODEL
// ============================================

class SkillModel {
  final int? id;
  final String userId;
  final String skillName;
  final String skillType; // 'teach' or 'learn'
  final String? level; // 'beginner', 'intermediate', 'advanced'
  final DateTime? createdAt;

  SkillModel({
    this.id,
    required this.userId,
    required this.skillName,
    required this.skillType,
    this.level,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'skill_name': skillName,
      'skill_type': skillType,
      'level': level,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  factory SkillModel.fromMap(Map<String, dynamic> map) {
    return SkillModel(
      id: map['id'],
      userId: map['user_id'] ?? '',
      skillName: map['skill_name'] ?? '',
      skillType: map['skill_type'] ?? '',
      level: map['level'],
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'])
          : null,
    );
  }

  @override
  String toString() => 'SkillModel(skillName: $skillName, type: $skillType)';
}

// ============================================
// 3. REQUEST MODEL
// ============================================

class RequestModel {
  final String requestId;
  final String fromUserId;
  final String fromUserName;
  final String? fromUserImage;
  final String toUserId;
  final String toUserName;
  List<String> canTeach;
  List<String> wantsToLearn;
  final String status; // 'pending', 'accepted', 'rejected'
  final DateTime createdAt;
  final DateTime? updatedAt;

  RequestModel({
    required this.requestId,
    required this.fromUserId,
    required this.fromUserName,
    this.fromUserImage,
    required this.toUserId,
    required this.toUserName,
    required this.canTeach,
    required this.wantsToLearn,
    required this.status,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'request_id': requestId,
      'from_user_id': fromUserId,
      'from_user_name': fromUserName,
      'from_user_image': fromUserImage,
      'to_user_id': toUserId,
      'to_user_name': toUserName,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory RequestModel.fromMap(Map<String, dynamic> map) {
    return RequestModel(
      requestId: map['request_id'] ?? '',
      fromUserId: map['from_user_id'] ?? '',
      fromUserName: map['from_user_name'] ?? '',
      fromUserImage: map['from_user_image'],
      toUserId: map['to_user_id'] ?? '',
      toUserName: map['to_user_name'] ?? '',
      canTeach: [],
      wantsToLearn: [],
      status: map['status'] ?? 'pending',
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'])
          : null,
    );
  }

  @override
  String toString() =>
      'RequestModel(from: $fromUserName, to: $toUserName, status: $status)';
}

// ============================================
// 4. REQUEST SKILL MODEL
// ============================================

class RequestSkillModel {
  final int? id;
  final String requestId;
  final String skillName;
  final String skillType; // 'teach' or 'learn'

  RequestSkillModel({
    this.id,
    required this.requestId,
    required this.skillName,
    required this.skillType,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'request_id': requestId,
      'skill_name': skillName,
      'skill_type': skillType,
    };
  }

  factory RequestSkillModel.fromMap(Map<String, dynamic> map) {
    return RequestSkillModel(
      id: map['id'],
      requestId: map['request_id'] ?? '',
      skillName: map['skill_name'] ?? '',
      skillType: map['skill_type'] ?? '',
    );
  }
}

// ============================================
// 5. CHAT MODEL
// ============================================

class ChatModel {
  final String chatId;
  final String senderId;
  final String senderName;
  final String? senderImage;
  final String receiverId;
  final String receiverName;
  final String message;
  final DateTime timestamp;
  final bool isRead;
  final String messageType; // 'text', 'image'

  ChatModel({
    required this.chatId,
    required this.senderId,
    required this.senderName,
    this.senderImage,
    required this.receiverId,
    required this.receiverName,
    required this.message,
    required this.timestamp,
    this.isRead = false,
    this.messageType = 'text',
  });

  Map<String, dynamic> toMap() {
    return {
      'chat_id': chatId,
      'sender_id': senderId,
      'sender_name': senderName,
      'sender_image': senderImage,
      'receiver_id': receiverId,
      'receiver_name': receiverName,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'is_read': isRead ? 1 : 0,
      'message_type': messageType,
    };
  }

  factory ChatModel.fromMap(Map<String, dynamic> map) {
    return ChatModel(
      chatId: map['chat_id'] ?? '',
      senderId: map['sender_id'] ?? '',
      senderName: map['sender_name'] ?? '',
      senderImage: map['sender_image'],
      receiverId: map['receiver_id'] ?? '',
      receiverName: map['receiver_name'] ?? '',
      message: map['message'] ?? '',
      timestamp: DateTime.parse(map['timestamp']),
      isRead: map['is_read'] == 1,
      messageType: map['message_type'] ?? 'text',
    );
  }

  @override
  String toString() =>
      'ChatModel(from: $senderName, to: $receiverName, msg: $message)';
}

// ============================================
// 6. CONVERSATION CACHE MODEL
// ============================================

class ConversationModel {
  final int? id;
  final String userId;
  final String otherUserId;
  final String otherUserName;
  final String? otherUserImage;
  final String? lastMessage;
  final DateTime? lastTimestamp;
  final int unreadCount;

  ConversationModel({
    this.id,
    required this.userId,
    required this.otherUserId,
    required this.otherUserName,
    this.otherUserImage,
    this.lastMessage,
    this.lastTimestamp,
    this.unreadCount = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'other_user_id': otherUserId,
      'other_user_name': otherUserName,
      'other_user_image': otherUserImage,
      'last_message': lastMessage,
      'last_timestamp': lastTimestamp?.toIso8601String(),
      'unread_count': unreadCount,
    };
  }

  factory ConversationModel.fromMap(Map<String, dynamic> map) {
    return ConversationModel(
      id: map['id'],
      userId: map['user_id'] ?? '',
      otherUserId: map['other_user_id'] ?? '',
      otherUserName: map['other_user_name'] ?? '',
      otherUserImage: map['other_user_image'],
      lastMessage: map['last_message'],
      lastTimestamp: map['last_timestamp'] != null
          ? DateTime.parse(map['last_timestamp'])
          : null,
      unreadCount: map['unread_count'] ?? 0,
    );
  }
}

// ============================================
// 7. DISCOVER USER MODEL
// ============================================

class DiscoverUserModel {
  final int? id;
  final String userId;
  final String name;
  final String? image;
  final String? status;
  final List<String> canTeach;
  final List<String> wantsToLearn;
  final String? badge;
  final DateTime addedAt;

  DiscoverUserModel({
    this.id,
    required this.userId,
    required this.name,
    this.image,
    this.status,
    required this.canTeach,
    required this.wantsToLearn,
    this.badge,
    required this.addedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'image': image,
      'status': status,
      'can_teach': canTeach.join(','),
      'wants_to_learn': wantsToLearn.join(','),
      'badge': badge,
      'added_at': addedAt.toIso8601String(),
    };
  }

  factory DiscoverUserModel.fromMap(Map<String, dynamic> map) {
    return DiscoverUserModel(
      id: map['id'],
      userId: map['user_id'] ?? '',
      name: map['name'] ?? '',
      image: map['image'],
      status: map['status'],
      canTeach: (map['can_teach'] as String?)?.split(',').where((s) => s.isNotEmpty).toList() ?? [],
      wantsToLearn: (map['wants_to_learn'] as String?)?.split(',').where((s) => s.isNotEmpty).toList() ?? [],
      badge: map['badge'],
      addedAt: DateTime.parse(map['added_at']),
    );
  }
}