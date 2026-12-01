class UserSession {
  final bool hasSeenOnboarding;
  final bool isLoggedIn;
  final bool hasCompletedPermissions;
  final String? userName;
  final String? userEmail;
  final String? userId;
  final String? userRole;
  final String? accessToken;
  final bool wasExpired;

  const UserSession({
    this.hasSeenOnboarding = false,
    this.isLoggedIn = false,
    this.hasCompletedPermissions = false,
    this.userName,
    this.userEmail,
    this.userId,
    this.userRole,
    this.accessToken,
    this.wasExpired = false,
  });

  bool get hasAccessToken => accessToken != null && accessToken!.isNotEmpty;

  bool get isAdmin => userRole?.trim().toLowerCase() == 'admin';

  bool get isContributorOrAdmin {
    final normalized = userRole?.trim().toLowerCase();
    return normalized == 'admin' || normalized == 'contributor';
  }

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
    String? userId,
    String? userRole,
    String? accessToken,
    bool? wasExpired,
  }) {
    return UserSession(
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      hasCompletedPermissions:
          hasCompletedPermissions ?? this.hasCompletedPermissions,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userId: userId ?? this.userId,
      userRole: userRole ?? this.userRole,
      accessToken: accessToken ?? this.accessToken,
      wasExpired: wasExpired ?? this.wasExpired,
    );
  }

  UserSession signedOut({bool expired = false}) {
    return UserSession(
      hasSeenOnboarding: true,
      isLoggedIn: false,
      hasCompletedPermissions: hasCompletedPermissions,
      userName: userName,
      userEmail: userEmail,
      wasExpired: expired,
    );
  }
}
