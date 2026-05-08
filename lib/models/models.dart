class UserProfile {
  final String id;
  final String username;
  final String fullName;
  final String role;
  final String status;
  final int age;
  final String birthPlace;
  final String currentLiving;
  final String companyName;
  final String jobTitle;
  final String? fayidaNumber;
  final String? kebeleIdPhoto;
  final String? profilePhoto;
  final String? bio;
  final String createdAt;

  UserProfile({
    required this.id,
    required this.username,
    required this.fullName,
    required this.role,
    required this.status,
    required this.age,
    required this.birthPlace,
    required this.currentLiving,
    required this.companyName,
    required this.jobTitle,
    this.fayidaNumber,
    this.kebeleIdPhoto,
    this.profilePhoto,
    this.bio,
    required this.createdAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      fullName: json['fullName'] ?? json['full_name'] ?? '',
      role: json['role'] ?? '',
      status: json['status'] ?? '',
      age: json['age'] ?? 0,
      birthPlace: json['birthPlace'] ?? json['birth_place'] ?? '',
      currentLiving: json['currentLiving'] ?? json['current_living'] ?? '',
      companyName: json['companyName'] ?? json['company_name'] ?? '',
      jobTitle: json['jobTitle'] ?? json['job_title'] ?? '',
      fayidaNumber: json['fayidaNumber'] ?? json['fayida_number'],
      kebeleIdPhoto: json['kebeleIdPhoto'] ?? json['kebele_id_photo'],
      profilePhoto: json['profilePhoto'] ?? json['profile_photo'],
      bio: json['bio'],
      createdAt: json['createdAt'] ?? json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'fullName': fullName,
    'role': role,
    'status': status,
    'age': age,
    'birthPlace': birthPlace,
    'currentLiving': currentLiving,
    'companyName': companyName,
    'jobTitle': jobTitle,
    'fayidaNumber': fayidaNumber,
    'kebeleIdPhoto': kebeleIdPhoto,
    'profilePhoto': profilePhoto,
    'bio': bio,
    'createdAt': createdAt,
  };
}

class ChatUser {
  final String id;
  final String fullName;
  final String username;
  final String role;

  ChatUser({
    required this.id,
    required this.fullName,
    required this.username,
    required this.role,
  });

  factory ChatUser.fromJson(Map<String, dynamic> json) {
    return ChatUser(
      id: json['id'] ?? '',
      fullName: json['fullName'] ?? json['full_name'] ?? '',
      username: json['username'] ?? '',
      role: json['role'] ?? '',
    );
  }
}

class MessageRecord {
  final String id;
  final String subject;
  final String body;
  final int broadcast;
  final String createdAt;
  final String? readAt;
  final String senderId;
  final String senderName;
  final String senderUsername;
  final String? recipientId;
  final String? recipientName;
  final String? recipientUsername;

  MessageRecord({
    required this.id,
    required this.subject,
    required this.body,
    required this.broadcast,
    required this.createdAt,
    this.readAt,
    required this.senderId,
    required this.senderName,
    required this.senderUsername,
    this.recipientId,
    this.recipientName,
    this.recipientUsername,
  });

  bool get isRead => readAt != null && readAt!.isNotEmpty;

  factory MessageRecord.fromJson(Map<String, dynamic> json) {
    return MessageRecord(
      id: json['id'] ?? '',
      subject: json['subject'] ?? '',
      body: json['body'] ?? '',
      broadcast: json['broadcast'] ?? 0,
      createdAt: json['createdAt'] ?? '',
      readAt: json['readAt'],
      senderId: json['senderId'] ?? '',
      senderName: json['senderName'] ?? '',
      senderUsername: json['senderUsername'] ?? '',
      recipientId: json['recipientId'],
      recipientName: json['recipientName'],
      recipientUsername: json['recipientUsername'],
    );
  }
}

class WarningRecord {
  final String id;
  final String userId;
  final String targetId;
  final String targetName;
  final String issuedBy;
  final String issuedById;
  final String reason;
  final String status;
  final String createdAt;

  WarningRecord({
    required this.id,
    required this.userId,
    required this.targetId,
    required this.targetName,
    required this.issuedBy,
    required this.issuedById,
    required this.reason,
    required this.status,
    required this.createdAt,
  });

  factory WarningRecord.fromJson(Map<String, dynamic> json) {
    return WarningRecord(
      id: json['id'] ?? '',
      userId: json['userId'] ?? json['user_id'] ?? '',
      targetId: json['targetId'] ?? json['target_id'] ?? json['userId'] ?? json['user_id'] ?? '',
      targetName: json['targetName'] ?? json['target_name'] ?? '',
      issuedBy: json['issuedBy'] ?? json['issued_by'] ?? json['issuedByName'] ?? '',
      issuedById: json['issuedById'] ?? json['issued_by_id'] ?? json['issuedByUserId'] ?? '',
      reason: json['reason'] ?? '',
      status: json['status'] ?? '',
      createdAt: json['createdAt'] ?? json['created_at'] ?? '',
    );
  }
}

class CustomerRecord {
  final String id;
  final String fullName;
  final String? phoneNumber;
  final String birthPlace;
  final String idType;
  final String idNumber;
  final String orgType;
  final String? stayDuration;
  final String? durationStart;
  final String? durationEnd;
  final String? governmentRegion;
  final String? originCountry;
  final String? idPhotoFront;
  final String? idPhotoBack;
  final String registeredBy;
  final String createdAt;

  CustomerRecord({
    required this.id,
    required this.fullName,
    this.phoneNumber,
    required this.birthPlace,
    required this.idType,
    required this.idNumber,
    required this.orgType,
    this.stayDuration,
    this.durationStart,
    this.durationEnd,
    this.governmentRegion,
    this.originCountry,
    this.idPhotoFront,
    this.idPhotoBack,
    required this.registeredBy,
    required this.createdAt,
  });

  factory CustomerRecord.fromJson(Map<String, dynamic> json) {
    return CustomerRecord(
      id: json['id'] ?? '',
      fullName: json['fullName'] ?? json['full_name'] ?? '',
      phoneNumber: json['phoneNumber'] ?? json['phone_number'],
      birthPlace: json['birthPlace'] ?? json['birth_place'] ?? '',
      idType: json['idType'] ?? json['id_type'] ?? '',
      idNumber: json['idNumber'] ?? json['id_number'] ?? '',
      orgType: json['orgType'] ?? json['org_type'] ?? '',
      stayDuration: json['stayDuration'] ?? json['stay_duration'],
      durationStart: json['durationStart'] ?? json['duration_start'],
      durationEnd: json['durationEnd'] ?? json['duration_end'],
      governmentRegion: json['governmentRegion'] ?? json['government_region'],
      originCountry: json['originCountry'] ?? json['origin_country'],
      idPhotoFront: json['idPhotoFront'] ?? json['id_photo_front'],
      idPhotoBack: json['idPhotoBack'] ?? json['id_photo_back'],
      registeredBy: json['registeredBy'] ?? json['registered_by'] ?? '',
      createdAt: json['createdAt'] ?? json['created_at'] ?? '',
    );
  }
}

class ActivityRecord {
  final String id;
  final String action;
  final String detail;
  final String actorName;
  final String actorRole;
  final String createdAt;

  ActivityRecord({
    required this.id,
    required this.action,
    required this.detail,
    required this.actorName,
    required this.actorRole,
    required this.createdAt,
  });

  factory ActivityRecord.fromJson(Map<String, dynamic> json) {
    return ActivityRecord(
      id: json['id'] ?? '',
      action: json['action'] ?? '',
      detail: json['detail'] ?? '',
      actorName: json['actorName'] ?? json['actor_name'] ?? '',
      actorRole: json['actorRole'] ?? json['actor_role'] ?? '',
      createdAt: json['createdAt'] ?? json['created_at'] ?? '',
    );
  }
}

class TeamUser {
  final String id;
  final String username;
  final String fullName;
  final String role;
  final String status;
  final String createdAt;

  TeamUser({
    required this.id,
    required this.username,
    required this.fullName,
    required this.role,
    required this.status,
    required this.createdAt,
  });

  factory TeamUser.fromJson(Map<String, dynamic> json) {
    return TeamUser(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      fullName: json['fullName'] ?? json['full_name'] ?? '',
      role: json['role'] ?? '',
      status: json['status'] ?? '',
      createdAt: json['createdAt'] ?? json['created_at'] ?? '',
    );
  }
}
