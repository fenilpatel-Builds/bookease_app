class StaffMember {
  final String id;
  final String name;
  final String role;
  final double consultationFee;
  final String shiftStart;
  final String shiftEnd;
  final String eveningShiftStart;
  final String eveningShiftEnd;
  final String breakStart;
  final String breakEnd;
  final List<String> leaveDates; // yyyy-MM-dd
  bool isActive;

  StaffMember({
    required this.id,
    required this.name,
    required this.role,
    this.consultationFee = 500,
    this.shiftStart = '09:30',
    this.shiftEnd = '13:30',
    this.eveningShiftStart = '17:00',
    this.eveningShiftEnd = '21:00',
    this.breakStart = '13:30',
    this.breakEnd = '17:00',
    List<String>? leaveDates,
    this.isActive = true,
  }) : leaveDates = leaveDates ?? [];

  bool isOnLeave(DateTime day) {
    final key =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    return leaveDates.contains(key);
  }
}
