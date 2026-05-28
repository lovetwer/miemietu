class User {
  final int id;
  final String username;
  final String email;
  final String avatar;
  final String role;
  final int status;
  final int points;
  final String inviteCode;
  final String createdAt;
  final String? updatedAt;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.avatar,
    required this.role,
    required this.status,
    required this.points,
    required this.inviteCode,
    required this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      username: json['username'] as String? ?? '',
      email: json['email'] as String? ?? '',
      avatar: json['avatar'] as String? ?? '',
      role: json['role'] as String? ?? 'user',
      status: json['status'] as int? ?? 1,
      points: json['points'] as int? ?? 0,
      inviteCode: json['invite_code'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'avatar': avatar,
      'role': role,
      'status': status,
      'points': points,
      'invite_code': inviteCode,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  User copyWith({int? points, String? avatar, String? username}) {
    return User(
      id: id,
      username: username ?? this.username,
      email: email,
      avatar: avatar ?? this.avatar,
      role: role,
      status: status,
      points: points ?? this.points,
      inviteCode: inviteCode,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  bool get isAdmin => role == 'admin';
}

class Yangmao {
  final int id;
  final String title;
  final String earnings;
  final String category;
  final String coverImage;
  final String content;
  final String sourceUrl;
  final String difficulty;
  final String status;
  final String rejectReason;
  final int views;
  final int authorId;
  final String? authorName;
  final String? authorAvatar;
  final int? approvedBy;
  final String createdAt;
  final String updatedAt;
  final String? expiredAt;

  Yangmao({
    required this.id,
    required this.title,
    required this.earnings,
    required this.category,
    required this.coverImage,
    required this.content,
    required this.sourceUrl,
    required this.difficulty,
    required this.status,
    required this.rejectReason,
    required this.views,
    required this.authorId,
    this.authorName,
    this.authorAvatar,
    this.approvedBy,
    required this.createdAt,
    required this.updatedAt,
    this.expiredAt,
  });

  factory Yangmao.fromJson(Map<String, dynamic> json) {
    return Yangmao(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      earnings: json['earnings'] as String? ?? '',
      category: json['category'] as String? ?? '',
      coverImage: json['cover_image'] as String? ?? '',
      content: json['content'] as String? ?? '',
      sourceUrl: json['source_url'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? 'easy',
      status: json['status'] as String? ?? 'pending',
      rejectReason: json['reject_reason'] as String? ?? '',
      views: json['views'] as int? ?? 0,
      authorId: json['author_id'] as int? ?? 0,
      authorName: json['author_name'] as String?,
      authorAvatar: json['author_avatar'] as String?,
      approvedBy: json['approved_by'] as int?,
      createdAt: json['created_at'] as String? ?? '',
      updatedAt: json['updated_at'] as String? ?? '',
      expiredAt: json['expired_at'] as String?,
    );
  }
}

class Feedback {
  final int id;
  final int yangmaoId;
  final int userId;
  final String content;
  final int rating;
  final int status;
  final String createdAt;
  final String? username;
  final String? avatar;

  Feedback({
    required this.id,
    required this.yangmaoId,
    required this.userId,
    required this.content,
    required this.rating,
    required this.status,
    required this.createdAt,
    this.username,
    this.avatar,
  });

  factory Feedback.fromJson(Map<String, dynamic> json) {
    return Feedback(
      id: json['id'] as int,
      yangmaoId: json['yangmao_id'] as int,
      userId: json['user_id'] as int,
      content: json['content'] as String? ?? '',
      rating: json['rating'] as int? ?? 5,
      status: json['status'] as int? ?? 1,
      createdAt: json['created_at'] as String? ?? '',
      username: json['username'] as String?,
      avatar: json['avatar'] as String?,
    );
  }
}

class HotActivity {
  final int id;
  final String title;
  final String description;
  final String color;
  final String imageUrl;
  final String linkUrl;
  final int sortOrder;
  final int isActive;
  final String createdAt;
  final String updatedAt;

  HotActivity({
    required this.id,
    required this.title,
    required this.description,
    required this.color,
    required this.imageUrl,
    required this.linkUrl,
    required this.sortOrder,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory HotActivity.fromJson(Map<String, dynamic> json) {
    return HotActivity(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      color: json['color'] as String? ?? '#55BB8A',
      imageUrl: json['image_url'] as String? ?? '',
      linkUrl: json['link_url'] as String? ?? '',
      sortOrder: json['sort_order'] as int? ?? 0,
      isActive: json['is_active'] as int? ?? 1,
      createdAt: json['created_at'] as String? ?? '',
      updatedAt: json['updated_at'] as String? ?? '',
    );
  }
}

class PddInvite {
  final int id;
  final int userId;
  final String inviteCode;
  final String description;
  final int copies;
  final String createdAt;
  final String? username;

  PddInvite({
    required this.id,
    required this.userId,
    required this.inviteCode,
    required this.description,
    required this.copies,
    required this.createdAt,
    this.username,
  });

  factory PddInvite.fromJson(Map<String, dynamic> json) {
    return PddInvite(
      id: json['id'] as int,
      userId: json['user_id'] as int? ?? 0,
      inviteCode: json['invite_code'] as String? ?? '',
      description: json['description'] as String? ?? '',
      copies: json['copies'] as int? ?? 0,
      createdAt: json['created_at'] as String? ?? '',
      username: json['username'] as String?,
    );
  }
}

class Message {
  final int id;
  final String title;
  final String content;
  final String type;
  final int isRead;
  final String createdAt;

  Message({
    required this.id,
    required this.title,
    required this.content,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      type: json['type'] as String? ?? 'system',
      isRead: json['is_read'] as int? ?? 0,
      createdAt: json['created_at'] as String? ?? '',
    );
  }
}

class Invitation {
  final int id;
  final int inviterId;
  final int inviteeId;
  final String inviteCode;
  final int pointsReward;
  final String createdAt;
  final String? inviterName;
  final String? inviteeName;

  Invitation({
    required this.id,
    required this.inviterId,
    required this.inviteeId,
    required this.inviteCode,
    required this.pointsReward,
    required this.createdAt,
    this.inviterName,
    this.inviteeName,
  });

  factory Invitation.fromJson(Map<String, dynamic> json) {
    return Invitation(
      id: json['id'] as int,
      inviterId: json['inviter_id'] as int? ?? 0,
      inviteeId: json['invitee_id'] as int? ?? 0,
      inviteCode: json['invite_code'] as String? ?? '',
      pointsReward: json['points_reward'] as int? ?? 0,
      createdAt: json['created_at'] as String? ?? '',
      inviterName: json['inviter_name'] as String?,
      inviteeName: json['invitee_name'] as String?,
    );
  }
}

class CheckinStatus {
  final bool checkedIn;
  final int streak;
  final int? totalPoints;
  final int? pointsEarned;

  CheckinStatus({
    required this.checkedIn,
    required this.streak,
    this.totalPoints,
    this.pointsEarned,
  });

  factory CheckinStatus.fromJson(Map<String, dynamic> json) {
    return CheckinStatus(
      checkedIn: json['checkedIn'] as bool? ?? false,
      streak: json['streak'] as int? ?? 0,
      totalPoints: json['totalPoints'] as int?,
      pointsEarned: json['pointsEarned'] as int?,
    );
  }
}

class ApiResponse<T> {
  final int code;
  final String message;
  final T? data;

  ApiResponse({required this.code, required this.message, this.data});

  bool get isSuccess => code == 0;
}

class PaginatedData<T> {
  final List<T> list;
  final int total;
  final int page;
  final int size;

  PaginatedData({
    required this.list,
    required this.total,
    required this.page,
    required this.size,
  });
}

class AuthResponseData {
  final String token;
  final User user;

  AuthResponseData({required this.token, required this.user});
}

class CheckinData {
  final int streak;
  final int pointsEarned;
  final int totalPoints;

  CheckinData({
    required this.streak,
    required this.pointsEarned,
    required this.totalPoints,
  });
}

class MutualHelp {
  final int id;
  final int userId;
  final String platform;
  final String title;
  final String linkUrl;
  final String description;
  final int rewardPoints;
  final int maxProofs;
  final String status;
  final int views;
  final int completedProofs;
  final String createdAt;
  final String? authorName;
  final String? authorAvatar;

  MutualHelp({
    required this.id,
    required this.userId,
    required this.platform,
    required this.title,
    required this.linkUrl,
    required this.description,
    required this.rewardPoints,
    required this.maxProofs,
    required this.status,
    required this.views,
    this.completedProofs = 0,
    required this.createdAt,
    this.authorName,
    this.authorAvatar,
  });

  factory MutualHelp.fromJson(Map<String, dynamic> json) {
    return MutualHelp(
      id: json['id'] as int,
      userId: json['user_id'] as int? ?? 0,
      platform: json['platform'] as String? ?? '',
      title: json['title'] as String? ?? '',
      linkUrl: json['link_url'] as String? ?? '',
      description: json['description'] as String? ?? '',
      rewardPoints: json['reward_points'] as int? ?? 0,
      maxProofs: json['max_proofs'] as int? ?? 1,
      status: json['status'] as String? ?? 'open',
      views: json['views'] as int? ?? 0,
      completedProofs: json['completed_proofs'] as int? ?? 0,
      createdAt: json['created_at'] as String? ?? '',
      authorName: json['author_name'] as String?,
      authorAvatar: json['author_avatar'] as String?,
    );
  }
}

class MutualHelpProof {
  final int id;
  final int helpId;
  final int userId;
  final String proofImage;
  final String description;
  final String status;
  final String? reviewedAt;
  final String createdAt;
  final String? username;
  final String? avatar;

  MutualHelpProof({
    required this.id,
    required this.helpId,
    required this.userId,
    required this.proofImage,
    required this.description,
    required this.status,
    this.reviewedAt,
    required this.createdAt,
    this.username,
    this.avatar,
  });

  factory MutualHelpProof.fromJson(Map<String, dynamic> json) {
    return MutualHelpProof(
      id: json['id'] as int,
      helpId: json['help_id'] as int,
      userId: json['user_id'] as int? ?? 0,
      proofImage: json['proof_image'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      reviewedAt: json['reviewed_at'] as String?,
      createdAt: json['created_at'] as String? ?? '',
      username: json['username'] as String?,
      avatar: json['avatar'] as String?,
    );
  }
}