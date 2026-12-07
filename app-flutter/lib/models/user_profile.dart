class UserProfile {
  final String id;
  final String name;
  final String email;
  final String badgeId;
  final String role; // 'NDMA Officer', 'GSI Geoscientist', 'Incident Commander', 'Community Observer'
  final String organization;
  final String clearanceLevel;
  final String assignedRegion;
  final String? phone;
  final String avatarInitials;
  final String avatarBg;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.badgeId,
    required this.role,
    required this.organization,
    required this.clearanceLevel,
    required this.assignedRegion,
    this.phone,
    required this.avatarInitials,
    required this.avatarBg,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      badgeId: json['badgeId'] as String,
      role: json['role'] as String,
      organization: json['organization'] as String,
      clearanceLevel: json['clearanceLevel'] as String,
      assignedRegion: json['assignedRegion'] as String,
      phone: json['phone'] as String?,
      avatarInitials: json['avatarInitials'] as String,
      avatarBg: json['avatarBg'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'badgeId': badgeId,
      'role': role,
      'organization': organization,
      'clearanceLevel': clearanceLevel,
      'assignedRegion': assignedRegion,
      if (phone != null) 'phone': phone,
      'avatarInitials': avatarInitials,
      'avatarBg': avatarBg,
    };
  }

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? badgeId,
    String? role,
    String? organization,
    String? clearanceLevel,
    String? assignedRegion,
    String? phone,
    String? avatarInitials,
    String? avatarBg,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      badgeId: badgeId ?? this.badgeId,
      role: role ?? this.role,
      organization: organization ?? this.organization,
      clearanceLevel: clearanceLevel ?? this.clearanceLevel,
      assignedRegion: assignedRegion ?? this.assignedRegion,
      phone: phone ?? this.phone,
      avatarInitials: avatarInitials ?? this.avatarInitials,
      avatarBg: avatarBg ?? this.avatarBg,
    );
  }
}
