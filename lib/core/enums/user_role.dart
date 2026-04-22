/// User roles in the ParkEase platform.
enum UserRole {
  owner('owner'),
  driver('driver'),
  organization('organization'),
  both('both');

  const UserRole(this.value);
  final String value;

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (role) => role.value == value,
      orElse: () => UserRole.driver,
    );
  }

  bool get isOwner => this == UserRole.owner || this == UserRole.both;
  bool get isDriver => this == UserRole.driver || this == UserRole.both;

  String get displayName {
    switch (this) {
      case UserRole.owner:
        return 'Parking Owner';
      case UserRole.driver:
        return 'Driver';
      case UserRole.organization:
        return 'Enterprise / Organization';
      case UserRole.both:
        return 'Owner & Driver';
    }
  }
}
