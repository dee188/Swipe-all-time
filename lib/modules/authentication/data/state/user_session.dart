class UserSession {
  final String email;
  final String userId;
  final String fullName;
  final String sessionId;

  UserSession({
    required this.email,
    required this.userId,
    required this.fullName,
    required this.sessionId,
  });

  factory UserSession.fromJson(Map<String, dynamic> json) {
    return UserSession(
      email: json['email'],
      userId: json['user_id'],
      fullName: json['full_name'],
      sessionId: json['session_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'user_id': userId,
      'full_name': fullName,
      'session_id': sessionId,
    };
  }
}
