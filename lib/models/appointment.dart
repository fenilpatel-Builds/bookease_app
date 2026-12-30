enum AppointmentStatus {
  confirmed,
  pending,
  waiting,
  inConsultation,
  completed,
  noShow,
  cancelled,
  rescheduled,
}

enum VisitType { newVisit, followUp, walkIn, emergency }

enum PaymentStatus { pending, paid, partial }

extension AppointmentStatusX on AppointmentStatus {
  String get label {
    switch (this) {
      case AppointmentStatus.confirmed:
        return 'Confirmed';
      case AppointmentStatus.pending:
        return 'Pending';
      case AppointmentStatus.waiting:
        return 'Waiting';
      case AppointmentStatus.inConsultation:
        return 'In Chair';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.noShow:
        return 'No-Show';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
      case AppointmentStatus.rescheduled:
        return 'Rescheduled';
    }
  }
}

extension VisitTypeX on VisitType {
  String get label {
    switch (this) {
      case VisitType.newVisit:
        return 'New Visit';
      case VisitType.followUp:
        return 'Follow-up';
      case VisitType.walkIn:
        return 'Walk-in';
      case VisitType.emergency:
        return 'Emergency';
    }
  }
}

extension PaymentStatusX on PaymentStatus {
  String get label {
    switch (this) {
      case PaymentStatus.pending:
        return 'Fee Pending';
      case PaymentStatus.paid:
        return 'Paid';
      case PaymentStatus.partial:
        return 'Partial';
    }
  }
}

class Appointment {
  final String id;
  final int tokenNumber;
  final String customerName;
  final String serviceName;
  final String staffName;
  final DateTime dateTime;
  final int durationMinutes;
  final double price;
  final VisitType visitType;
  final String chiefComplaint;
  PaymentStatus paymentStatus;
  AppointmentStatus status;

  Appointment({
    required this.id,
    this.tokenNumber = 1,
    required this.customerName,
    required this.serviceName,
    required this.staffName,
    required this.dateTime,
    required this.durationMinutes,
    required this.price,
    this.visitType = VisitType.newVisit,
    this.chiefComplaint = '',
    this.paymentStatus = PaymentStatus.pending,
    this.status = AppointmentStatus.confirmed,
  });

  DateTime get endTime => dateTime.add(Duration(minutes: durationMinutes));

  Appointment copyWith({
    int? tokenNumber,
    String? customerName,
    String? serviceName,
    String? staffName,
    DateTime? dateTime,
    int? durationMinutes,
    double? price,
    VisitType? visitType,
    String? chiefComplaint,
    PaymentStatus? paymentStatus,
    AppointmentStatus? status,
  }) {
    return Appointment(
      id: id,
      tokenNumber: tokenNumber ?? this.tokenNumber,
      customerName: customerName ?? this.customerName,
      serviceName: serviceName ?? this.serviceName,
      staffName: staffName ?? this.staffName,
      dateTime: dateTime ?? this.dateTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      price: price ?? this.price,
      visitType: visitType ?? this.visitType,
      chiefComplaint: chiefComplaint ?? this.chiefComplaint,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      status: status ?? this.status,
    );
  }
}
