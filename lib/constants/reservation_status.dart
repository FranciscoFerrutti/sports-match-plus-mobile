enum ReservationStatus {
  pending("pending"),
  confirmed("confirmed"),
  cancelled("cancelled"),
  completed("completed"),
  unknown("unknown");

  final String value;
  const ReservationStatus(this.value);

  static ReservationStatus fromString(String status) {
    return ReservationStatus.values.firstWhere(
      (e) => e.value == status,
      orElse: () => ReservationStatus.unknown
    );
  }
}
