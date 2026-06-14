/// User model matching backend AppUser entity
class UserModel {
  final int id;
  final String name;
  final String email;
  final DateTime? createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }
}

/// User stats response matching backend UserStatsResponse
class UserStatsModel {
  final double avgFocus;
  final int totalMeetings;
  final double totalHours;

  const UserStatsModel({
    required this.avgFocus,
    required this.totalMeetings,
    required this.totalHours,
  });

  factory UserStatsModel.fromJson(Map<String, dynamic> json) {
    return UserStatsModel(
      avgFocus: (json['avgFocus'] as num).toDouble(),
      totalMeetings: json['totalMeetings'] as int,
      totalHours: (json['totalHours'] as num).toDouble(),
    );
  }
}

/// Request to create a new user
class CreateUserRequest {
  final String name;
  final String email;

  const CreateUserRequest({
    required this.name,
    required this.email,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
    };
  }
}
