enum UserRole { admin, user }

extension UserRoleX on UserRole {
  String get label => switch (this) {
    UserRole.admin => 'Администратор',
    UserRole.user => 'Пользователь',
  };

  String get shortLabel => switch (this) {
    UserRole.admin => 'admin',
    UserRole.user => 'user',
  };

  bool get canManagePosts => this == UserRole.admin;
}

class AppUser {
  final String id;
  final String name;
  final String handle;
  final String avatarAsset;
  final String bio;
  final UserRole role;

  const AppUser({
    required this.id,
    required this.name,
    required this.handle,
    required this.avatarAsset,
    required this.bio,
    required this.role,
  });

  bool get canManagePosts => role.canManagePosts;

  AppUser copyWith({
    String? name,
    String? handle,
    String? avatarAsset,
    String? bio,
    UserRole? role,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      handle: handle ?? this.handle,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      bio: bio ?? this.bio,
      role: role ?? this.role,
    );
  }
}
