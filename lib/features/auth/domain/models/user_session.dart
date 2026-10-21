class UserSession {
  final bool hasSeenOnboarding;
  final bool isLoggedIn;
  final bool hasCompletedPermissions;
  final String? userName;
  final String? userEmail;

  const UserSession({
    this.hasSeenOnboarding = false,
    this.isLoggedIn = false,
    this.hasCompletedPermissions = false,
    this.userName,
    this.userEmail,
  });

  String? get handle {
    final email = userEmail;
    if (email == null || !email.contains('@')) return null;
    final localPart = email.split('@').first.trim();
    return localPart.isEmpty ? null : localPart;
  }

  UserSession copyWith({
    bool? hasSeenOnboarding,
    bool? isLoggedIn,
    bool? hasCompletedPermissions,
    String? userName,
    String? userEmail,
  }) {
    return UserSession(
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      hasCompletedPermissions:
          hasCompletedPermissions ?? this.hasCompletedPermissions,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
    );
  }
}
