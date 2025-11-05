enum UserStatus {
  unenrolled(0),
  requesting(1),
  enrolled(2);

  final int value;
  const UserStatus(this.value);

  static UserStatus fromValue(int value) {
    return UserStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => UserStatus.unenrolled,
    );
  }
}

